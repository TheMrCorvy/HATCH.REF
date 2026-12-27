# Terminal component library

Use [AppTheme](../../apps/mobile/lib/core/theme/app_theme.dart) and [AppPalette](../../apps/mobile/lib/core/theme/app_palette.dart) for color and typography. The [screen flow](04-screens-flow-and-navigation.md) specifies where these components appear.

## 1. Buttons and choices

[RetroButton](../../apps/mobile/lib/core/widgets/retro_button.dart) handles taps, bounds, color, optional icons and accessible labels for all controls. It removes prompt arrows from supplied labels and renders uppercase text. Actions and steppers use spaced brackets. The navigation style uses tight brackets with no surrounding box. The choice style frames presets and prices with a thin square outline and a slightly heavier bottom edge. Selected controls and primary actions invert the current palette. A null callback disables a button.

The visible surface follows its text, optional icon and compact padding. A transparent touch area keeps controls at least 44 logical pixels high and wide where space permits. Each care button fits the opening bracket, icon, label and closing bracket on one line. Roster actions, palettes and welcome presets wrap onto additional rows. Each theme button previews its own ink, background and accent beside its text label.

[TerminalSubTabBar](../../apps/mobile/lib/core/widgets/terminal_sub_tab_bar.dart) distributes the space around content-sized controls. [RetroBottomNav](../../apps/mobile/lib/core/widgets/retro_bottom_nav.dart) maps the same control to `[ROOM]`, `[SHOP]`, `[SWAP]` and `[CONF]`. The bottom strip has one top rule and a solid background. Only the selected label receives an inverted rectangle. [TerminalDialog](../../apps/mobile/lib/features/shared/terminal_dialog.dart) supplies scrollable content, Cancel and a configurable confirmation action for purchases and welcome messages.

## 2. Frames and rows

[CameraReticleOverlay](../../apps/mobile/lib/core/widgets/camera_reticle_overlay.dart) owns the border, four painted marks and content inset. Text glyphs used to draw over labels and scrolling cards. The new marks start five logical pixels inside the inner canvas and extend eight pixels. A two-pixel outer inset and sixteen-pixel inner gutter keep clipped content clear even during scrolling and text scaling. Only the optional background scene fills the gutters.

[SpecimenCard](../../apps/mobile/lib/features/shared/terminal_sections.dart) highlights the selected catalog entry or deployed kaiju with a heavier outline and a contrasting fill. [StatRow](../../apps/mobile/lib/features/shared/stat_row.dart) wraps long values below labels in controls, game info and growth. [DottedDivider and TerminalSectionHeader](../../apps/mobile/lib/core/widgets/dotted_divider.dart) separate rows and title sections.

## 3. Shared screen elements

[TerminalShell](../../apps/mobile/lib/features/shared/terminal_shell.dart) owns the LCD grid, stripes, optional balance and log, PID and navigation. The [shared bars](../../apps/mobile/lib/core/widgets/system_header_bar.dart) show credits on Room and Shop. Room places `PID: 8832` at the left of that bar using the footer's bodySmall style. All other screens show it once in the footer. This placeholder has no account or authentication semantics.

[TerminalLogPanel](../../apps/mobile/lib/core/widgets/terminal_log_panel.dart) has three lines of scrollable space at the selected text scale. It strips leading prompts from incoming lines, including older plugin strings, and displays a single `>` before the first entry. The old list stayed at the top as events arrived below the viewport. Follow the newest entry at the bottom on every append, even for repeated results and a full history. Keep older entries scrollable. Briefly fade the latest line into view so a repeated action with identical results remains visible. Built-in messages use sentence case, with names preserved. Custom greetings keep the player's capitalization.

## 4. Meters and decorations

[VitalMeterCard and TerminalProgressBar](../../apps/mobile/lib/core/widgets/terminal_progress_bar.dart) share percentage clamping and block rounding. Each of Room's three framed meters has one header above its ten segments. Place the uppercase stat name at the left and the accent percentage at the right, with at least four logical pixels between them. Use a 16-pixel label style for both. Fit each field within its share of the row so a long name and `100%` stay visible together. Keep all three bars level as the values change.

[TerminalStripe](../../apps/mobile/lib/features/shared/terminal_sections.dart) wraps [HazardStripeDecoration](../../apps/mobile/lib/core/widgets/hazard_stripe_decoration.dart) in shared padding. All decorations follow the selected palette.
