/// Outcome of the consent gathering step.
enum ConsentStatus { granted, denied, notRequired, error, timeout, unknown }

/// What the ads layer knows after consent gathering.
class ConsentState {
  const ConsentState({
    required this.status,
    required this.canRequestAds,
    this.privacyOptionsRequired = false,
    this.error,
  });

  const ConsentState.unknown()
    : status = ConsentStatus.unknown,
      canRequestAds = false,
      privacyOptionsRequired = false,
      error = null;

  const ConsentState.granted({bool privacyOptions = false})
    : status = ConsentStatus.granted,
      canRequestAds = true,
      privacyOptionsRequired = privacyOptions,
      error = null;

  const ConsentState.notRequired({bool privacyOptions = false})
    : status = ConsentStatus.notRequired,
      canRequestAds = true,
      privacyOptionsRequired = privacyOptions,
      error = null;

  const ConsentState.denied({bool privacyOptions = false})
    : status = ConsentStatus.denied,
      canRequestAds = false,
      privacyOptionsRequired = privacyOptions,
      error = null;

  const ConsentState.error(this.error, {this.canRequestAds = false})
    : status = ConsentStatus.error,
      privacyOptionsRequired = false;

  const ConsentState.timeout()
    : status = ConsentStatus.timeout,
      canRequestAds = false,
      privacyOptionsRequired = false,
      error = 'consent timeout';

  final ConsentStatus status;
  final bool canRequestAds;
  final bool privacyOptionsRequired;
  final String? error;

  bool get isKnown => status != ConsentStatus.unknown;
}

/// The consent API the app uses. UMP is the real implementation.
abstract interface class ConsentService {
  /// Gathers consent and shows a required form, then returns the state.
  Future<ConsentState> gather();

  /// True when the current state allows ad requests.
  bool get canRequestAds;

  /// True when the settings need a privacy options entry point.
  bool get privacyOptionsRequired;

  /// Opens the privacy options form again.
  Future<void> showPrivacyOptions();
}

/// Used by [AdsMode.fake]: no SDK calls, no consent form.
class DisabledConsentService implements ConsentService {
  const DisabledConsentService();

  @override
  Future<ConsentState> gather() async => const ConsentState.unknown();

  @override
  bool get canRequestAds => false;

  @override
  bool get privacyOptionsRequired => false;

  @override
  Future<void> showPrivacyOptions() async {}
}
