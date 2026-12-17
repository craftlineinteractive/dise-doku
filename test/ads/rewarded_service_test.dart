import 'dart:async';

import 'package:clock/clock.dart';
import 'package:disedoku/core/ads/admob_rewarded_ad_service.dart';
import 'package:disedoku/core/ads/ads_config.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/audio/audio_config.dart';
import 'package:disedoku/core/ads/rewarded_ad_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../audio/fakes.dart';
import 'fakes.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 16, 12);

  ({AdmobRewardedAdService service, FakeAdSdk sdk, FakeAudioService audio, AdLoadingController loading,     List<Duration> delays, void Function(DateTime) setNow}) build({
    AdsMode mode = AdsMode.test,
    bool canShow = true,
    bool autoEarn = false,
    bool autoDismiss = false,
    Future<void> Function(Duration)? delay,
    DateTime? now,
    FakeAdSdk? sdk,
  }) {
    var current = now ?? t0;
    final clock = Clock(() => current);
    final fakeSdk = sdk ?? FakeAdSdk(
      autoEarnRewarded: autoEarn,
      autoDismissRewarded: autoDismiss,
    );
    final audio = FakeAudioService();
    final loading = AdLoadingController();
    final delays = <Duration>[];
    final service = AdmobRewardedAdService(
      mode: mode,
      ids: AdsIds.androidSample,
      sdk: fakeSdk,
      canShow: () => canShow,
      audio: audio,
      clock: clock,
      loading: loading,
      delay: delay ?? (d) async => delays.add(d),
      onWarning: (_) {},
    );
    return (
      service: service,
      sdk: fakeSdk,
      audio: audio,
      loading: loading,
      delays: delays,
      setNow: (DateTime d) => current = d,
    );
  }

  Future<void> turn() => Future<void>.delayed(Duration.zero);

  test('fake mode returns true and still suspends and resumes audio', () async {
    final delays = <Duration>[];
    final b = build(mode: AdsMode.fake, delay: (d) async => delays.add(d));
    final ok = await b.service.showRewarded(RewardPlacement.hint);
    expect(ok, isTrue);
    expect(b.sdk.rewardedLoadCalls, 0);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(delays, contains(AudioConfig.debugAdDuration));
  });

  test('preload loads one ad with the sample rewarded id', () async {
    final b = build(autoEarn: true, autoDismiss: true);
    await b.service.preload();
    expect(b.sdk.rewardedLoadCalls, 1);
    expect(b.sdk.rewardedIds.single, AdsIds.androidSample.rewarded);
    expect(b.sdk.rewardedHandles, hasLength(1));
  });

  test('preload twice does not load a second ad', () async {
    final b = build();
    await b.service.preload();
    await b.service.preload();
    expect(b.sdk.rewardedLoadCalls, 1);
  });

  test('shows a preloaded ad and returns true on earned reward', () async {
    final b = build(autoEarn: true, autoDismiss: true);
    await b.service.preload();
    final ok = await b.service.showRewarded(RewardPlacement.boosterRefill);
    expect(ok, isTrue);
    final handle = b.sdk.rewardedHandles.first;
    expect(handle.showCalls, 1);
    expect(handle.disposed, isTrue);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(b.loading.visible, isFalse);
    await turn();
    expect(b.sdk.rewardedLoadCalls, 2, reason: 'reloads after a show');
    expect(b.service.lastEndedUtc, t0);
  });

  test('early close without earning gives false', () async {
    final b = build();
    await b.service.preload();
    final future = b.service.showRewarded(RewardPlacement.hint);
    await turn();
    final handle = b.sdk.rewardedHandles.first;
    expect(handle.showCalls, 1);
    handle.dismiss();
    expect(await future, isFalse);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(handle.disposed, isTrue);
    expect(b.service.lastEndedUtc, isNotNull);
  });

  test('earn then dismiss gives true', () async {
    final b = build();
    await b.service.preload();
    final future = b.service.showRewarded(RewardPlacement.heartRefill);
    await turn();
    final handle = b.sdk.rewardedHandles.first;
    handle.earn();
    handle.dismiss();
    expect(await future, isTrue);
  });

  test('earn after dismiss does not count', () async {
    final b = build();
    await b.service.preload();
    final future = b.service.showRewarded(RewardPlacement.extraMoves);
    await turn();
    final handle = b.sdk.rewardedHandles.first;
    handle.dismiss();
    handle.earn();
    expect(await future, isFalse);
  });

  test('show failure gives false and resumes audio', () async {
    final b = build();
    await b.service.preload();
    final future = b.service.showRewarded(RewardPlacement.hint);
    await turn();
    b.sdk.rewardedHandles.first.fail();
    expect(await future, isFalse);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(b.sdk.rewardedHandles.first.disposed, isTrue);
  });

  test('double tap while showing returns false and only one ad runs', () async {
    final b = build();
    await b.service.preload();
    final first = b.service.showRewarded(RewardPlacement.hint);
    await turn();
    final second = await b.service.showRewarded(RewardPlacement.hint);
    expect(second, isFalse);
    b.sdk.rewardedHandles.first.earn();
    b.sdk.rewardedHandles.first.dismiss();
    expect(await first, isTrue);
    expect(b.sdk.rewardedHandles.first.showCalls, 1);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
  });

  test('no consent gives false without loading or audio changes', () async {
    final b = build(canShow: false);
    await b.service.preload();
    expect(b.sdk.rewardedLoadCalls, 0);
    final ok = await b.service.showRewarded(RewardPlacement.hint);
    expect(ok, isFalse);
    expect(b.audio.suspends, 0);
    expect(b.audio.resumes, 0);
  });

  test('load failure returns false and keeps audio resumed', () async {
    final never = Completer<void>();
    final b = build(delay: (_) => never.future);
    b.sdk.rewardLoadReturnsNull = true;
    final ok = await b.service.showRewarded(RewardPlacement.hint);
    expect(ok, isFalse);
    expect(b.sdk.rewardedLoadCalls, 1);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
    expect(b.loading.visible, isFalse);
  });

  test('no ad ready within the wait window returns false', () async {
    final never = Completer<void>();
    final b = build(
      delay: (d) => d == AdsConfig.rewardedShowWait
          ? Future<void>.value()
          : never.future,
    );
    b.sdk.rewardedLoadGate = Completer();
    final ok = await b.service.showRewarded(RewardPlacement.hint);
    expect(ok, isFalse);
    expect(b.loading.visible, isFalse);
    expect(b.audio.suspends, 1);
    expect(b.audio.resumes, 1);
  });

  test('loading overlay shows while waiting and cancel returns false', () async {
    final never = Completer<void>();
    final b = build(delay: (_) => never.future);
    b.sdk.rewardedLoadGate = Completer();
    final future = b.service.showRewarded(RewardPlacement.hint);
    await turn();
    expect(b.loading.visible, isTrue);
    b.loading.cancel();
    expect(await future, isFalse);
    expect(b.loading.visible, isFalse);
    expect(b.audio.resumes, 1);
  });

  test('loading is not shown when the ad is already preloaded', () async {
    final b = build(autoEarn: true, autoDismiss: true);
    await b.service.preload();
    var shown = false;
    b.loading.addListener(() {
      if (b.loading.visible) shown = true;
    });
    await b.service.showRewarded(RewardPlacement.hint);
    expect(shown, isFalse);
  });

  test('an ad older than 55 minutes is discarded and reloaded', () async {
    final b = build(autoEarn: true, autoDismiss: true);
    await b.service.preload();
    final first = b.sdk.rewardedHandles.first;
    b.setNow(t0.add(const Duration(minutes: 56)));
    final ok = await b.service.showRewarded(RewardPlacement.hint);
    expect(ok, isTrue);
    expect(first.disposed, isTrue);
    expect(b.sdk.rewardedLoadCalls, 3);
    expect(b.sdk.rewardedHandles, hasLength(3));
  });

  test('preload after 55 minutes replaces the stale ad', () async {
    final b = build();
    await b.service.preload();
    final first = b.sdk.rewardedHandles.first;
    b.setNow(t0.add(const Duration(minutes: 56)));
    await b.service.preload();
    expect(first.disposed, isTrue);
    expect(b.sdk.rewardedLoadCalls, 2);
  });

  test('failed loads back off 2, 4, 8 seconds and stop on success', () async {
    final waits = <Duration>[];
    final sdk = FakeAdSdk();
    final b = build(
      sdk: sdk,
      delay: (d) async {
        waits.add(d);
        if (waits.length == 3) sdk.rewardLoadReturnsNull = false;
      },
    );
    sdk.rewardLoadReturnsNull = true;
    await b.service.preload();
    for (var i = 0; i < 20; i++) {
      await turn();
    }
    expect(waits, const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ]);
    expect(b.sdk.rewardedLoadCalls, 4);
    expect(b.sdk.rewardedHandles, hasLength(1));
  });

  test('background stops loading and resume loads again', () async {
    final b = build();
    b.service.handleLifecycle(false);
    await b.service.preload();
    expect(b.sdk.rewardedLoadCalls, 0);
    b.service.handleLifecycle(true);
    await turn();
    expect(b.sdk.rewardedLoadCalls, 1);
  });

  test('a pending retry is cancelled while in the background', () async {
    final gate = Completer<void>();
    final b = build(delay: (_) => gate.future);
    b.sdk.rewardLoadReturnsNull = true;
    await b.service.preload();
    expect(b.sdk.rewardedLoadCalls, 1);
    b.service.handleLifecycle(false);
    gate.complete();
    for (var i = 0; i < 5; i++) {
      await turn();
    }
    expect(b.sdk.rewardedLoadCalls, 1);
  });

  test('dispose discards the loaded ad and blocks further loads', () async {
    final b = build();
    await b.service.preload();
    final handle = b.sdk.rewardedHandles.first;
    b.service.dispose();
    await turn();
    expect(handle.disposed, isTrue);
    await b.service.preload();
    expect(b.sdk.rewardedLoadCalls, 1);
  });

  test('a stale ad is not shown when the app is paused before load ends', () async {
    final b = build(autoEarn: true, autoDismiss: true);
    b.sdk.rewardedLoadGate = Completer();
    final loading = b.service.preload();
    b.service.handleLifecycle(false);
    final handle = FakeRewardedAdHandle();
    b.sdk.rewardedLoadGate!.complete(handle);
    await loading;
    expect(handle.disposed, isTrue);
  });
}
