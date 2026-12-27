# Design: 01 Design System and Theming (Flutter)

This document details the unified design system for the **Unix Tamagotchi**, implemented using **Flutter ThemeData**. The app utilizes a single visual style: a **Tactical 1-Bit Cyber-Specimen OS** combining a 1-bit dithered pixel art aesthetic with an industrial terminal UI.

---

## 1. Design System Philosophy

The design uses a unified **Industrial Diagnostic Terminal** layout, typography (`VT323`), and 1-bit dithered aesthetic. While the structural theme is unified, the semantic color tokens (`background`, `foreground`, `accent`) are dynamically driven by the active `PALETTE` customization plugin (defaulting to **Classic Khaki**, with free PoC alternatives **Moss LCD**, **Honey Amber** and **Frost Blue** — see [Customization/01-customization-overview.md](../Customization/01-customization-overview.md)). All widgets must read colors from `Theme.of(context)` or `AppPalette` tokens rather than hardcoding hex literals, and the active `background`/`foreground` colors are passed directly to `bayer_dither.frag` via `uColorLight` and `uColorDark`.

```mermaid
flowchart TD
    ThemeRoot["Riverpod Theme Provider\n(Reads active PALETTE customization plugin)"]
    ThemeData["Unified Terminal Theme\n- Font: VT323\n- Default Palette: Khaki, Charcoal, Copper\n- UI: Bracket Buttons, Hazard Stripes\n- Shader Uniforms: uColorLight / uColorDark"]

    ThemeRoot --> ThemeData
```

---

## 2. Color Palettes & Semantic Tokens

The default palette uses background, foreground, surface, accent, disabled and emergency tokens. Alternate palettes supply their own values. Only the dithered viewport uses a two-color output.

### Unified Terminal Palette

| Semantic Token       | Hex       | Purpose                                                                                          |
| :------------------- | :-------- | :----------------------------------------------------------------------------------------------- |
| `background`         | `#C5BEAA` | Warm khaki/cream LCD surface with subtle grid texture (matches `Desing References/Godzila.webp`) |
| `foreground` / `ink` | `#141512` | Deep charcoal/black for text, borders, Kaiju titan sprites, atomic breath blast                  |
| `accent`             | `#B85E2B` | Warm copper/amber for stat values, active selections, highlights                                 |
| `surface`            | `#D0C9B6` | Alternate panel fill                                                                             |
| `disabled`           | `#7A7669` | Muted controls                                                                                   |
| `emergency`          | `#B72828` | Crimson red — ONLY for critical failure, reactor meltdown, and reboot states                     |

---

## 3. Typography & UI Language

### Typography

- **Font**: VT323 (Monospace)
- **Usage**: Used universally across all UI text, labels, buttons, and system outputs.

### Terminal UI Language

- Use uppercase button labels without a prompt arrow. Brackets frame actions such as `[ EAT ]` and `[ ACQUIRE ]`. Bottom navigation uses compact brackets such as `[ROOM]`, with inverted ink behind the current label. Steppers use `[ - ]` and `[ + ]`. Choices and prices use short fitted frames.
- Use sentence case for instructions, descriptions, labels and log messages. Keep generated names intact. Room places the small `PID: 8832` at the left of the credits bar. All other screens keep PID in the footer. Only Room and Shop show credits.
- **Visual Benchmark**: The rendering aesthetic directly mirrors `Desing References/Godzila.webp`, displaying a massive Kaiju looming over city skylines with atomic breath rendered using ordered Bayer matrix dithering.
- **Decorations**: Hazard caution stripes (diagonal black/cream) mark decorative borders and warnings. Inset corner strokes frame viewports and scrollable panels. See the [component library](02-terminal-component-library.md).

---

## 4. Flutter ThemeData Implementation (`lib/core/theme/app_theme.dart`)

[AppTheme](../../apps/mobile/lib/core/theme/app_theme.dart) builds `ThemeData` from the selected [AppPalette](../../apps/mobile/lib/core/theme/app_palette.dart). Use `GoogleFonts.vt323` for terminal text and derive widget colors from the current palette. The shader receives the matching background and ink values.

The PoC manifest defines Classic Khaki, Honey Amber, Moss LCD and Frost Blue. The current app requests VT323 through `google_fonts` but has no bundled font file. Verify a first launch without connectivity before promising exact offline typography.

### Alternate displays

Keep the original palette IDs so existing offline settings resolve. Amber previously inverted the room and the saturated green reduced detail. Each alternate now keeps dark ink on a lighter field. Use the same tokens for the bundled manifest and offline presets. Require at least 4.5:1 for alternate ink, accent and emergency on both panel fills. Classic Khaki retains its existing colors.

| Theme       | Background | Ink       | Surface   | Accent    | Emergency | Disabled  |
| ----------- | ---------- | --------- | --------- | --------- | --------- | --------- |
| Honey Amber | `#EBC58F`  | `#392019` | `#F5D7AB` | `#893617` | `#932035` | `#836344` |
| Moss LCD    | `#DDE1AE`  | `#26382A` | `#EAECC7` | `#385B43` | `#8D2934` | `#68734F` |
| Frost Blue  | `#C7DDE6`  | `#192C49` | `#DBEEF2` | `#364C96` | `#952B4B` | `#627589` |

### Palette input validation

AppPalette reads six RGB or eight ARGB hex digits with an optional leading
`#` or `0x`. Missing, malformed and non-string tokens previously risked transparent
colors or cast errors. Each now falls back independently to its Classic Khaki
value, except surface which inherits the resolved background. A supplied
disabled token controls muted elements.
