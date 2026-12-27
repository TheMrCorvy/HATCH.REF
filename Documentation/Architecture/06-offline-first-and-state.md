# Architecture: 06 Offline-First State Management (Flutter Riverpod)

This document defines the client-side state management architecture for the **Unix Tamagotchi**, explaining how the application functions 100% offline for the Initial Proof of Concept (PoC) using **Flutter Riverpod** and **Hive**.

---

## 1. PoC State Architecture (Riverpod + Hive)

For the PoC, all application state resides on the user's device. We utilize **Flutter Riverpod** paired with **Hive** for instant, binary-level read/write persistence across app restarts.

```mermaid
flowchart LR
    UI["Flutter UI Components (Terminal)"]
    Viewport["Flame Viewport (Kaiju Scene)"]
    Actions["Action Plugins (Eat Nuclear Core, Sleep, Play)"]
    Store["Riverpod StateNotifiers (In-Memory)"]
    Storage["Hive Box of JSON strings"]

    UI -->|Dispatches Action| Actions
    Actions -->|Mutates State| Store
    Store -->|Auto-persists| Storage
    Storage -->|Hydrates on Boot| Store
    Store -->|Reactivity Subscriptions| UI
    Store -->|State Updates| Viewport
```

---

## 2. PoC state and persistence

[OfflineStorageService](../../apps/mobile/lib/state/offline_storage_service.dart) opens `tamagotchi_offline_box` as a Hive `Box<String>`. The `game_state_json` and `settings_state_json` keys hold separate JSON snapshots. The current box has no encryption cipher. Keep credentials and purchase data out of Hive.

- [KaijuInstance](../../apps/mobile/lib/models/kaiju_state.dart) starts in `solo_local` with Hunger, Energy and Happiness at 80, empty extended stats and flags, age 1, static Child, idle in `main_room`.
- [KaijuStateNotifier](../../apps/mobile/lib/state/kaiju_state_notifier.dart) starts a fresh save with 240 credits and an empty roster. It hydrates each specimen using the saved selection and [elapsed decay](../GameDesign/02-balance-curves-and-math.md). Apply the same elapsed-time calculation on load, once per minute while the app is open, on resume and before evaluating care or switching companions.
- Adoption generates a name, deducts the price and selects the first companion. Later purchases preserve the active selection. Switching checks the local roster. Direct actions apply the [care rules](../Features/01-core-kaiju-actions.md), clamp changes to 0–100 and use configured timing.
- [SettingsNotifier](../../apps/mobile/lib/state/settings_notifier.dart) restores personal display and boot settings independently. The [room clock](../../apps/mobile/lib/features/room/logic/room_clock.dart) converts the optional [time offset](../Customization/01-customization-overview.md#offline-preferences) to a minute of day for both CONF and Room. Its provider schedules the next minute boundary while observed and rereads wall time each tick. A navigation change or a restart needs no tick replay. The PoC uses immutable Dart models, manual JSON and Hive’s built-in string support.

[GameState](../../apps/mobile/lib/models/game_state.dart) owns the save shape.
Snapshot readers check JSON values before conversion. Restoration skips roster
entries without a string ID, type or nickname, ignores malformed log, stat and
flag entries, and uses defaults for invalid optional scalar fields. Restored
rosters, logs, extended stats and flags are read-only, including indexed writes. The same injected instant repairs missing or invalid
timestamps and drives hydration. Typed game and settings writes each return
a future. The UI updates immediately. The service tracks pending writes,
reports failures through FlutterError and exposes `flush()` for reload tests.

Plugin metadata exposes numeric `plugin_scenario` IDs through the backend-facing contract. The current offline save continues to store the active scenario as its stable string key (`main_room` or `city`); the [plugin snapshot](08-mobile-type-contracts.md#one-validated-snapshot) resolves these forms at startup. Older `default_room` values restore as `main_room`. Scenario transitions update the same persisted `KaijuInstance` state as action results, while temporary `waking`, `walking_out`, `fade_to_black`, `fade_from_black` and `closing_door` poses use the existing action-state and revision fields. On entering a transition, cancel that specimen’s previous reset or recovery timer. A late timer could otherwise switch the traveling kaiju to idle in the doorway. The configured presentation duration is held per specimen by `ScenarioEngine` only while the transition is active. Leaving Room stops an active meal or beam and cancels its reset. It does not cancel travel or sleep. City damage and construction exist only in the current visual session.

OfflineStorageService reads and writes that model. [Game transitions](../../apps/mobile/lib/state/game_transitions.dart)
restore the roster and apply action results without Hive. A missing or stale
selection falls back to the first owned specimen for both display and active
decay. Negative purchase prices are rejected before changing credits or ownership.

The [action timer module](../../apps/mobile/lib/state/action_timers.dart) owns one pending timer per specimen for a transient action or the next sleep gain. A successful Sleep cancels the previous timer and saves `currentActionState: sleeping`. Hydration keeps only this persistent pose and clears other animations. Save the optional UTC `sleepCheckpoint` on each sleeper. It initially marks the end of entry. Advance it by whole [recovery intervals](../../apps/mobile/lib/state/sleep_recovery.dart), preserving partial intervals independently of the decay clock. A legacy sleeper without this field uses its interaction time plus entry duration. The gain that fills Energy returns the kaiju to idle in place, cancels recovery and clears the checkpoint. Normalize older full sleepers on load. For a long absence, calculate the first full tick from the saved checkpoint and remaining gains, then apply Energy decay only to subsequent awake minutes. Room resumes an unfinished entry or shows a settled sleeper. Reconcile elapsed time on hydration, timer delivery and before wake, independently of the adjustable room clock. Schedule only the next gain per sleeper below 100%, including standby companions. A shared timer previously left standby
specimens stuck in their last animation after switching. A successful replacement
action cancels only that specimen's previous reset. Expiration returns the
original specimen to idle even in standby and preserves the current selection.

Android can suspend the app during the walk to sleep and resume it before
the next timer callback. The [room lifecycle module](../../apps/mobile/lib/features/room/logic/room_lifecycle.dart)
refreshes the room clock and settles elapsed decay and sleep for the entire roster
on resume. Reschedule each remaining partial interval once. Log a live automatic wake once. Keep the active
selection and any unrelated animation timers intact. The [wall clock](../../apps/mobile/lib/state/wall_clock.dart)
supplies real time to the room, recovery and decay calculations. Only the room display
applies the player's time offset.

One timer checks all meters once per minute across all tabs. Whole minutes since
`lastInteractionTimestamp` feed the [decay calculation](../../apps/mobile/lib/state/stat_decay_calculator.dart).
Preserve sub-minute elapsed time between ticks. Care sets a new time origin.
The optional `decayProgress` map on each companion stores signed rounding
remainders for `hunger`, `energy` and `happiness` in units of 1/600 of a
point, from −300 through 299. Missing or out-of-range values default to zero.
Omit the map when all three are zero. This keeps the existing Hive keys and
allows older saves to unlock buttons at the same rates. Previously Joy could
remain full for the entire session because no PoC action reduces it.

The game rebuilds its startup log from the saved greeting and current mood.
The [terminal log](../../apps/mobile/lib/state/terminal_log.dart) keeps up to 25 chronological events during play. Each append produces a new read-only list, even when the last two messages match. Timer resets preserve that list so scrolling back through history survives unrelated state changes. Log entries can come from the client or
from action plugins. The [log panel](../Design/02-terminal-component-library.md#3-shared-screen-elements)
owns the prompt prefix. Restoring settings recognizes the three former built-in
greetings as described in [Customization/01](../Customization/01-customization-overview.md#offline-preferences).
The PID shown in the prototype is a display placeholder with no new save field.

### Pending actions during a switch

The [room callback](../../apps/mobile/lib/features/room/logic/room_actions.dart)
submits an action key. The [notifier](../../apps/mobile/lib/state/kaiju_state_notifier.dart)
captures the companion ID before awaiting travel. Rereading the active ID
after an await previously sent the meal to the new selection and left the
traveler walking. Each pose and the final effect now use the current roster
entry for the captured ID. Each trip has its own timer, phase start instant and duration. The room reads
`travelFor(KaijuId)` to resume walks and fades for the selected traveler.

[Switching](../Features/03-kaiju-inventory-and-switching.md#4-offline-switching-contract)
and leaving Room preserve a trip. Reject a second action on that traveler.
Disposing the game cancels pending trips and resolves their commands as
unavailable. Pending work stays in memory. Hydration clears transient poses
and never replays unfinished effects.

## 3. Authority by release

Milestone 1.2 remains local. Evaluate the persistent exhaustion flag after hydration and stat changes. See [GameDesign/02](../GameDesign/02-balance-curves-and-math.md).

From Phase 2, PostgreSQL owns the connected roster, per-group selection, timestamps, stat decay and balances. Retire authoritative local decay for connected saves. Settle elapsed time under the prior selection before switching. The UI can preview changes and must reconcile with server snapshots.

Phase 2 starts a separate cloud save with one SOLO group, an empty roster and 240 credits on account creation. Preserve the PoC Hive save separately. Never import, overwrite or merge it. Returning users resume the existing cloud save without a second grant.

## Local catalog migration

Decode previous offline type keys and exact generated nicknames using the [stable name mapping](../NameGeneration/02-per-type-name-pools.md#save-compatibility). Keep the original companion IDs and other values. The ordinary save cycle persists the conversion.
