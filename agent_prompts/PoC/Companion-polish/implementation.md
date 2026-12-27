# Implementation

## Step 1

Use `pnpm emu doctor`, `pnpm emu start`, `pnpm game install` and `pnpm visual capture` to inspect the isolated build. Record the current room, city and sky pixels without companions for a temporary comparison.

Continue to [Step 2](#step-2).

## Step 2

In `apps/mobile/lib/plugins/`, expose composable drawing functions for the room furnishings, sky details and city layers. Preserve offsets, order and grayscale. Connect the bundled scene composition through `apps/mobile/assets/manifests/default_manifest.json`. Retain the phase limits on remote scenes and player placement.

Continue to [Step 3](#step-3).

## Step 3

Update `apps/mobile/lib/core/sprite_engine/kaiju_definition.dart` and `apps/mobile/lib/core/naming/`. Replace recognized old generated names consistently on save load in `apps/mobile/lib/models/`. Preserve other names and IDs. Check the lab, store and roster. Tune manifest themes and `apps/mobile/lib/core/theme/app_palette.dart` together, keeping Classic Khaki.

Continue to [Step 4](#step-4).

## Step 4

In `apps/mobile/lib/core/sprite_engine/` and `apps/mobile/lib/core/dither_engine/kaiju_game.dart`, draw original silhouettes and articulated poses. Coordinate steps with travel, separate approach, tuck and wake, and respect configured action durations.

Continue to [Step 5](#step-5).

## Step 5

Sync the governing documentation. Check pixel equivalence of the environment, both types, migration, palette contrast and sleep geometry. Run `pnpm quality` and repeat lab captures, sleep and travel playtests. Inspect errors, leave baseline approval to the operator and close the isolated lab and owned emulator session.

### Verification record

- The original renderer and the manifest composition produced identical environment RGBA values for five clock times (midnight, sunrise, noon, 17:59 and 20:00). At each time compare three door angles, the city, two room sky heights and the extended city sky. The Classic Khaki day screenshot changed only within the type label and companion bounds. No visual baseline was approved.
- Exercise both types on the API 37 emulator. Check the three alternate selections in Settings. Play Sleep, Play and Sleep again. The local recording is `artifacts/lab/poc-gameplay.mp4`. These are isolated lab saves and use the offline font fallback.
- Compare the previous generator and migration table by type and tier. All 41 names map to distinct new names. The migration leaves unrecognized strings intact. The existing palette IDs keep prior selections working.
- The initial paired five-second Room samples measured 17.38 FPS before and 17.39 FPS after on the debug emulator. Later runs varied from 16.78 to 57.92 FPS, with two warm repeats at 16.79 FPS. Measure on physical hardware in profile mode before claiming the 30 FPS target. The gameplay timers and Bayer pipeline are unchanged.
- `pnpm quality` passed with 105 Flutter tests in each run and no new usage exceptions or analyzer settings. Test changes cover the new names, theme tokens, distance-based travel, a staged climb and wake, and resuming an interrupted wake. Sleep, travel and tab playtests passed. The lab and its emulator session were closed.

Continue to [Step 6](#step-6).

## Step 6

Reproduce the reported Flutter splash on the regular package with `pnpm start`. Use the [emulator controls](../../../Documentation/DevOps/03-emulator-control.md) and [mobile launcher](../../../Documentation/Architecture/03-monorepo-structure.md). Check ADB and Android service readiness independently of the lab. Share the checked startup path in `tools/emulator/` with `scripts/start-mobile.ps1`. Keep existing devices and user data intact.

Continue to [Step 7](#step-7).

## Step 7

Replace the baby face in `apps/mobile/lib/core/sprite_engine/kaiju_face.dart` with a stepped reptilian profile. Rework the ridge and jaw motion in the shared renderer, including the doorway view, meals and breath. Keep the room, anchors and saved identities unchanged.

Continue to [Step 8](#step-8).

## Step 8

Verify the normal launch on a fresh boot and a reused emulator. Check both silhouettes, sleep and travel in the isolated lab. Run `pnpm quality`, synchronize the launcher and sprite documentation and close the lab and owned emulator session.

### Follow-up verification

- The regular API 37 emulator displayed the Flutter splash while Android services hung. The captured log showed system and System UI ANRs, repeated blocking garbage collection waits in `system_server` and a stalled `am force-stop` despite the completed boot flag. The existing session disconnected during inspection. A separate emulator session that restored the saved machine state reproduced the hang.
- Using `pnpm start` with a cold boot restored the saved Boltbud and Frost Blue selection in the city. Android reported 19.378 seconds to display the app after the first launch and 7.305 seconds on a reused device, excluding emulator boot and build. No user data was cleared. The launcher tests include timeouts, missing services and a responsive guest.
- Inspected 24 poses across both specimens and verified the jaw gap for resting, eating and sleeping. The live images are `artifacts/lab/pipscale-room.png`, `artifacts/lab/regular-start.png` and `artifacts/lab/pipscale-sleep.png`. The recording at `artifacts/lab/kaiju-review.mp4` covers Eat, Play and Sleep. The isolated sleep, travel and tab playtests passed without reported errors. The shop capture has no approved baseline, so the portrait review was manual.

- A third `pnpm start` after the lab installation cold booted Android and displayed the regular game in 7.495 seconds after launch. The lab and all owned emulator sessions were closed. `pnpm quality` passed with nine host tests and 107 Flutter tests in each run. The analyzer settings and reviewed usage exceptions are unchanged.

Continue to [Step 9](#step-9).

## Step 9

Restore the original companion artwork from `79061d4` in `apps/mobile/lib/core/sprite_engine/`. Apply the same geometry and shading to the portraits. Retain the new identifiers and names, care rules, room design, palette choices, saved state, travel and wake timing, and Android startup fix. Remove descriptions of features specific to the rejected art.

Continue to [Step 10](#step-10).

## Step 10

Compare the restored sprites to the original render, verify the game in the isolated lab and run `pnpm quality`. Synchronize the design, catalog and naming documentation. Close the lab and owned emulator session.

### Restoration checks

- Compared both types against the renderer from `79061d4` at noon and midnight. All 28 full-frame RGBA comparisons matched, covering the initial idle pose and three stride positions in both doorway directions. All four curled poses matched outside the animated sleep mark. The new test checks original eye, snout, crown and dorsal plate pixels in place of the discarded hinged-jaw test.
- The sleep, travel and tab playtests passed. The shop lacks an approved baseline, so portraits were checked visually alongside the roster. The regular app opened the existing save via `pnpm start`. See `artifacts/lab/restored-pipscale.png`, `restored-boltbud.png`, `restored-sleep.png` and `restored-normal.png`. The lab and owned emulator were closed.
- `pnpm quality` passed with nine host tests and 107 Flutter tests in both orders. Reviewed the 15 branch tokens in `KaijuPixels.draw`. They select doorway orientation, pose timing, layered tail placement and action effects. Kept that draw order together and the individual drawing routines separate. No analyzer settings or usage exceptions changed.

Continue to [Step 11](#step-11).

## Step 11

Check the old city actions in the isolated game lab. Keep the [care rules](../../../Documentation/Features/01-core-kaiju-actions.md), [in-flight target](../../../Documentation/Features/03-kaiju-inventory-and-switching.md) and [navigation](../../../Documentation/Design/04-screens-flow-and-navigation.md). In `apps/mobile/lib/state/` stop a transient pose on tab change and retain the existing cancellation on an enabled action. The operator chose to lock care during scene travel.

Continue to [Step 12](#step-12).

## Step 12

Coordinate the companion and city through one frame in `apps/mobile/lib/core/dither_engine/kaiju_game.dart`. Read action and construction timing from `apps/mobile/assets/manifests/default_manifest.json`. In `apps/mobile/lib/plugins/city/` add the plant, collapse and repair crew. In `apps/mobile/lib/core/sprite_engine/` animate the approach, pickup, bite, return and charged beam. Preserve the standing artwork and room.

Continue to [Step 13](#step-13).

## Step 13

Check animated frames, restoration, interruption, travel and timers. Compare the idle city against the pre-change lab capture. Run device playtests, inspect errors and close the isolated lab, leaving the existing emulator open. Sync documentation, then run `pnpm quality`.

### City checks

- Verified the prior retracting beam and stationary meal in the isolated API 37 lab. Sampled 40 frames for each companion. Checked Pipscale at noon in Classic Khaki and Boltbud at midnight in Honey Amber. Switching tabs cut off the beam, and switching to Eat after impact showed repairs continuing behind the plant. Sleep, travel and tab playtests passed.
- No approved city baseline exists. The temporary comparison from `ac5ab174-8486-4570-8284-79847c7ccf43` to `f257863b-886b-4b82-a527-a61e87548c09` found zero changed pixels across the idle screen. Repeated the original silhouette and sleep comparisons from Step 10. Day and night street tests verify that the plant and crew leave no pixels behind.
- On the warmed debug emulator, five seconds idle measured 16.66 FPS and the same interval during Play and repair measured 16.18 FPS. See `artifacts/lab/perf/city-idle.json` and `city-play.json`. Physical-device profile performance remains unverified.
- `pnpm quality` passed with nine host tests and 117 Flutter tests in each order. The new cases cover timing, repeated hits, beam cutoff, both walks, repairs, invalid manifest timing and interruptions. No new complexity or duplicate-body findings, dependency changes, analyzer settings or usage exceptions.

Continue to [Step 14](#step-14).

## Step 14

In `apps/mobile/lib/core/widgets/terminal_progress_bar.dart`, move the percentage from its own line to the right of the name above the segments. Reduce both text sizes locally and allow long names and three-digit values to fit narrow cards. Preserve the palette, meter math and shared theme.

Continue to [Step 15](#step-15).

## Step 15

Test the header geometry at narrow and regular widths and with enlarged text. Check the city on Android with Fullness at 100%. Sync the component library and wireframe, run `pnpm quality` and close the isolated lab.

### Meter checks

- The former separate percentage line failed all three header alignment tests. At card widths of 120 and 88 logical pixels, including double text scale at 88, both fields now fit on one line above each level bar.
- The isolated API 37 lab showed 8%, 100% and 75% together without errors. The temporary city comparison from `baeeb8f4-32f0-498f-9c75-54bab9c04ca7` to `857aab08-ac32-43a9-b8ae-3d5afc2d83c5` showed the shorter header and additional viewport height. See `artifacts/lab/meters-after.png` and `artifacts/lab/meters-regular.png`. Closed the lab and verified the existing save with `pnpm start`.
- `pnpm quality` passed with nine host tests and 120 Flutter tests in both orders. No dependency, analyzer or usage exception changes.

Continue to [Step 16](#step-16).

## Step 16

Reproduce full meters and sleep in the game lab. Use the shared decision in `apps/mobile/lib/plugins/executors/action_requirements.dart` for both buttons and commands. Gate on the configured recovery stat, keep the empty-stat rules and retain travel locks.

Continue to [Step 17](#step-17).

## Step 17

In `apps/mobile/lib/state/sleep_recovery.dart`, end recovery at full Energy for active and standby kaijus. Keep the current room on wake. Check the notifier, sleep and decay calculations, saved games and the existing rise from bed.

The operator confirmed two details. Disable a full action from the start of its last animation and let that animation finish. Keep natural decay running at existing rates while the app is open. Share the calculation in `apps/mobile/lib/state/stat_decay_calculator.dart` across load, live updates and resume. Carry rounding remainders across saves, and count only awake time toward Energy loss.

Continue to [Step 18](#step-18).

## Step 18

Verify full, partial and empty meters, the final action, unlocking, standby, resume, offline time and travel. Check buttons and wake on Android. Sync the care, plugin, balance and state specifications, run `pnpm quality`, close the lab and release the emulator session.

### Full meter checks

- Before the change the 1,536-case boundary test accepted Play at 100 Joy, the final tick left a 99 Energy sleeper in bed and Android still exposed Eat and Play with all three meters full. See `artifacts/lab/full-meters-before.png`.
- In the isolated API 37 lab the last gain from 95 to 100 cleared the checkpoint, left the door closed and disabled all three actions. Taps had no effect. Simulated live time unlocked Play, Eat and Sleep at minutes 5, 6 and 8 respectively. See `artifacts/lab/full-meters-after.png`, `full-meters-unlocked.png`, `full-eat.png` and `full-play.png`. The temporary sleep comparison `artifacts/lab/visual/4e5e1c34-215d-4df4-bc15-b2118d0ff607.json` found zero changed pixels out of 2,592,000.
- Travel, sleep and tabs passed without lab errors. The updated [sleep flow](../../../tools/lab/flows.json) checks idle at 100 in the room, then 68 Energy after eight awake hours at four points per hour. See `artifacts/lab/playtest/ba0529e6-edf7-457f-9ef3-85eed2a79520.json`. Closed the lab and stopped the owned emulator.
- `pnpm quality` passed nine host tests and 123 Flutter tests in both orders. Rechecked live unlocking and simultaneous active and standby wake on resume. Reviewed the four existing complexity reports. One optional field in `copyWith` and one guard in `blockReason` each added a branch token. The snapshot functions were unchanged. No duplicate bodies, dependency changes, analyzer changes or usage exceptions.

End of chain.
