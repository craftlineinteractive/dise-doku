# DiceDoku — asset credits

All third-party assets bundled with DiceDoku, with author, license and source.
Full license texts are in `assets/credits/licenses/`.

---

## Kenney — CC0 1.0 (public domain)

Created and distributed by **Kenney** (Kenney Vleugels) — https://www.kenney.nl
License: Creative Commons Zero 1.0 — https://creativecommons.org/publicdomain/zero/1.0/
Credit is not required for CC0, but is given here with thanks.

| Pack | Used for | License text |
|---|---|---|
| Board Game Icons 1.1 | `undo`, `restart`, `heart` icons (SVG) | `licenses/kenney_board_game_icons_cc0.txt` |
| Game Icons | 17 UI icons (PNG, white, 100 px) | `licenses/kenney_game_icons_cc0.txt` |
| Boardgame Pack v2 | reference dice + chip images | `licenses/kenney_boardgame_pack_cc0.txt` |
| Interface Sounds 1.0 | most UI SFX (tap, error, open/close, back, whoosh, toggle) | `licenses/kenney_interface_sounds_cc0.txt` |
| UI Audio | alternate click/switch SFX | `licenses/kenney_ui_audio_cc0.txt` |
| Digital Audio | positive/negative feedback SFX (win, lose, hint, hearts) | `licenses/kenney_digital_audio_cc0.txt` |
| Impact Sounds 1.0 | alternate impact SFX (die placement, coin) | `licenses/kenney_impact_sounds_cc0.txt` |
| Casino Audio 1.1 | dice and chip SFX (pickup, place, coin, dice roll) | `licenses/kenney_casino_audio_cc0.txt` |
| Music Jingles | all four jingles | `licenses/kenney_music_jingles_cc0.txt` |

---

## SunixMuz — CC BY 4.0 (**attribution required**)

Music from the **Casual/Mobile/Platformer Music Pack** (free version), by **SunixMuz**
(contact: snxone@gmail.com — channel: https://www.youtube.com/@SunixMuz).
Licensed under Creative Commons Attribution 4.0 — https://creativecommons.org/licenses/by/4.0/

Tracks used:

- "Beauty Night" — menu loop (`assets/audio/music/menu_loop.mp3`)
- "Chill Together" — gameplay loop (`assets/audio/music/game_loop.mp3`)
- "Bird Town" — alternative gameplay loop (`assets/audio/music/game_loop_alt.mp3`)

**Required attribution text** (keep it visible in the game's credits/about screen and in the store listing):

> Music by SunixMuz, licensed under CC BY 4.0
> https://www.youtube.com/@SunixMuz

License terms as supplied: `licenses/sunixmuz_music_pack_cc_by_4_0.txt`.
The tracks may not be sold or redistributed as standalone products or included in a music compilation.

---

## Fonts — SIL Open Font License 1.1

| Font | Designer | License | License text |
|---|---|---|---|
| **Fredoka** | Milena Brandão, Hafontia | SIL OFL 1.1 | `licenses/ofl_fredoka.txt` |
| **Lilita One** | Juan Pablo del Peral, Huerta Tipográfica | SIL OFL 1.1 | `licenses/ofl_lilita_one.txt` |

Both fonts are bundled unmodified. The OFL permits use and embedding in commercial applications;
the fonts themselves may not be sold on their own, and any modified version must not use the
reserved font names.

---

## Not used

- `puzzle-1-a.mp3` (loose file in the raw library) — unverified provenance, not bundled, no attribution needed.
- `kenney_ui-pack (1)` — not used; the DiceDoku UI is drawn in code.
- `Zip/` — duplicate archives of the packs above, not used.

---

## Lottie animations

No Lottie animation file is shipped yet: `assets/lottie/` holds only `.gitkeep`.
Every role uses its code-drawn fallback. Each Lottie file added later must get a
credit entry here with author, license and source URL, and include its
`assets/lottie/<file>.json` path (checked by `test/lottie/credits_lottie_test.dart`).
