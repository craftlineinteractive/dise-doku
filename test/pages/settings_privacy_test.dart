import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ads/fakes.dart';
import 'pages_test_helpers.dart';

void main() {
  Future<FakeConsentService> pumpSettings(
    WidgetTester tester, {
    required ConsentState consent,
  }) async {
    final fake = FakeConsentService(privacyOptionsRequired: true);
    await pumpRoute(
      tester,
      AppRoutes.settingsPath,
      overrides: [consentServiceProvider.overrideWithValue(fake)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('Privacy policy')),
    );
    container.read(adsRuntimeProvider.notifier).setConsent(consent);
    await tester.pump();
    return fake;
  }

  testWidgets('privacy settings row is hidden when UMP does not require it', (
    tester,
  ) async {
    await pumpSettings(tester, consent: const ConsentState.granted());
    expect(find.text('Privacy settings'), findsNothing);
    expect(find.text('Privacy policy'), findsOneWidget);
  });

  testWidgets('privacy settings row shows when UMP requires it', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      consent: const ConsentState.granted(privacyOptions: true),
    );
    expect(find.text('Privacy settings'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
  });

  testWidgets('privacy settings row shows for denied consent too', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      consent: const ConsentState.denied(privacyOptions: true),
    );
    expect(find.text('Privacy settings'), findsOneWidget);
  });

  testWidgets('tapping privacy settings opens the privacy options form', (
    tester,
  ) async {
    final fake = await pumpSettings(
      tester,
      consent: const ConsentState.granted(privacyOptions: true),
    );
    await tester.tap(find.text('Privacy settings'));
    await tester.pump();
    expect(fake.privacyOptionsCalls, 1);
  });
}
