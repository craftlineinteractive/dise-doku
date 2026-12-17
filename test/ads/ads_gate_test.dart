import 'package:disedoku/core/ads/ad_sdk.dart';
import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AdsGate gate({
    AdsMode mode = AdsMode.test,
    ConsentState consent = const ConsentState.granted(),
    bool sdkInitialized = true,
    bool adsRemoved = false,
  }) => AdsGate(
    mode: mode,
    consent: consent,
    sdkInitialized: sdkInitialized,
    adsRemoved: adsRemoved,
  );

  group('AdsGate truth table', () {
    test('all conditions true allows banners and interstitials', () {
      expect(gate().adsAllowed, isTrue);
    });
    test('fake mode blocks banner and interstitial', () {
      expect(gate(mode: AdsMode.fake).adsAllowed, isFalse);
    });
    test('missing consent blocks banner and interstitial', () {
      expect(gate(consent: const ConsentState.denied()).adsAllowed, isFalse);
      expect(gate(consent: const ConsentState.unknown()).adsAllowed, isFalse);
    });
    test('uninitialized SDK blocks banner and interstitial', () {
      expect(gate(sdkInitialized: false).adsAllowed, isFalse);
    });
    test('adsRemoved blocks banner and interstitial even in live mode', () {
      expect(gate(mode: AdsMode.live, adsRemoved: true).adsAllowed, isFalse);
    });
    test('not required consent allows ads', () {
      expect(
        gate(consent: const ConsentState.notRequired()).adsAllowed,
        isTrue,
      );
    });

    test('rewarded allowed when consent and SDK are ready', () {
      expect(gate().rewardedAllowed, isTrue);
      expect(gate(mode: AdsMode.live).rewardedAllowed, isTrue);
    });
    test('rewarded ignores adsRemoved', () {
      expect(gate(adsRemoved: true).rewardedAllowed, isTrue);
    });
    test('rewarded blocked by fake mode', () {
      expect(gate(mode: AdsMode.fake).rewardedAllowed, isFalse);
    });
    test('rewarded blocked without consent', () {
      expect(gate(consent: const ConsentState.denied()).rewardedAllowed, isFalse);
    });
    test('rewarded blocked before SDK init', () {
      expect(gate(sdkInitialized: false).rewardedAllowed, isFalse);
    });
  });

  group('ConsentState', () {
    test('granted allows requests and can require privacy options', () {
      const state = ConsentState.granted(privacyOptions: true);
      expect(state.canRequestAds, isTrue);
      expect(state.privacyOptionsRequired, isTrue);
      expect(state.isKnown, isTrue);
    });
    test('notRequired allows requests', () {
      const state = ConsentState.notRequired();
      expect(state.canRequestAds, isTrue);
      expect(state.status, ConsentStatus.notRequired);
    });
    test('denied blocks requests', () {
      const state = ConsentState.denied();
      expect(state.canRequestAds, isFalse);
      expect(state.isKnown, isTrue);
    });
    test('error carries the error and blocks by default', () {
      const state = ConsentState.error('boom');
      expect(state.error, 'boom');
      expect(state.canRequestAds, isFalse);
      expect(state.status, ConsentStatus.error);
    });
    test('error can keep requests allowed from a previous session', () {
      const state = ConsentState.error('boom', canRequestAds: true);
      expect(state.canRequestAds, isTrue);
    });
    test('timeout blocks requests', () {
      const state = ConsentState.timeout();
      expect(state.status, ConsentStatus.timeout);
      expect(state.canRequestAds, isFalse);
      expect(state.error, isNotNull);
    });
    test('unknown is not known yet', () {
      const state = ConsentState.unknown();
      expect(state.isKnown, isFalse);
      expect(state.canRequestAds, isFalse);
    });
    test('DisabledConsentService makes no requests and shows no row', () async {
      const service = DisabledConsentService();
      final state = await service.gather();
      expect(state.status, ConsentStatus.unknown);
      expect(service.canRequestAds, isFalse);
      expect(service.privacyOptionsRequired, isFalse);
      await service.showPrivacyOptions();
    });
  });

  group('AdsRuntimeController', () {
    test('starts unknown, uninitialized and without a size', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = container.read(adsRuntimeProvider);
      expect(state.consent.status, ConsentStatus.unknown);
      expect(state.sdkInitialized, isFalse);
      expect(state.bannerSize, isNull);
    });
    test('updates consent, init and banner size', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(adsRuntimeProvider.notifier);
      notifier.setConsent(const ConsentState.granted());
      notifier.setSdkInitialized(true);
      notifier.setBannerSize(const AdSizeInfo(width: 360, height: 58));
      final state = container.read(adsRuntimeProvider);
      expect(state.consent.canRequestAds, isTrue);
      expect(state.sdkInitialized, isTrue);
      expect(state.bannerSize?.height, 58);
    });
  });

  group('AdLoadingController', () {
    test('show and hide notify and toggle visibility', () {
      final loading = AdLoadingController();
      var changes = 0;
      loading.addListener(() => changes++);
      loading.show(onCancel: () {});
      expect(loading.visible, isTrue);
      loading.hide();
      expect(loading.visible, isFalse);
      expect(changes, 2);
    });
    test('cancel hides and calls the cancel callback once', () {
      final loading = AdLoadingController();
      var cancels = 0;
      loading.show(onCancel: () => cancels++);
      loading.cancel();
      loading.cancel();
      expect(cancels, 1);
      expect(loading.visible, isFalse);
    });
    test('hide is a no-op when not visible', () {
      final loading = AdLoadingController();
      var changes = 0;
      loading.addListener(() => changes++);
      loading.hide();
      expect(changes, 0);
    });
  });

  group('adsRemovedProvider', () {
    test('reads the profile flag', () {
      final container = ProviderContainer(
        overrides: [
          initialProfileProvider.overrideWithValue(
            const PlayerProfile(adsRemoved: true),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(adsRemovedProvider), isTrue);
    });
    test('defaults to false on a fresh profile', () {
      final container = ProviderContainer(
        overrides: [
          initialProfileProvider.overrideWithValue(const PlayerProfile()),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(adsRemovedProvider), isFalse);
    });
  });
}
