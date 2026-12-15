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
