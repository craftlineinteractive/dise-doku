import 'package:flutter/widgets.dart';

/// One language the app ships.
class AppLanguage {
  const AppLanguage({
    required this.locale,
    required this.englishName,
    required this.nativeName,
    this.isRtl = false,
  });

  final Locale locale;

  /// The name in English, for the small line in the picker.
  final String englishName;

  /// The name in its own language. Never translated.
  final String nativeName;

  final bool isRtl;

  String get tag => locale.toLanguageTag();
}

/// The 45 languages, English first. The order is the picker order.
const List<AppLanguage> appLanguages = [
  AppLanguage(locale: Locale('en'), englishName: 'English', nativeName: 'English'),
  AppLanguage(locale: Locale('es'), englishName: 'Spanish', nativeName: 'Español'),
  AppLanguage(
    locale: Locale('pt', 'BR'),
    englishName: 'Portuguese (Brazil)',
    nativeName: 'Português (Brasil)',
  ),
  AppLanguage(
    locale: Locale('pt', 'PT'),
    englishName: 'Portuguese (Portugal)',
    nativeName: 'Português (Portugal)',
  ),
  AppLanguage(locale: Locale('fr'), englishName: 'French', nativeName: 'Français'),
  AppLanguage(locale: Locale('de'), englishName: 'German', nativeName: 'Deutsch'),
  AppLanguage(locale: Locale('it'), englishName: 'Italian', nativeName: 'Italiano'),
  AppLanguage(
    locale: Locale('nl'),
    englishName: 'Dutch',
    nativeName: 'Nederlands',
  ),
  AppLanguage(locale: Locale('ru'), englishName: 'Russian', nativeName: 'Русский'),
  AppLanguage(
    locale: Locale('uk'),
    englishName: 'Ukrainian',
    nativeName: 'Українська',
  ),
  AppLanguage(locale: Locale('pl'), englishName: 'Polish', nativeName: 'Polski'),
  AppLanguage(locale: Locale('cs'), englishName: 'Czech', nativeName: 'Čeština'),
  AppLanguage(
    locale: Locale('sk'),
    englishName: 'Slovak',
    nativeName: 'Slovenčina',
  ),
  AppLanguage(locale: Locale('hu'), englishName: 'Hungarian', nativeName: 'Magyar'),
  AppLanguage(locale: Locale('ro'), englishName: 'Romanian', nativeName: 'Română'),
  AppLanguage(
    locale: Locale('bg'),
    englishName: 'Bulgarian',
    nativeName: 'Български',
  ),
  AppLanguage(locale: Locale('el'), englishName: 'Greek', nativeName: 'Ελληνικά'),
  AppLanguage(locale: Locale('tr'), englishName: 'Turkish', nativeName: 'Türkçe'),
  AppLanguage(locale: Locale('sv'), englishName: 'Swedish', nativeName: 'Svenska'),
  AppLanguage(
    locale: Locale('nb'),
    englishName: 'Norwegian',
    nativeName: 'Norsk bokmål',
  ),
  AppLanguage(locale: Locale('da'), englishName: 'Danish', nativeName: 'Dansk'),
  AppLanguage(locale: Locale('fi'), englishName: 'Finnish', nativeName: 'Suomi'),
  AppLanguage(
    locale: Locale('hr'),
    englishName: 'Croatian',
    nativeName: 'Hrvatski',
  ),
  AppLanguage(
    locale: Locale('sr'),
    englishName: 'Serbian (Latin)',
    nativeName: 'Srpski (latinica)',
  ),
  AppLanguage(locale: Locale('ca'), englishName: 'Catalan', nativeName: 'Català'),
  AppLanguage(locale: Locale('hi'), englishName: 'Hindi', nativeName: 'हिन्दी'),
  AppLanguage(
    locale: Locale('gu'),
    englishName: 'Gujarati',
    nativeName: 'ગુજરાતી',
  ),
  AppLanguage(locale: Locale('bn'), englishName: 'Bengali', nativeName: 'বাংলা'),
  AppLanguage(locale: Locale('mr'), englishName: 'Marathi', nativeName: 'मराठी'),
  AppLanguage(locale: Locale('ta'), englishName: 'Tamil', nativeName: 'தமிழ்'),
  AppLanguage(locale: Locale('te'), englishName: 'Telugu', nativeName: 'తెలుగు'),
  AppLanguage(locale: Locale('ur'), englishName: 'Urdu', nativeName: 'اردو', isRtl: true),
  AppLanguage(locale: Locale('ar'), englishName: 'Arabic', nativeName: 'العربية', isRtl: true),
  AppLanguage(locale: Locale('fa'), englishName: 'Persian', nativeName: 'فارسی', isRtl: true),
  AppLanguage(locale: Locale('he'), englishName: 'Hebrew', nativeName: 'עברית', isRtl: true),
  AppLanguage(
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    englishName: 'Chinese (Simplified)',
    nativeName: '简体中文',
  ),
  AppLanguage(
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    englishName: 'Chinese (Traditional)',
    nativeName: '繁體中文',
  ),
  AppLanguage(locale: Locale('ja'), englishName: 'Japanese', nativeName: '日本語'),
  AppLanguage(locale: Locale('ko'), englishName: 'Korean', nativeName: '한국어'),
  AppLanguage(
    locale: Locale('id'),
    englishName: 'Indonesian',
    nativeName: 'Bahasa Indonesia',
  ),
  AppLanguage(
    locale: Locale('ms'),
    englishName: 'Malay',
    nativeName: 'Bahasa Melayu',
  ),
  AppLanguage(
    locale: Locale('vi'),
    englishName: 'Vietnamese',
    nativeName: 'Tiếng Việt',
  ),
  AppLanguage(locale: Locale('th'), englishName: 'Thai', nativeName: 'ไทย'),
  AppLanguage(
    locale: Locale('fil'),
    englishName: 'Filipino',
    nativeName: 'Filipino',
  ),
];

/// The catalog entry for a locale, matching language and script or country.
AppLanguage? languageFor(Locale locale) {
  for (final language in appLanguages) {
    if (language.locale == locale) return language;
  }
  for (final language in appLanguages) {
    if (language.locale.languageCode != locale.languageCode) continue;
    final tag = locale.scriptCode ?? locale.countryCode;
    if (tag == null ||
        language.locale.scriptCode == tag ||
        language.locale.countryCode == tag) {
      return language;
    }
  }
  return null;
}
