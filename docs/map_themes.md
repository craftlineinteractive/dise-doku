# Map section themes

Each section `s` (1..100) uses:

```text
base = (s - 1) % 10
variant = (s - 1) ~/ 10          // 0..9
```

The 10 base themes give the overall look. The variant shifts every base colour
in HSL by `36 * variant` degrees of hue (one full hue circle over 10
variants), plus a small alternating lightness shift:
`(variant.isEven ? +1 : -1) * (0.015 + 0.01 * (variant % 3))`.
Decor kinds, density and seed change with the variant and the chunk.

## 10 base themes

| # | Theme (l10n key) | Background stops | Path / traveled | Decor kinds | Gate |
|---|---|---|---|---|---|
| 1 | Sunny Meadow `mapThemeSunnyMeadow` | `#BFE9FF`, `#D9F5D0`, `#A8DE8C` | `#7C8F5A` / `#4E9E3A` | round tree, flower, hill, cloud | wooden arch |
| 2 | Sandy Shore `mapThemeSandyShore` | `#9FE3FF`, `#CFF5FF`, `#FFE7B0` | `#A58A5B` / `#E0A43A` | wave, palm, shell, boat | rope arch |
| 3 | Pine Forest `mapThemePineForest` | `#BFE8DA`, `#7FC8A9`, `#2E6B5A` | `#6C7D53` / `#3E8E58` | pine, mushroom, log, hill | log arch |
| 4 | Snowy Peaks `mapThemeSnowyPeaks` | `#D9F1FF`, `#F2FBFF`, `#C8DDF2` | `#9AB3CC` / `#4E86C7` | snow cap, snowman, flake, cloud | ice arch |
| 5 | Desert Dunes `mapThemeDesertDunes` | `#FFE0A3`, `#FFD08A`, `#F2A65A` | `#C99A55` / `#D9822B` | cactus, dune, sun, rock | stone arch |
| 6 | Cherry Garden `mapThemeCherryGarden` | `#FFD9E8`, `#FFE9F2`, `#F7B6CF` | `#B57C8E` / `#E0568C` | blossom tree, petal, lantern, hill | red torii |
| 7 | Cloud Kingdom `mapThemeCloudKingdom` | `#B9D4FF`, `#DCE9FF`, `#F4F0FF` | `#8C97C7` / `#5E7BE0` | cloud, rainbow arc, star, hill | white arch |
| 8 | Crystal Caves `mapThemeCrystalCaves` | `#2B2350`, `#3D2E6B`, `#1A1738` | `#6D5FA8` / `#49D6C8` | crystal, rock, glow dot, stalactite | purple arch |
| 9 | Autumn Hills `mapThemeAutumnHills` | `#FFE0B8`, `#F7C08A`, `#D98A5A` | `#A66A45` / `#D95F2B` | leaf tree, pumpkin, leaf, hill | orange arch |
| 10 | Night Sky `mapThemeNightSky` | `#141B3A`, `#1E2A5C`, `#2B1F52` | `#47518A` / `#7C8CFF` | moon, star, hill, glow dot | navy arch |

All background stops are flat vertical gradient stops only. Shapes, decor,
nodes and gates use solid fills; there are no borders, shadows, blurs or 3D
lips on the map.

## 100 distinct sections

| Section | Base theme | Variant | Hue shift |
|---|---|---|---|
| 1 | Sunny Meadow | 0 | 0° |
| 2 | Sandy Shore | 0 | 0° |
| ... | ... | ... | ... |
| 10 | Night Sky | 0 | 0° |
| 11 | Sunny Meadow | 1 | 36° |
| 12 | Sandy Shore | 1 | 36° |
| ... | ... | ... | ... |
| 21 | Sunny Meadow | 2 | 72° |
| 55 | Desert Dunes | 5 | 180° |
| 91 | Sunny Meadow | 9 | 324° |
| 100 | Night Sky | 9 | 324° |

Distinctness metric: weighted RGB distance
`sqrt(2 * dR^2 + 4 * dG^2 + 3 * dB^2)` over 0..255 channels, where the
distance uses the background top colour and the path colour separately.
Every pair of sections must differ by at least 14 in background top or at
least 14 in path colour. Contrast is checked with WCAG relative luminance:
node numbers vs their node fill >= 4.5:1, header title vs background >= 4.5:1,
dark banner text vs navy pill >= 4.5:1.

## Decor placement rules

- Decor sits only in the side margins; a shape centre must be at least
  `decorRoadClearance` (58 dp) from the road spline and at least
  `nodeRadius + decorNodeClearance` from every node centre.
- Per chunk: deterministic `XorShift32(hash(section, chunk, variant))`, at
  most 14 shapes, density 0.75..1.0 by variant.
- Static decor and background are cached as one `ui.Picture` per
  `(section, chunk, width)` in an LRU of 12.

## Theme goldens

`test/map/goldens/` has one golden per base theme (sections 1..10) and three
variant goldens (11, 55, 100). Each golden shows one full chunk with its road,
nodes and decor. The map lab at `/dev/map-lab` shows all 100 palettes.
