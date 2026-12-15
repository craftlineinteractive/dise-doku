# Sound choices

Every sound role plays a main file by default. To swap one sound, change one
line in `lib/core/audio/sfx_choices.dart`:

```dart
Sfx.placeDie: SfxVariant.alt2,
```

The values are `SfxVariant.main`, `SfxVariant.alt1`, and `SfxVariant.alt2`.
The file names come from `lib/core/audio/sfx.dart` and point into
`assets/audio/sfx/` and `assets/audio/sfx_alternates/`.

Audition all variants in the debug Sound lab at `/dev/sound-lab`. Its text box
shows the map in the exact form to paste into `sfx_choices.dart`.

TODO: remove the unused alternates before release.
