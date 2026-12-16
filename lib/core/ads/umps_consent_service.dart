import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'consent_service.dart';

/// The only file that talks to Google's User Messaging Platform (UMP).
class UmpConsentService implements ConsentService {
  UmpConsentService({this.testDeviceIds = const [], this.onWarning});

  final List<String> testDeviceIds;
  final void Function(String message)? onWarning;

  ConsentState _state = const ConsentState.unknown();

  @override
  bool get canRequestAds => _state.canRequestAds;

  @override
  bool get privacyOptionsRequired => _state.privacyOptionsRequired;

  @override
  Future<ConsentState> gather() async {
    String? failure;
    try {
      await _requestAndShow();
    } catch (error) {
      failure = error.toString();
      _warn('Consent gathering failed: $error');
    }

    bool canRequest = false;
    bool privacy = false;
    try {
      canRequest = await ConsentInformation.instance.canRequestAds();
      privacy =
          await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (error) {
      _warn('Consent status read failed: $error');
    }

    if (failure == null && canRequest) {
      _state = ConsentState.granted(privacyOptions: privacy);
    } else if (failure == null) {
      _state = ConsentState.denied(privacyOptions: privacy);
    } else {
      // An error may still allow ads from the previous session's consent.
      _state = ConsentState.error(failure, canRequestAds: canRequest);
    }
    return _state;
  }

  Future<void> _requestAndShow() {
    final completer = Completer<void>();
    final params = ConsentRequestParameters(
      consentDebugSettings: testDeviceIds.isEmpty
          ? null
          : ConsentDebugSettings(testIdentifiers: testDeviceIds),
    );
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired((error) {
            if (error != null) {
              _warn('Consent form error ${error.errorCode}: ${error.message}');
            }
          });
          if (!completer.isCompleted) completer.complete();
        } catch (error) {
          if (!completer.isCompleted) completer.completeError(error);
        }
      },
      (error) {
        if (!completer.isCompleted) {
          completer.completeError(
            StateError('UMP ${error.errorCode}: ${error.message}'),
          );
        }
      },
    );
    return completer.future;
  }

  @override
  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) {
          _warn('Privacy options error ${error.errorCode}: ${error.message}');
        }
      });
    } catch (error) {
      _warn('Privacy options failed: $error');
    }
  }

  void _warn(String message) {
    onWarning?.call(message);
    debugPrint(message);
  }
}

/// iOS only: ask for ATT after UMP, before the Mobile Ads SDK starts.
///
/// Does nothing on Android, in tests, or if ATT was already decided.
Future<void> requestIosTrackingIfNeeded() async {
  if (kIsWeb || !Platform.isIOS) return;
  try {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  } catch (error) {
    debugPrint('ATT request failed: $error');
  }
}
