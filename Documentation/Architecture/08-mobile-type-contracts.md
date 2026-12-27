# Mobile type contracts and deterministic validation

**Implemented for the offline app before Milestone 1.2.** The Android PoC still
runs 1.1. The [execution plan](../../agent_prompts/Phase-1/mobile-type-contracts/README.md)
keeps Flutter, Riverpod, Flame, manual JSON and Hive. The
[roadmap](../Features/04-poc-scope-and-future-roadmap.md) determines when
new mechanics and server authority begin.

## Regression coverage

**Bind a care action to one companion for its entire lifetime.** A correct
`KaijuId` type alone cannot distinguish two valid companions. Capture the ID
once and test the full sequence through the provider, state and storage.

At revision `3a0ef16`, the existing analyzer and 67 tests passed. Isolated
checks with Flutter 3.47.9 and Dart 3.13.7 reproduced these gaps.

| Boundary                                                                                                                                                        | Observed behavior                                                                                          | Regression check                                                                                                  |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| [Room actions](../../apps/mobile/lib/features/room/logic/room_actions.dart) → [notifier](../../apps/mobile/lib/state/kaiju_state_notifier.dart)                 | Eat on A, switch after 400 ms. B eats in the city and A remains in `walking_out` even after the reset.     | Pin every callback to A. Assert both companions and the selection after each step.                                |
| [Manifest fields](../../apps/mobile/lib/plugins/models/manifest_fields.dart) → [requirements](../../apps/mobile/lib/plugins/executors/action_requirements.dart) | `min_energy: 14.9` became 14. A string `"15"` loaded, then failed on first read.                           | Validate supported parameters before publishing the catalog. Reject fractional thresholds and report their paths. |
| [Shop](../../apps/mobile/lib/features/store/view/kaiju_store_screen.dart) → notifier                                                                            | The UI passes the catalog price. A direct call with price 0 acquired a companion and kept all 240 credits. | Accept a catalog item ID and resolve its type and price together.                                                 |
| [Switch](../Features/03-kaiju-inventory-and-switching.md#4-offline-switching-contract)                                                                          | An unknown ID returned silently. The caller could still navigate.                                          | Return `SwitchResult.notOwned` and preserve state.                                                                |

The PoC already separates [pure transitions](../../apps/mobile/lib/state/game_transitions.dart)
from storage, injects a wall clock and shares care checks. Dart checks argument and result shapes. Decoders check data from
outside Dart. Independent examples check values, ordering and side effects.

The [boundary test](../../apps/mobile/test/unit/care_actions_test.dart) covers
1,536 combinations of awake meters and direct actions against the bundled
rules. The [Room regression](../../apps/mobile/test/integration/room_action_switch_test.dart)
checks the original target across selection and screen changes. A separate
[replay](../../apps/mobile/test/unit/scenario_engine_test.dart) compares two
fresh runs of concurrent trips, checks independent timers and exercises
disposal.

## Types and ownership

Use small Dart extension types for distinct IDs that share a representation.
A `typedef` remains interchangeable with its underlying type. Extension types
provide static separation only. Validate raw values before wrapping them.
Use immutable classes with checked construction for ranges and relationships,
including release builds. Use enums for closed capabilities and keep catalog
content open to new keys.

| Owner                  | Types                                                           | Contract                                                                                                                                                                                                              |
| ---------------------- | --------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| State and store        | `KaijuId`, `GroupId`, `CatalogItemId`, `KaijuTypeKey`           | Distinct strings. An owned instance, its type and the store item are different identities. Membership requires a roster lookup.                                                                                       |
| Manifest               | `BundleId`, `ActionKey`, `ScenarioKey`, `PaletteId`             | String keys. Keep `eat` and `city` as data. Only the legacy save reader maps `default_room` to `main_room`.                                                                                                           |
| Public plugin metadata | `PublicPluginId`, `PublicActionId`, `ScenarioId`, `PluginKey`   | The first three are distinct integers. Resolve the string plugin key through the owning metadata record. No arithmetic or equality assumption between IDs.                                                            |
| Stats                  | `CoreStat`, `CoreStats`, `StatDelta`                            | The enum identifies one recovery meter. The two value objects have named Hunger, Energy and Happiness integers. Stored values stay in 0–100. Deltas are signed.                                                       |
| Economy                | `CreditPrice`, `PurchaseOffer`                                  | Validate a nonnegative integer price. Project item ID, type and price from the existing catalog without importing Flame into transaction logic. Debit only after checking funds.                                      |
| Care and travel        | `UserAction`, `SleepConfig`, `TravelTiming`, `TravelPose`       | Only validated direct actions enter care. Convert milliseconds to `Duration` once. Keep timed sleep distinct from transient animation resets. Enumerate the five travel poses.                                        |
| Rendering and settings | `RoomLightingConfig`, `PaletteData`, `BootPreset`, `RoomOffset` | Typed values replace repeated map reads. Keep [palette and preference fallbacks](../Customization/01-customization-overview.md#offline-preferences). Optional offsets of 0 through 86,399,999 ms affect display only. |

Keep existing `AgePhase`, `ActionType`, `ActionRestriction` and
`CustomizationCategory`. Preserve `GameState` and `KaijuInstance` as
immutable snapshots. Defensive copies prevent changes through an original
list or map. Convert coordinates into fresh Flame vectors at the render edge.
Expose primitive values to JSON and screen text only where needed.

## One validated snapshot

[PluginEngine](../../apps/mobile/lib/engines/plugin_engine.dart) loads both
the bundled manifest and the public response. [PluginRegistry](../../apps/mobile/lib/plugins/plugin_registry.dart)
validates them together. The application injects the resulting snapshot
into the provider scope before rendering the first screen.

1. Decode `Object?` at each boundary. Keep the [offline defaults](../Plugins/01-plugin-architecture-overview.md#offline-manifest-decoding)
   for missing and null optional fields. Validate present values, supported
   recovery roles, phase bounds, flags, integer deltas, timing and templates.
   Keep decimal fields where the schema permits them. Preserve documented
   fallbacks for invalid lighting, palette tokens and nonpositive sleep timings.
2. Check unique keys per collection before indexing. Resolve `action_key` to
   manifest `actions[].id`. The manifest `plugin_id` names a bundle such as
   `core_base`. Public `plugin_id` identifies an owner such as 2. Match
   `action_plugin` and the owner's numeric ID, then resolve `plugin_scenario`
   to a scenario key. Validate the [routing restrictions](../Plugins/01-plugin-architecture-overview.md#offline-public-action-contract).
   Reject ambiguous references and conflicting destinations. Never let a
   parameter override the resolved route.
3. Publish an immutable `PluginSnapshot` through Riverpod only after the
   complete candidate passes. A malformed candidate reports a `FormatException`
   with source and field path and leaves the previous snapshot intact. Surface
   first-load failure explicitly. Exclude disabled and unsupported content
   from executable choices. Keep parsing a single record independently testable.
4. Expose typed lookups to the room and executor. Resolve eligible actions
   from the supplied snapshot each time. Remove the executor's implicit
   singleton fallback. Keep unknown metadata inert and preserve operator
   control over costs, thresholds, destinations, timings and messages.

## Function contracts

The following signatures describe the public operations on [KaijuStateNotifier](../../apps/mobile/lib/state/kaiju_state_notifier.dart). Require named parameters for multiple
inputs. Reserve nullable returns for real absence, such as an empty roster.

```dart
extension type const KaijuId(String value) {}
extension type const ActionKey(String value) {}
extension type const ScenarioKey(String value) {}
extension type const CatalogItemId(String value) {}
enum SwitchResult { selected, notOwned }

abstract interface class GameCommands {
  Future<CareOutcome> executePluginAction(ActionKey key);
  PurchaseOutcome buyKaiju(CatalogItemId item);
  SwitchResult switchActiveKaiju(KaijuId target);
}
```

This interface illustrates the notifier's surface. Use the signatures directly
on the notifier unless a second implementation needs the interface.

| Operation                           | Required inputs                                                                 | Return and guarantees                                                                                                                                                                                                                                    |
| ----------------------------------- | ------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `decodeSnapshot`                    | `Object? manifest`, `Object? publicResponse`                                    | `PluginSnapshot` or a path-specific format error. No publication during decoding.                                                                                                                                                                        |
| `resolveCare`                       | `KaijuInstance target`, `ActionKey key`, `PluginSnapshot snapshot`              | Sealed `CareDecision` with `ReadyHere(UserAction)`, `TravelTo(UserAction, ScenarioKey)` or `Blocked(CareBlock, String)`. The action carries `TravelTiming`. The room and command use the same decision.                                                  |
| `GenericUserActionExecutor.execute` | `KaijuInstance target`, `UserAction action`                                     | Pure `CareEffect` with `StatDelta requested`, `String messageTemplate` and either a transient animation with reset duration or a persistent `SleepConfig`. Routing belongs to the accepted decision.                                                     |
| `GameState.applyAction`             | `KaijuId target`, `CareEffect effect`, `DateTime now`                           | Return `({GameState next, Applied outcome})` for the verified owned target. Clamp once, derive actual changes and format the log from the same values.                                                                                                   |
| `executePluginAction`               | `ActionKey` from the button                                                     | Complete once with `Applied(KaijuId target, StatDelta actual, ScenarioKey destination, String message)`, `Rejected(CareBlock cause, String message)` or `NoCompanion`. Only success carries effects.                                                     |
| `buyKaiju`                          | `CatalogItemId`                                                                 | Sealed `PurchaseOutcome` with `Purchased(KaijuId id, CreditPrice paid)`, `InsufficientFunds(CreditPrice requiredPrice, int availableCredits)` or `UnknownItem`. Only success changes ownership or balance. Preserve the existing insufficient-funds log. |
| `switchActiveKaiju`                 | `KaijuId`                                                                       | Follow the [switching contract](../Features/03-kaiju-inventory-and-switching.md#4-offline-switching-contract). No navigation on failure.                                                                                                                 |
| `restoreGame`                       | `GameState? loaded`, `String? bootMessage`, `DateTime now`, `SleepConfig sleep` | Return a normalized `GameState`. A missing save starts with 240 credits and an empty roster.                                                                                                                                                             |
| `KaijuInstance.recoverSleep`        | `DateTime now`, `SleepConfig config`                                            | Return a `KaijuInstance`. Replaying recovery at the same instant earns no extra interval.                                                                                                                                                                |

Use sealed classes and exhaustive switches without catch-all cases for
outcomes. Encode causes such as unavailable action, active blocker, already
asleep, insufficient energy, empty or full meter and travel in progress in `CareBlock`.
Keep message text separate from control flow. Rejections may log the existing
warning but cannot apply care, start travel or reset an animation. Wall time
settles independently before eligibility is checked. Success
describes the in-memory transition. A storage write has its own `Future<void>`
and error handling.

### Finishing care on the correct companion

At tap time the notifier reads the selected ID and confirms eligibility.
Keep an in-memory pending action per traveling ID with its resolved route,
current pose and timing. The notifier owns this work across screen disposal.
A callback must still belong to that pending operation. Use the latest
roster entry for its ID, never a stale copy of the entire game. The active
selection is only a display choice after acceptance.

Reconcile sleep at the real instant before wake. Complete travel, apply the
effect once to the original ID, append its log and schedule that ID's reset
or recovery. Preserve concurrent changes to every other entry. A repeated
transient action still replaces its own reset. Drop obsolete callbacks after
completion or disposal. Keep this bookkeeping out of Hive.

## Release boundaries

- **1.1 preparation** preserves the [zero-meter rules](../Features/01-core-kaiju-actions.md)
  and [Hive read policies](06-offline-first-and-state.md). Pass the injected
  instant into timestamp repair. Keep tolerant save decoding separate from
  strict catalog validation. Preserve the two JSON keys and all legacy shapes.
- **1.2 only** adds a pure `nextExhaustion(previous, CoreStats)` returning
  `ExhaustionState`. Map it to the existing `is_exhausted` flag. Set on zero
  Hunger or Energy, retain until both reach 20, then clear. Apply after
  hydration and every stat change, including standby sleep. Preserve Eat and
  Sleep recovery. Cosmetic `MoodState.exhausted` is independent.
- **Phase 2 only** introduces separate cloud request and response models. The
  [OpenAPI contract](../Contracts/01-openapi-spec.yaml) uses a string `actionId`
  and returns `Kaiju`. Purchase sends `kaijuType` and `groupId` and returns
  `Kaiju`. Refresh the authoritative profile for credits. Keep cloud UUIDs
  distinct from local IDs. [Server authority](04-backend-and-realtime.md)
  replaces local mutations for connected saves. Leave the PoC save separate.
- Before implementing the remote adapter, specify how public labels, numeric
  IDs and restrictions arrive. The current manifest omits this second feed.
  Also define required `Kaiju` and `Profile` response fields, parameter schemas,
  selection updates and mutation errors in OpenAPI. Confirm when the server
  accepts the active target relative to travel. Keep future furniture, rename
  and event contracts with their Phase 2 features. Defer later capabilities.
