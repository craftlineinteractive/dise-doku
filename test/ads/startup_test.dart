import 'dart:async';

import 'package:disedoku/core/ads/ad_sdk.dart';
import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _RecordingSdk extends FakeAdSdk {
  _RecordingSdk(this.log);

  final List<String> log;
  Completer<void>? initGate;

  @override
  Future<void> initialize() async {
    log.add('init');
    if (initGate != null) await initGate!.future;
    await super.initialize();
  }

  @override
  Future<void> applyRequestSettings(AdRequestSettings settings) async {
    log.add('settings');
    await super.applyRequestSettings(settings);
  }

  @override
  Future<AdSizeInfo?> adaptiveBannerSize(int widthDp) async {
    log.add('bannerSize:$widthDp');
    return super.adaptiveBannerSize(widthDp);
  }
}

class _RecordingConsent extends FakeConsentService {
  _RecordingConsent(this.log, {super.result, super.gate, super.error});

  final List<String> log;

  @override
  Future<ConsentState> gather() {
    log.add('consent');
    return super.gather();
  }
}

class _NowProvider extends FakeConsentService {
  _NowProvider(this.state);
  final ConsentState state;
  @override
  Future<ConsentState> gather() async => state;
}

void main() {
  AdsStartup startup({
    List<String>? log,
    FakeConsentService? consent,
    FakeAdSdk? sdk,
    AdsMode mode = AdsMode.test,
    AdPlatform platform = AdPlatform.android,
    Future<void> Function()? requestTracking,
    Duration stepTimeout = const Duration(seconds: 2),
    void Function(ConsentState)? onConsent,
    void Function(bool)? onInitialized,
    void Function(AdSizeInfo)? onBannerSize,
    Future<void> Function()? onPreload,
  }) {
    final events = log ?? [];
    return AdsStartup(
      mode: mode,
      platform: platform,
      consent: consent ?? _RecordingConsent(events),
      sdk: sdk ?? _RecordingSdk(events),
      settings: const AdRequestSettings(),
      onConsent: onConsent ?? (_) {},
      onInitialized: onInitialized ?? (_) {},
      onBannerSize: onBannerSize ?? (_) {},
      onPreload:
          onPreload ??
          () async {
            events.add('preload');
          },
      requestTracking: requestTracking,
      stepTimeout: stepTimeout,
      onWarning: (_) {},
    );
  }

  test('startup order: consent, init, settings, banner size, preload', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(log: log, sdk: sdk);
    await s.start(widthDp: 360);
    expect(log, [
      'consent',
      'init',
      'settings',
      'bannerSize:360',
      'preload',
    ]);
    expect(sdk.lastSettings?.maxAdContentRating, 'G');
    expect(sdk.initialized, isTrue);
  });

  test('consent state is reported before init', () async {
    final log = <String>[];
    var seenConsent = false;
    final s = startup(
      log: log,
      onConsent: (_) {
        log.add('onConsent');
        seenConsent = true;
      },
    );
    await s.start(widthDp: 360);
    expect(seenConsent, isTrue);
    expect(log.indexOf('consent'), lessThan(log.indexOf('onConsent')));
    expect(log.indexOf('onConsent'), lessThan(log.indexOf('init')));
  });

  test('no init when consent is denied', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(
      log: log,
      sdk: sdk,
      consent: _RecordingConsent(
        log,
        result: const ConsentState.denied(),
      ),
    );
    await s.start(widthDp: 360);
    expect(sdk.initializeCalls, 0);
    expect(sdk.settingsCalls, 0);
    expect(log.contains('preload'), isFalse);
  });

  test('no init when consent is unknown', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(
      log: log,
      sdk: sdk,
      consent: _NowProvider(const ConsentState.unknown()),
    );
    await s.start(widthDp: 360);
    expect(sdk.initializeCalls, 0);
  });

  test('not required consent still initializes', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(
      log: log,
      sdk: sdk,
      consent: _NowProvider(const ConsentState.notRequired()),
    );
    await s.start(widthDp: 360);
    expect(sdk.initializeCalls, 1);
  });

  test('consent timeout reports timeout and skips init', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final gate = Completer<void>();
    ConsentState? seen;
    final s = startup(
      log: log,
      sdk: sdk,
      consent: _RecordingConsent(log, gate: gate),
      stepTimeout: const Duration(milliseconds: 20),
      onConsent: (state) => seen = state,
    );
    await s.start(widthDp: 360);
    expect(seen?.status, ConsentStatus.timeout);
    expect(sdk.initializeCalls, 0);
    expect(s.failed, isTrue);
  });

  test('consent exception reports error and skips init', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    ConsentState? seen;
    final s = startup(
      log: log,
      sdk: sdk,
      consent: _RecordingConsent(log, error: StateError('no ump')),
      onConsent: (state) => seen = state,
    );
    await s.start(widthDp: 360);
    expect(seen?.status, ConsentStatus.error);
    expect(sdk.initializeCalls, 0);
    expect(s.failed, isTrue);
  });

  test('init failure reports not initialized and a resume retries once', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log)..initializeFails = true;
    var initialized = false;
    final s = startup(
      log: log,
      sdk: sdk,
      onInitialized: (v) => initialized = v,
    );
    await s.start(widthDp: 360);
    expect(sdk.initializeCalls, 1);
    expect(initialized, isFalse);
    expect(s.failed, isTrue);

    sdk.initializeFails = false;
    s.handleLifecycle(true);
    await Future<void>.delayed(Duration.zero);
    expect(sdk.initializeCalls, 2);
    expect(sdk.initialized, isTrue);
    expect(s.failed, isFalse);

    s.handleLifecycle(true);
    await Future<void>.delayed(Duration.zero);
    expect(sdk.initializeCalls, 2, reason: 'only one resume retry');
  });

  test('init that is slow times out and does not block', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log)..initGate = Completer<void>();
    var initialized = false;
    final s = startup(
      log: log,
      sdk: sdk,
      stepTimeout: const Duration(milliseconds: 20),
      onInitialized: (v) => initialized = v,
    );
    await s.start(widthDp: 360);
    expect(initialized, isFalse);
    expect(s.failed, isTrue);
  });

  test('no resume retry while still in the background', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log)..initializeFails = true;
    final s = startup(log: log, sdk: sdk);
    await s.start(widthDp: 360);
    s.handleLifecycle(false);
    await Future<void>.delayed(Duration.zero);
    expect(sdk.initializeCalls, 1);
  });

  test('iOS requests ATT after consent and before SDK init', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(
      log: log,
      sdk: sdk,
      platform: AdPlatform.ios,
      requestTracking: () async => log.add('att'),
    );
    await s.start(widthDp: 390);
    expect(log.indexOf('consent'), lessThan(log.indexOf('att')));
    expect(log.indexOf('att'), lessThan(log.indexOf('init')));
  });

  test('Android never requests ATT', () async {
    final log = <String>[];
    var attCalls = 0;
    final s = startup(
      log: log,
      requestTracking: () async => attCalls++,
    );
    await s.start(widthDp: 360);
    expect(attCalls, 0);
  });

  test('ATT failure is ignored and init continues', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(
      log: log,
      sdk: sdk,
      platform: AdPlatform.ios,
      requestTracking: () async => throw StateError('att denied'),
    );
    await s.start(widthDp: 390);
    expect(sdk.initializeCalls, 1);
  });

  test('banner size failure does not stop preload', () async {
    final log = <String>[];
    final sdk = _FailingBannerSdk(log);
    AdSizeInfo? seen;
    final s = startup(
      log: log,
      sdk: sdk,
      onBannerSize: (size) => seen = size,
    );
    await s.start(widthDp: 360);
    expect(seen, isNull);
    expect(log.contains('preload'), isTrue);
  });

  test('fake mode does nothing at all', () async {
    final log = <String>[];
    final sdk = _RecordingSdk(log);
    final s = startup(log: log, sdk: sdk, mode: AdsMode.fake);
    await s.start(widthDp: 360);
    expect(log, isEmpty);
    expect(sdk.initializeCalls, 0);
  });

  test('second start while running is ignored', () async {
    final log = <String>[];
    final gate = Completer<void>();
    final sdk = _RecordingSdk(log);
    final s = startup(
      log: log,
      sdk: sdk,
      consent: _RecordingConsent(log, gate: gate),
    );
    final first = s.start(widthDp: 360);
    expect(s.running, isTrue);
    await s.start(widthDp: 360);
    expect(log.where((e) => e == 'consent').length, 1);
    gate.complete();
    await first;
    expect(s.running, isFalse);
  });

  test('runtime provider starts unknown and gate blocks ads', () {
    // Pure gate truth is covered in ads_gate_test; this checks the defaults.
    const state = AdsRuntimeState();
    const gate = AdsGate(
      mode: AdsMode.test,
      consent: ConsentState.unknown(),
      sdkInitialized: false,
      adsRemoved: false,
    );
    expect(state.sdkInitialized, isFalse);
    expect(gate.adsAllowed, isFalse);
  });
}

class _FailingBannerSdk extends FakeAdSdk {
  _FailingBannerSdk(this.log);
  final List<String> log;

  @override
  Future<AdSizeInfo?> adaptiveBannerSize(int widthDp) async {
    throw StateError('no size');
  }
}
