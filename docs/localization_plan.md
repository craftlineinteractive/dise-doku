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

## Tests

ARB consistency for all 45 languages, locale resolution, LocaleController
persistence, widget tests in en, de, ar, hi, ja and the pseudo-locale at the
existing test sizes, a board mirroring test for ar, and goldens for settings
and the language sheet in one LTR and one RTL language.
