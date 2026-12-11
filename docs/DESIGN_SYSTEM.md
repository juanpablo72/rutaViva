# Design system: Aurora

Aurora is Ruta Viva's visual language: soft indigo-to-magenta gradients, very rounded cards,
layered soft elevation and calm motion. All tokens live in `lib/core/theme/`; screens never
hardcode colors, radii or durations.

| File | Contents |
|---|---|
| `app_colors.dart` | Color tokens |
| `app_gradients.dart` | Hero gradient and its text scrim |
| `app_typography.dart` | Type scale (Plus Jakarta Sans) |
| `app_dimens.dart` | Radii, spacing scale, shadows |
| `app_motion.dart` | Durations, curve, reduce-motion helper |
| `app_theme.dart` | Light and dark `ThemeData` with component themes |

## Colors

### Brand tokens (from `CLAUDE.md`)

| Token | Hex | Use |
|---|---|---|
| primary | `#5B4BFF` | Main actions, "planned" pins, selected states (light theme) |
| primaryDark | `#3A2FC4` | Pressed states, dark header |
| secondary | `#FF5FA2` | Gradient end, highlights, favorites |
| accent | `#FFB547` | Budget highlights, warnings, food category |
| visited | `#12B886` | "Visited" decorative use (tints, rings) |
| visitedStrong | `#0E9F6E` | "Visited" pin fill and fills that carry a white icon |
| bgLight / surfaceLight | `#F6F5FF` / `#FFFFFF` | Light background / cards |
| textLight / textMutedLight | `#1B1B3A` / `#6B6B8D` | Text on light |
| bgDark / surfaceDark | `#0F0E1F` / `#1A1833` | Dark background / cards |
| hero gradient | `#5B4BFF → #B05CFF → #FF5FA2` | Headers, hero cards, login |

### Supporting tokens (added in Phase 0)

These were needed to build complete Material 3 color schemes. Each one was chosen to pass the
contrast rules below.

| Token | Hex | Why |
|---|---|---|
| primaryLight | `#9A8FFF` | Primary on dark surfaces. `#5B4BFF` on `#1A1833` is too dim for text. |
| error / errorOnDark | `#D32F45` / `#FF8A9A` | Error text and fills in light / dark |
| surfaceContainerLight | `#EEECFB` | Chips and tonal containers (light). Only `textLight` on top. |
| primaryContainerLight / Dark | `#E6E3FF` / `#2E2870` | Selected navigation indicator, tonal buttons |
| surfaceContainerDark | `#24214A` | Raised containers in dark |
| textDark / textMutedDark | `#F4F3FF` / `#A9A7C8` | Text on dark |
| outlineLight / outlineDark | `#8C8AAE` / `#6E6B96` | Text-field and button borders (≥ 3:1, they identify a control) |
| outlineVariantLight / Dark | `#E3E1F5` / `#2E2B52` | Dividers only. **Decorative**: never the sole boundary of a control |

### Verified contrast table

Ratios are computed with the WCAG 2.x relative-luminance formula. Targets: **4.5:1** for text,
**3:1** for icons, large text (≥ 24 px, or ≥ 18.5 px bold) and control boundaries.

| Foreground | Background | Ratio | Result | Rule |
|---|---|---|---|---|
| white | primary `#5B4BFF` | 5.39 | ✅ text | Filled buttons, planned pin icon |
| white | primaryDark `#3A2FC4` | 8.81 | ✅ text | |
| white | secondary `#FF5FA2` | 2.83 | ❌ | **Never** white text on secondary |
| white | accent `#FFB547` | 1.76 | ❌ | **Never** white text or icons on accent |
| white | visited `#12B886` | 2.55 | ❌ | **Never** white text or icons on visited |
| white | visitedStrong `#0E9F6E` | 3.39 | ✅ icons, large text only | Visited pin check icon |
| white | gradient mid `#B05CFF` | 3.61 | ⚠️ large text only | Use the scrim (below) |
| textLight | secondary | 5.86 | ✅ text | `onSecondary` |
| textLight | accent | 9.45 | ✅ text | `onTertiary` |
| textLight | visited | 6.51 | ✅ text | Visited chips |
| textLight | bgLight | 15.36 | ✅ text | |
| textLight | surfaceLight | 16.61 | ✅ text | |
| textLight | primaryContainerLight `#E6E3FF` | 13.28 | ✅ text | `onPrimaryContainer` |
| primary | primaryContainerLight `#E6E3FF` | 4.31 | ❌ | Use `textLight` there instead |
| textLight | surfaceContainerLight `#EEECFB` | 14.26 | ✅ text | |
| textMutedLight | surfaceContainerLight `#EEECFB` | 4.38 | ❌ | Muted text only on bg/surface |
| textMutedLight | bgLight | 4.72 | ✅ text | |
| textMutedLight | surfaceLight | 5.11 | ✅ text | |
| primary | surfaceLight | 5.39 | ✅ text | Links, text buttons |
| primary | bgLight | 4.99 | ✅ text | |
| error `#D32F45` | surfaceLight | 4.93 | ✅ text | |
| error `#D32F45` | bgLight | 4.56 | ✅ text | |
| white | error `#D32F45` | 4.93 | ✅ text | `onError` (light) |
| outlineLight `#8C8AAE` | surfaceLight | 3.30 | ✅ boundary | Field borders |
| outlineLight `#8C8AAE` | bgLight | 3.05 | ✅ boundary | |
| textDark `#F4F3FF` | bgDark | 17.33 | ✅ text | |
| textDark `#F4F3FF` | surfaceDark | 15.63 | ✅ text | |
| textDark `#F4F3FF` | surfaceContainerDark `#24214A` | 13.73 | ✅ text | |
| textDark `#F4F3FF` | primaryContainerDark `#2E2870` | 11.56 | ✅ text | |
| textMutedDark `#A9A7C8` | surfaceDark | 7.40 | ✅ text | |
| textMutedDark `#A9A7C8` | bgDark | 8.20 | ✅ text | |
| textMutedDark `#A9A7C8` | surfaceContainerDark | 6.50 | ✅ text | |
| primaryLight `#9A8FFF` | surfaceDark | 6.34 | ✅ text | Primary in dark |
| primaryLight `#9A8FFF` | bgDark | 7.02 | ✅ text | |
| primaryLight `#9A8FFF` | surfaceContainerDark | 5.57 | ✅ text | |
| textLight | primaryLight `#9A8FFF` | 6.13 | ✅ text | `onPrimary` (dark) |
| secondary | surfaceDark | 6.06 | ✅ text | |
| accent | surfaceDark | 9.78 | ✅ text | |
| visited | surfaceDark | 6.73 | ✅ text | |
| errorOnDark `#FF8A9A` | surfaceDark | 7.65 | ✅ text | |
| errorOnDark `#FF8A9A` | bgDark | 8.48 | ✅ text | |
| textLight | errorOnDark `#FF8A9A` | 7.40 | ✅ text | `onError` (dark) |
| outlineDark `#6E6B96` | surfaceDark | 3.44 | ✅ boundary | |
| outlineDark `#6E6B96` | bgDark | 3.81 | ✅ boundary | |

### Text on the hero gradient

White text fails on the violet and magenta stops of the gradient. Any text placed over the
gradient sits on `AppGradients.heroScrim` (black at 30 %), which gives:

| Stop | With scrim | White text ratio |
|---|---|---|
| `#5B4BFF` | `#4034B2` | 8.93 ✅ |
| `#B05CFF` | `#7B40B2` | 6.52 ✅ |
| `#FF5FA2` | `#B24271` | 5.37 ✅ |

`GradientHeader` (`lib/core/widgets/`) applies the scrim automatically.

### Map pins

| Pin | Fill | Icon | Icon contrast | Border |
|---|---|---|---|---|
| Planned | primary | bookmark, white | 5.39 ✅ | 2.5 px white |
| Visited | visitedStrong | check, white | 3.39 ✅ | 2.5 px white |

The pin fill against OSM park green (`#C8FACC`) is 2.90, which is why every pin has a white
border: the white ring separates the pin from any tile color, and the icon shape (bookmark vs.
check) distinguishes the two states without relying on color.

## Typography

Plus Jakarta Sans (SIL Open Font License, `assets/fonts/OFL.txt`), bundled in five static weights:
Regular 400, Medium 500, SemiBold 600, Bold 700, ExtraBold 800. Static files are used instead of the
variable font because Flutter does not map `FontWeight` to variable-font axes automatically.

| Role | Size / weight |
|---|---|
| display L/M/S | 48 / 40 / 34, 800–700 |
| headline L/M/S | 30 / 26 / 22, 700 |
| title L/M/S | 20 / 16 / 14, 700–600 |
| body L/M | 16 / 14, 400 |
| body S | 12, 500, muted |
| label L/M/S | 15 / 13 / 11, 700–600 |

## Shape, spacing and elevation

- Radii: 12, 16, **20 (cards)**, **28 (hero cards, sheets, dialogs)**, pill buttons.
- Spacing: 4-point scale — 4, 8, 16, 24, 32, 48.
- Shadows are tinted indigo (`AppShadows.soft`, `AppShadows.raised`) instead of grey, so elevation
  feels light. Material elevation is 0 for cards and app bars.
- Touch targets: at least 48 × 48 dp (buttons are 52 dp tall).

## Motion

- Durations: 200 ms (short), 280 ms (medium), 350 ms (long); curve `easeOutCubic`.
- `AppMotion.of(context, duration)` returns zero when the system "remove animations" setting is on.
- Page transitions: `FadeForwardsPageTransitionsBuilder` on Android, Cupertino on iOS.
