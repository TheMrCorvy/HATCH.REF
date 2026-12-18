# Architecture: 06 Offline-First State Management (Flutter Riverpod)

This document defines the client-side state management architecture for the **Unix Tamagotchi**, explaining how the application functions 100% offline for the Initial Proof of Concept (PoC) using **Flutter Riverpod** and **Hive**.

---

## 1. PoC State Architecture (Riverpod + Hive)

For the PoC, all application state resides on the user's device. We utilize **Flutter Riverpod** paired with **Hive** for instant, binary-level read/write persistence across app restarts.

```mermaid
flowchart LR
    UI["Flutter UI Components (Terminal)"]
    Viewport["Flame Viewport (Kaiju Scene)"]
    Actions["Action Plugins (Eat Ball of Humans, Sleep, Play)"]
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

[OfflineStorageService](../../apps/mobile/lib/state/offline_storage_service.dart) opens `tamagotchi_poc_box` as a Hive `Box<String>`. The `game_state_json` and `settings_state_json` keys hold separate JSON snapshots. The current box has no encryption cipher. Keep credentials and purchase data out of Hive.

- [KaijuInstance](../../apps/mobile/lib/models/kaiju_state.dart) starts in `solo_local` with Hunger, Energy and Happiness at 80, empty extended stats and flags, age 1, static Child, idle in `default_room`.
- [KaijuStateNotifier](../../apps/mobile/lib/state/kaiju_state_notifier.dart) starts a fresh save with 240 credits and an empty roster. It hydrates each specimen using the saved selection and [elapsed decay](../GameDesign/02-balance-curves-and-math.md). The PoC calculates elapsed decay on hydration. It does not continuously simulate foreground time.
- Adoption generates a name, deducts the price and selects the first companion. Later purchases preserve the active selection. Switching checks the local roster. Successful direct actions apply deltas immediately, clamp stats to 0–100 and use the configured animation duration.
- [SettingsNotifier](../../apps/mobile/lib/state/settings_notifier.dart) restores personal display and boot settings independently. The PoC uses immutable Dart models, manual JSON and Hive’s built-in string support.

[GameState](../../apps/mobile/lib/models/game_state.dart) owns the save shape.
Snapshot readers check JSON values before conversion. Restoration skips roster
entries without a string ID, type or nickname, ignores malformed log, stat and
flag entries, and uses defaults for invalid optional scalar fields. Restored
rosters, logs, extended stats and flags are read-only, including indexed writes.

OfflineStorageService reads and writes that model. [Game transitions](../../apps/mobile/lib/state/game_transitions.dart)
restore the roster and apply action results without Hive. A missing or stale
selection falls back to the first owned specimen for both display and active
decay. Negative purchase prices are rejected before changing credits or ownership.

Each specimen has its own action timer. A shared timer previously left standby
specimens stuck in their last animation after switching. A successful replacement
action cancels only that specimen's previous reset. Expiration returns the
original specimen to idle even in standby and preserves the current selection.

## 3. Authority by release

Milestone 1.2 remains local. Evaluate the persistent exhaustion flag after hydration and stat changes. See [GameDesign/02](../GameDesign/02-balance-curves-and-math.md).

From Phase 2, PostgreSQL owns the connected roster, per-group selection, timestamps, stat decay and balances. Retire authoritative local decay for connected saves. Settle elapsed time under the prior selection before switching. The UI can preview changes and must reconcile with server snapshots.

Phase 2 starts a separate cloud save with one SOLO group, an empty roster and 240 credits on account creation. Preserve the PoC Hive save separately. Never import, overwrite or merge it. Returning users resume the existing cloud save without a second grant.
