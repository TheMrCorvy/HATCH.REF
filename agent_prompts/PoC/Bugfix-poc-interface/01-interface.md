# Phone interface corrections

All paths are relative to `apps/mobile/`.

## Step 1. Shared components

Read the linked specifications. Use `lib/core/widgets/retro_button.dart` for uppercase controls, including tabs. Match the compact bottom strip in `../PoC-improvements/7.png` with unnumbered bracketed labels. Size the visible button to the content and leave the minimum touch area transparent. Reserve a gutter inside `camera_reticle_overlay.dart`. Consolidate credit and player bars in the shell and format the rolling log once in `terminal_log_panel.dart`.

Place each leading icon inside its action brackets. In `lib/features/shared/terminal_shell.dart` show the existing small PID once, left of credits on Room and in the footer elsewhere. Follow appended log entries even when history reaches capacity.

> **NEXT STEP** Proceed to [Step 2](#step-2-screens).

## Step 2. Screens

In `lib/features/`, separate shop inspection from price confirmation, keep deployment independent of the viewed growth subject, and replace technical copy in settings and customization. Use the ordered phases and a seven-day sample chart in `evolution/view/`. Preserve the static lifecycle and credit rules. In `lib/features/settings/view/settings_screen.dart` combine controls and customization in one scroll view. Remove simulated refresh. Use `lib/features/room/logic/room_clock.dart` for a local-time default and persisted time adjustment from 0 (00:00) to 100 (23:59).

> **NEXT STEP** Proceed to [Step 3](#step-3-room).

## Step 3. Room

Show only the type in `lib/features/room/view/room_screen.dart`. Align the lower floor and both render paths in `lib/core/sprite_engine/` and `lib/core/dither_engine/kaiju_game.dart`. Check the skyline, feet and action poses.

In `lib/features/room/logic/` resolve the scene and actions from state and the manifest. Share recovery checks with `lib/plugins/executors/generic_user_action_executor.dart`. Allow matching actions at zero and Sleep when Joy needs Play but Energy is low. Recheck all meters after each tap and keep navigation available. Format actual changes in `lib/plugins/executors/action_message.dart`.

Use `assets/manifests/poc_default_manifest.json` for primary recovery stats, icon names, timing, gains, sunrise and sunset. Drive the sky, city and kaiju tones from the same running clock. In `lib/core/sprite_engine/sleep_motion.dart` animate the walk, turn, curl and breathing. In `lib/state/sleep_recovery.dart` use 1% as the sleeping Energy floor and add 5% per complete five seconds after entry, including elapsed offline time. Charge 10 Fullness once on entry and replace sleeping Energy decay with recovery. Keep sleep across saves, disable its button during rest, and rise into an allowed Eat or Play.

In `lib/features/room/logic/room_lifecycle.dart`, refresh the clock and sleeping specimens on Android resume. Verify the pose and Energy catch up when the app is paused during the walk and that a second resume never repeats a gain.

> **NEXT STEP** Proceed to [Step 4](#step-4-documentation-sync-and-verification).

## Step 4. Documentation sync and verification

> **FINAL STEP — DOCUMENTATION SYNC & VERIFICATION**
>
> Exercise narrow layouts, button bounds, navigation, cancel, confirm, insufficient funds, switching, settings and growth. Check repeated logs, each recovery path, clock rollover, lighting and both sleep poses. Run `flutter analyze --no-pub` and `flutter test --no-pub` from `apps/mobile/`. Inspect rendered screens where possible. Compare the changes to each linked domain spec and update any discrepancies in this task.
