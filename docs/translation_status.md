# Translation status

## Part B additions

The public Google translate endpoint (`translate.googleapis.com`) is throttled
on this machine right now: it answers HTTP 429 for the next language. So the
new Part B strings are not machine translated yet.

To keep every shipped ARB complete, each of the 24 shipped languages got the
English value for these keys. The app shows English for them until the
translator runs again:

- `featureNew`
- `featureLimitedMoves`
- `featureDecoys`
- `featureChest`
- `featureClearDecoys`
- `featureReveal`
- `gameClearDecoysTutorial`
- `levelCompleteWord`
- `levelContinue`
- `allLevelsCompleted`
- `chestEveryTen`
- `chestLocked`
- `chestLevelsToChest`
- `chestTapToOpen`
- `chestTitle`
- `rewardClaimReward`

Run `C:/flutter/bin/dart run tool/translate_l10n.dart` when the endpoint
works, then `C:/flutter/bin/flutter gen-l10n` and `flutter test`.

## Persistent data layer additions

Three more keys were added with English fallback in every ARB:

- `toastProgressReset`
- `toastNotEnoughCoins`
- `noHeartsReady`

`tool/translate_l10n.dart` was tried once more: it did not finish within three
minutes (the endpoint is still throttled) and was stopped. It is not retried
in a loop. The 3 keys above and the Part B keys show English until the
translator runs again.

## Ads additions

Three new keys were added to the English template and given the English
fallback in every shipped ARB (not retried against the throttled endpoint):

- `settingsPrivacyOptions`
- `adLoading`
- `toastAdNotAvailable`

Run `C:/flutter/bin/dart run tool/translate_l10n.dart` when the endpoint works,
then `C:/flutter/bin/flutter gen-l10n` and `flutter test`.
