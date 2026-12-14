# Localization plan

## Tooling

Flutter's own gen-l10n: `flutter_localizations`, `intl` and ARB files.
`l10n.yaml` points at `lib/l10n`, the template is `app_en.arb`, the output
class is `AppLocalizations` with a non-null getter, and the generated files
live in `lib/l10n` so they are part of the normal build. `pubspec.yaml` has
`flutter: generate: true`.

## Folder layout

```
lib/l10n/
  app_en.arb            template, every key with @description
  app_<locale>.arb      one file per language
  app_localizations.dart          generated
  app_localizations_<locale>.dart generated
  language_catalog.dart           the 45 languages, native names, RTL flags
  locale_resolution.dart          device locale to app locale
  locale_override.dart            the chosen locale and context.l10n
tool/check_l10n.dart              keys, placeholders, plurals, leftovers
```

## Languages (45, English is the source)

en, es, pt-BR, pt-PT, fr, de, it, nl, ru, uk, pl, cs, sk, hu, ro, bg, el, tr,
sv, nb, da, fi, hr, sr (Latin), ca, hi, gu, bn, mr, ta, te, ur, ar, fa, he,
zh-Hans, zh-Hant, ja, ko, id, ms, vi, th, fil.

Resolution: saved choice first, then exact script match, then exact country
match (pt-BR vs pt-PT), then the Chinese family (Hans / Hant), then the bare
language, then English. `zh-Hans`, `zh-Hant`, `pt-BR`, `pt-PT`, `nb`, `fil`,
`he` and `id` are separate entries, not aliases.

## Fonts

Lilita One and Fredoka cover Latin only. Titles and numbers keep Lilita One
for Latin, and fall back through `fontFamilyFallback` (system fonts first) for
other scripts. If a script shows boxes on the device, one small Noto Sans
file is added for it, under 3 MB in total, with its OFL license in
`assets/credits`.

## RTL

Arabic, Persian, Urdu and Hebrew read right to left. The normal UI uses
directional widgets (`EdgeInsetsDirectional`, `AlignmentDirectional`,
start/end). The board, the tray and the dice stay left to right
(`Directionality(textDirection: TextDirection.ltr)`), because clue sides are
physical positions.

## String inventory

Every user-visible string in `lib/features` and `lib/shared_widgets` moves to
`app_en.arb` with a `feature_element` key and a description. Mock data holds
keys or structured values, never English sentences. `tool/check_l10n.dart`
and its unit test fail on a leftover literal outside the allow-list, a missing
key, a changed placeholder or a missing plural form.

Numbers on dice, clue tiles, prices and the app name stay as they are in every
language. All game digits stay Western (0-9).

## What shipped (Part B)

- The picker lives in Settings (`settingsLanguage` row) and opens
  `language_sheet.dart`: "Device language" first, then one row per language
  that has an ARB file, with the native name on top and the English name
  under it, and a check on the current choice.
- `tool/translate_l10n.dart` fills `app_<locale>.arb` from `app_en.arb`. It
  swaps every `{placeholder}` and every digit run for a `ZXQnQZX` token first,
  keeps the `@@` line border between strings, repairs a file whose `@@locale`
  and name disagree, and puts a value back to English when a placeholder did
  not survive the round trip.
- 24 languages ship today: en, es, pt (base) with pt-BR and pt-PT, fr, de, it,
  nl, ru, uk, pl, cs, sk, hu, ro, bg, el, tr, sv, nb, da, fi, hr, sr, ca, hi.
  The picker shows exactly the languages the build supports, so a language
  appears as soon as its file exists. The rest of the catalog (Arabic,
  Persian, Hebrew, the Indian scripts, Chinese, Japanese, Korean, Indonesian,
  Malay, Vietnamese, Thai, Filipino) needs a run of the same tool; the public
  endpoint used for the first 24 throttled this machine and returns 302.
- The choice is kept in memory for the app run. A fresh start follows the
  device again. Saving it needs a storage package the project does not have.
- Debug knob: `--dart-define=FORCE_LOCALE=ru` starts the app in one language
  without a picker tap. `docs/reference/part_b_settings_ru.png` shows the
  Russian settings screen from the emulator.
- Fonts: `AppTextStyles` now lists `fontFamilyFallback`, so Cyrillic, Arabic,
  Devanagari, Chinese and Japanese text uses the system families.

## Tests

ARB consistency for all 45 languages, locale resolution, LocaleController
persistence, widget tests in en, de, ar, hi, ja and the pseudo-locale at the
existing test sizes, a board mirroring test for ar, and goldens for settings
and the language sheet in one LTR and one RTL language.
