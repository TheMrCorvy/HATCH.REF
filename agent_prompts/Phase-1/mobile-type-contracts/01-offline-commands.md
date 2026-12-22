# Offline commands

## Step 1. Capture the baseline

Read the [contract specification](../../../Documentation/Architecture/08-mobile-type-contracts.md)
and the linked feature rules. Run `flutter --version`, `flutter analyze --no-pub`
and `flutter test --no-pub` with dependencies resolved from the lockfile.
At `3a0ef16` the 67 tests passed with the default order and seed 17.
Record the current baseline, including pre-existing formatting differences.

In `analysis_options.yaml` merge these settings under the existing `analyzer`
key. Keep its exclusions and the existing lint include.

```yaml
analyzer:
    language:
        strict-casts: true
        strict-inference: true
        strict-raw-types: true
```

Run `dart analyze --fatal-infos lib test`. These three options passed on an
isolated copy of the baseline. Test every new rule against real callers.

> **NEXT STEP** — [Step 2](#step-2-pin-care-to-one-companion).

## Step 2. Pin care to one companion

First write `test/integration/room_action_switch_test.dart` using the real
`roomActionsProvider`. Override storage and time, load both bundled inputs,
and override `pluginRegistryProvider` with the validated snapshot. Start with A selected and B in
standby, both idle in `main_room` at (80, 80, 80). Use the bundled timings.

| Elapsed from tap | Operation or expected state                                                                        |
| ---------------- | -------------------------------------------------------------------------------------------------- |
| 0 ms             | Tap Eat. A starts walking.                                                                         |
| 400 ms           | Deploy B. B stays idle in the room.                                                                |
| 2200 ms          | A fades out. B stays selected.                                                                     |
| 3000 ms          | A enters the city and fades in.                                                                    |
| 3800 ms          | A eats at (100, 75, 85). Exactly one meal log belongs to A. B remains at (80, 80, 80).             |
| 7300 ms          | A is idle in the city. B is still selected in the room. Verify the saved roster and selection too. |

Advance the fake clock and pump each interval separately. The current PoC
feeds B and leaves A walking. Reproduce the failure before changing code.

- Introduce `KaijuId` in `lib/models/identifiers.dart` and use it across
  `kaiju_state.dart`, `game_state.dart`, the notifier, selection, and
  `lib/state/action_timers.dart`. Unwrap only at serialization boundaries.
- Move travel orchestration out of `lib/features/room/logic/room_actions.dart`
  into `lib/state/kaiju_state_notifier.dart` or a small helper it owns.
  Capture the selected ID before the first await. Keep one pending operation
  per traveling ID. A closure can capture the operation and check its
  identity against the pending entry. No global lock.
- Change `lib/engines/scenario_engine.dart` to present a typed `TravelPose`
  to the bound callback and expose `travelFor(KaijuId)` with duration and elapsed time. In `lib/features/room/logic/room_scene.dart`
  read the selected companion's timing. Replace the single shared
  `presentationDurationMs`. Preserve existing wake, fade, exit and door timing.
- In `lib/state/game_transitions.dart` resolve the **current** entry by the
  captured ID for each update. Commit its effect synchronously once. Preserve
  B's changes and all unrelated timers. Release pending work on completion
  and guard late callbacks after notifier disposal.

Repeat with Room disposed during travel and with B starting a separate action.
Also switch back before completion. Check independent timers, duration and
one effect per accepted tap. Run the new test plus `test/integration/poc_flow_test.dart`.

> **NEXT STEP** — [Step 3](#step-3-type-the-command-results).

## Step 3. Type the command results

Use the [function contracts](../../../Documentation/Architecture/08-mobile-type-contracts.md#function-contracts).
Keep the notifier as the only writer. No additional command framework.

1. Add `ActionKey`, `ScenarioKey` and `CatalogItemId` alongside `KaijuId`.
   Declare sealed results and their variants together in small domain files.
   Replace `ActionResult?` and `success` with `Future<CareOutcome>`. Bound the
   tap to an available key from the supplied registry and public metadata.
   A caller cannot submit invented deltas. Move the internal effect out of
   `lib/plugins/models/action_plugin_config.dart`. No effect fields on failures.
2. Replace `bool buyKaiju({kaijuType, price, groupId})` with
   `PurchaseOutcome buyKaiju(CatalogItemId item)`. Project offers from
   `lib/core/sprite_engine/kaiju_definition.dart` via a Riverpod provider.
   Keep the PoC group local. Inject name and ID creation so tests control
   both. Call them only after ownership cost checks. Use the same catalog
   for display and purchase. Test a missing item and invalid catalog price.
3. Return `SwitchResult` from `switchActiveKaiju`. Update
   `lib/features/switch/view/swap_screen.dart` and
   `lib/features/store/view/kaiju_store_screen.dart` to navigate only on
   the corresponding success. Keep the room callback awaitable through
   `RoomAction`. Handle its result and any async failure at the UI boundary.
4. Update `test/unit/kaiju_state_notifier_test.dart` and
   `test/unit/game_transitions_test.dart`. Assert the specific result variant
   and resulting state. Await commands in tests, advancing simulated travel
   before awaiting completion. Test pure effects directly for tests that
   previously bypassed travel with a fabricated config.

> **NEXT STEP** — [02-data-boundaries.md, Step 1](02-data-boundaries.md#step-1-decode-supported-fields).
