import 'package:clock/clock.dart';
import 'package:disedoku/core/ads/ads_config.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/interstitial_ad_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../audio/fakes.dart';
import 'fakes.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 16, 12);

  ({AdmobInterstitialService service, FakeAdSdk sdk, FakeAudioService audio, List<Duration> delays, void Function(DateTime) setNow}) build({
    AdsMode mode = AdsMode.test,
    bool canShow = true,
    bool autoDismiss = false,
    Future<void> Function(Duration)? delay,
    FakeAdSdk? sdk,
  }) {
    var current = t0;
    final fakeSdk = sdk ?? FakeAdSdk(autoDismissInterstitial: autoDismiss);
    final audio = FakeAudioService();
    final delays = <Duration>[];
    final service = AdmobInterstitialService(
      mode: mode,
      ids: AdsIds.androidSample,
      sdk: fakeSdk,
      canShow: () => canShow,
      audio: audio,
      clock: Clock(() => current),
      delay: delay ?? (d) async => delays.add(d),
      onWarning: (_) {},
    );
    return (
      service: service,
      sdk: fakeSdk,
      audio: audio,
      delays: delays,
      setNow: (d) => current = d,
    );
  }

  Future<void> turn() => Future<void>.delayed(Duration.zero);

  test('fake mode does nothing', () async {
    final b = build(mode: AdsMode.fake);
    await b.service.preload();
    expect(b.sdk.interstitialLoadCalls, 0);
    expect(b.service.isReady, isFalse);
  });

  test('without consent preload does not load', () async {
    final b = build(canShow: false);
    await b.service.preload();
    expect(b.sdk.interstitialLoadCalls, 0);
  });

  test('preload loads one interstitial with the sample id', () async {
    final b = build();
    await b.service.preload();
    expect(b.sdk.interstitialLoadCalls, 1);
    expect(b.sdk.interstitialIds.single, AdsIds.androidSample.interstitial);
    expect(b.service.isReady, isTrue);
  });

  test('preload twice does not load a second ad', () async {
    final b = build();
    await b.service.preload();
    await b.service.preload();
    expect(b.sdk.interstitialLoadCalls, 1);
  });

  test('show dismisses, suspends and resumes audio, disposes and reloads', () async {
    final b = build(autoDismiss: true);
    await b.service.preload();
    await b.service.show();
    final handle = b.sdk.interstitials.first;
    expect(handle.showCalls, 1);
    expect(handle.disposed, isTrue);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(b.service.isReady, isFalse);
    await turn();
    expect(b.sdk.interstitialLoadCalls, 2);
    expect(b.service.isReady, isTrue);
  });

  test('show failure resumes audio and disposes', () async {
    final b = build();
    await b.service.preload();
    final future = b.service.show();
    await turn();
    b.sdk.interstitials.first.fail();
    await future;
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(b.sdk.interstitials.first.disposed, isTrue);
  });

  test('show without a loaded ad is a no-op', () async {
    final b = build();
    await b.service.show();
    expect(b.audio.suspends, 0);
    expect(b.sdk.interstitials, isEmpty);
  });

  test('a stale ad is not ready and is discarded on preload', () async {
    final b = build();
    await b.service.preload();
    final first = b.sdk.interstitials.first;
    b.setNow(t0.add(const Duration(minutes: 56)));
    expect(b.service.isReady, isFalse);
    await b.service.preload();
    expect(first.disposed, isTrue);
    expect(b.sdk.interstitialLoadCalls, 2);
    expect(b.service.isReady, isTrue);
  });

  test('show on a stale ad does nothing', () async {
    final b = build();
    await b.service.preload();
    b.setNow(t0.add(const Duration(minutes: 56)));
    await b.service.show();
    expect(b.audio.suspends, 0);
    expect(b.sdk.interstitials.first.showCalls, 0);
  });

  test('double show only shows once', () async {
    final b = build();
    await b.service.preload();
    final first = b.service.show();
    await turn();
    await b.service.show();
    b.sdk.interstitials.first.dismiss();
    await first;
    expect(b.sdk.interstitials.first.showCalls, 1);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
  });

  test('failed loads back off 2, 4, 8 and stop on success', () async {
    final waits = <Duration>[];
    final sdk = FakeAdSdk();
    final b = build(
      sdk: sdk,
      delay: (d) async {
        waits.add(d);
        if (waits.length == 3) sdk.interstitialLoadReturnsNull = false;
      },
    );
    sdk.interstitialLoadReturnsNull = true;
    await b.service.preload();
    for (var i = 0; i < 20; i++) {
      await turn();
    }
    expect(waits, const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ]);
    expect(b.sdk.interstitialLoadCalls, 4);
    expect(b.service.isReady, isTrue);
  });

  test('background stops preload and resume preloads', () async {
    final b = build();
    b.service.handleLifecycle(AppLifecycleState.paused);
    await b.service.preload();
    expect(b.sdk.interstitialLoadCalls, 0);
    b.service.handleLifecycle(AppLifecycleState.resumed);
    await turn();
    expect(b.sdk.interstitialLoadCalls, 1);
  });

  test('dispose discards loaded ad and blocks reload', () async {
    final b = build();
    await b.service.preload();
    final handle = b.sdk.interstitials.first;
    b.service.dispose();
    await turn();
    expect(handle.disposed, isTrue);
    await b.service.preload();
    expect(b.sdk.interstitialLoadCalls, 1);
  });

  test('show triggers a new preload so the next exit can show one', () async {
    final b = build(autoDismiss: true);
    await b.service.preload();
    await b.service.show();
    await turn();
    expect(b.service.isReady, isTrue);
    await b.service.show();
    expect(b.sdk.interstitials, hasLength(3));
  });

  test('errors in dispose or show do not leave audio suspended', () async {
    final b = build();
    await b.service.preload();
    final future = b.service.show();
    await turn();
    b.sdk.interstitials.first.fail();
    await future;
    expect(b.audio.resumes, b.audio.suspends);
  });

  test('config keeps the documented interstitial numbers', () {
    expect(AdsConfig.interstitialMinLevel, 5);
    expect(AdsConfig.interstitialMinCompletedSince, 3);
    expect(AdsConfig.interstitialMinGap, const Duration(seconds: 180));
    expect(AdsConfig.interstitialInstallGrace, const Duration(minutes: 5));
    expect(AdsConfig.interstitialDailyCap, 8);
  });
}
