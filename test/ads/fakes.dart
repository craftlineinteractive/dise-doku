import 'dart:async';

import 'package:disedoku/core/ads/ad_sdk.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/core/ads/interstitial_ad_service.dart';
import 'package:disedoku/core/ads/rewarded_ad_service.dart';
import 'package:flutter/widgets.dart';

class FakeBannerHandle implements BannerAdHandle {
  FakeBannerHandle({
    required this.adUnitId,
    required this.size,
    this.gate,
    this.fail = false,
  });

  final String adUnitId;
  final AdSizeInfo size;
  final Completer<void>? gate;
  final bool fail;
  int loadCalls = 0;
  bool disposed = false;

  @override
  Future<void> load() async {
    loadCalls++;
    if (gate != null) await gate!.future;
    if (fail) throw StateError('banner load failed');
  }

  @override
  Widget buildView() => SizedBox(
    key: ValueKey('fake-banner-$adUnitId'),
    width: size.width.toDouble(),
    height: size.height.toDouble(),
  );

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class FakeRewardedAdHandle implements RewardedAdHandle {
  FakeRewardedAdHandle({this.autoEarn = false, this.autoDismiss = false});

  final bool autoEarn;
  final bool autoDismiss;
  bool disposed = false;
  bool showing = false;
  int showCalls = 0;
  VoidCallback? onEarned;
  VoidCallback? onDismissed;
  VoidCallback? onFailed;

  @override
  Future<void> show({
    required VoidCallback onEarned,
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
  }) async {
    showCalls++;
    showing = true;
    this.onEarned = onEarned;
    this.onDismissed = onDismissed;
    this.onFailed = onFailed;
    if (autoEarn) onEarned();
    if (autoEarn || autoDismiss) {
      showing = false;
      onDismissed();
    }
  }

  void earn() => onEarned?.call();

  void dismiss() {
    showing = false;
    onDismissed?.call();
  }

  void fail() {
    showing = false;
    onFailed?.call();
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class FakeInterstitialAdHandle implements InterstitialAdHandle {
  FakeInterstitialAdHandle({this.autoDismiss = false});

  final bool autoDismiss;
  bool disposed = false;
  bool showing = false;
  int showCalls = 0;
  VoidCallback? onDismissed;
  VoidCallback? onFailed;

  @override
  Future<void> show({
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
  }) async {
    showCalls++;
    showing = true;
    this.onDismissed = onDismissed;
    this.onFailed = onFailed;
    if (autoDismiss) {
      showing = false;
      onDismissed();
    }
  }

  void dismiss() {
    showing = false;
    onDismissed?.call();
  }

  void fail() {
    showing = false;
    onFailed?.call();
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class FakeAdSdk implements AdSdk {
  FakeAdSdk({
    this.bannerGate,
    this.bannerFails = false,
    this.adaptiveSize = const AdSizeInfo(width: 360, height: 58),
    this.autoEarnRewarded = false,
    this.autoDismissRewarded = false,
    this.autoDismissInterstitial = false,
  });

  Completer<void>? bannerGate;
  bool bannerFails;
  AdSizeInfo? adaptiveSize;
  bool autoEarnRewarded;
  bool autoDismissRewarded;
  bool autoDismissInterstitial;
  bool initializeFails = false;
  bool initialized = false;
  int initializeCalls = 0;
  int settingsCalls = 0;
  AdRequestSettings? lastSettings;
  final List<FakeBannerHandle> banners = [];
  final List<FakeRewardedAdHandle> rewardedHandles = [];
  final List<FakeInterstitialAdHandle> interstitials = [];
  int rewardedLoadCalls = 0;
  int interstitialLoadCalls = 0;
  bool rewardLoadReturnsNull = false;
  bool interstitialLoadReturnsNull = false;
  Completer<RewardedAdHandle?>? rewardedLoadGate;
  Completer<InterstitialAdHandle?>? interstitialLoadGate;
  final List<String> bannerIds = [];
  final List<String> rewardedIds = [];
  final List<String> interstitialIds = [];

  @override
  Future<void> initialize() async {
    initializeCalls++;
    if (initializeFails) throw StateError('init failed');
    initialized = true;
  }

  @override
  Future<void> applyRequestSettings(AdRequestSettings settings) async {
    settingsCalls++;
    lastSettings = settings;
  }

  @override
  Future<AdSizeInfo?> adaptiveBannerSize(int widthDp) async => adaptiveSize;

  @override
  BannerAdHandle createBanner({
    required String adUnitId,
    required AdSizeInfo size,
  }) {
    bannerIds.add(adUnitId);
    final handle = FakeBannerHandle(
      adUnitId: adUnitId,
      size: size,
      gate: bannerGate,
      fail: bannerFails,
    );
    banners.add(handle);
    return handle;
  }

  @override
  Future<RewardedAdHandle?> loadRewarded(String adUnitId) async {
    rewardedLoadCalls++;
    rewardedIds.add(adUnitId);
    if (rewardedLoadGate != null) return rewardedLoadGate!.future;
    if (rewardLoadReturnsNull) return null;
    final handle = FakeRewardedAdHandle(
      autoEarn: autoEarnRewarded,
      autoDismiss: autoDismissRewarded,
    );
    rewardedHandles.add(handle);
    return handle;
  }

  @override
  Future<InterstitialAdHandle?> loadInterstitial(String adUnitId) async {
    interstitialLoadCalls++;
    interstitialIds.add(adUnitId);
    if (interstitialLoadGate != null) return interstitialLoadGate!.future;
    if (interstitialLoadReturnsNull) return null;
    final handle = FakeInterstitialAdHandle(
      autoDismiss: autoDismissInterstitial,
    );
    interstitials.add(handle);
    return handle;
  }
}

class FakeConsentService implements ConsentService {
  FakeConsentService({
    this.result = const ConsentState.granted(),
    this.privacyOptionsRequired = false,
    this.error,
    this.gate,
  });

  ConsentState result;
  @override
  bool privacyOptionsRequired;
  final Object? error;
  final Completer<void>? gate;
  int gatherCalls = 0;
  int privacyOptionsCalls = 0;
  @override
  bool canRequestAds = false;

  @override
  Future<ConsentState> gather() async {
    gatherCalls++;
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    canRequestAds = result.canRequestAds;
    return result;
  }

  @override
  Future<void> showPrivacyOptions() async {
    privacyOptionsCalls++;
  }
}

class FakeRewardedAdService implements RewardedAdService {
  FakeRewardedAdService({this.result = true, this.lastEndedUtc});

  bool result;
  @override
  DateTime? lastEndedUtc;
  final List<RewardPlacement> placements = [];
  int preloadCalls = 0;
  int lifecycleCalls = 0;
  bool? lastForeground;
  int disposeCalls = 0;
  Completer<bool>? pending;

  @override
  Future<bool> showRewarded(RewardPlacement placement) async {
    placements.add(placement);
    if (pending != null) {
      final value = await pending!.future;
      result = value;
    }
    lastEndedUtc ??= DateTime.utc(2026, 12, 16, 12);
    return result;
  }

  @override
  Future<void> preload() async {
    preloadCalls++;
  }

  @override
  void handleLifecycle(bool foreground) {
    lifecycleCalls++;
    lastForeground = foreground;
  }

  @override
  void dispose() {
    disposeCalls++;
  }
}

class FakeInterstitialService implements InterstitialService {
  FakeInterstitialService({this.ready = true, this.showGate});

  bool ready;
  Completer<void>? showGate;
  int preloadCalls = 0;
  int showCalls = 0;
  int lifecycleCalls = 0;
  int disposeCalls = 0;

  @override
  bool get isReady => ready;

  @override
  Future<void> preload() async {
    preloadCalls++;
  }

  @override
  Future<void> show() async {
    showCalls++;
    if (showGate != null) await showGate!.future;
  }

  @override
  void handleLifecycle(AppLifecycleState state) {
    lifecycleCalls++;
  }

  @override
  void dispose() {
    disposeCalls++;
  }
}
