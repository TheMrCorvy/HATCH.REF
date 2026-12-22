# Data boundaries

## Step 1. Decode supported fields

In `lib/plugins/models/manifest_fields.dart` add a path-aware reader for
whole numbers. Require finite values with no fractional part. Keep the
decimal reader for coordinates and rates. Include the collection index and
field in errors, for example `actions[2].parameters.min_energy`.

Project validated, immutable types in `lib/plugins/models/`. Keep raw
`Map<String, Object?>` values at the decoding boundary.

| Input                              | Dart projection                                                                                                                                                                 | Acceptance checks                                                                                                                                               |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `action_plugin_config.dart`        | `UserAction` carries `ActionKey`, eligibility, `CoreStat? recoveryStat`, `int minimumEnergy`, `StatDelta`, template strings, icon and animation keys, timing and `ScenarioKey`. | Only user-triggered records can produce this type. Validate known fields even before the first tap. An explicit unknown age cannot silently drop a restriction. |
| `sleep_config.dart`                | Use the existing `SleepConfig` for persistent sleep. Other sequences use a transient duration. `TravelTiming` holds exit, fade and door durations.                              | Preserve positive defaults, the existing exit and fade minima, and the single enabled sleeping sequence in the PoC. Avoid a lookup by the literal ID `sleep`.   |
| `scenario_plugin_config.dart`      | `RoomLightingConfig`, typed layer fields and immutable coordinate pairs.                                                                                                        | Preserve the invalid-pair fallback and procedural rendering. A missing destination cannot be resolved by the generic room fallback.                             |
| `customization_plugin_config.dart` | `PaletteData` or `BootPreset` for the supported categories.                                                                                                                     | Preserve `AppPalette.parseHex` fallbacks and greeting normalization. Other categories cannot enter these renderers.                                             |

In `lib/models/core_stats.dart` use separate types for bounded values and
signed changes. Keep the public stat names and the persisted integer fields.
A pure calculation can expose both the next values and the actual deltas.

```dart
typedef StatChange = ({CoreStats after, StatDelta actual});
```

Use this calculation in `lib/state/game_transitions.dart` and pass actual
deltas to `lib/plugins/executors/action_message.dart`. Preserve the configured
nonzero fields for deciding which changes to display, including a capped
change of zero. Test with `test/unit/care_actions_test.dart`,
`test/unit/plugin_optional_fields_test.dart` and `test/unit/app_palette_test.dart`.

> **NEXT STEP** — [Step 2](#step-2-validate-the-join).

## Step 2. Validate the join

1. In `lib/plugins/interfaces/plugin_interface.dart` wrap all numeric public
   identifiers separately. Distinguish `PluginKey` from `BundleId`. Keep the
   nullable action and restriction lists from the existing wire contract.
2. In `lib/plugins/models/plugin_snapshot.dart` implement
   `PluginSnapshot decodeSnapshot({required Object? manifest, required Object? publicResponse})`
   with the [join rules](../../../Documentation/Architecture/08-mobile-type-contracts.md#one-validated-snapshot).
   Check duplicates before inserting into maps. Match both owner fields
   and the destination. Preserve visibility restrictions and declaration
   order. Keep the extra legacy scenario available for compatibility.
3. Update `lib/main.dart`, `lib/engines/plugin_engine.dart`,
   `lib/plugins/plugin_registry.dart` and their providers to publish one
   complete snapshot. Use fresh instances per test. Keep the fake handler
   responsible only for reading the public response.
4. In `lib/engines/action_engine.dart` return the sealed decisions from
   `resolveCare`. Remove the ambiguous combination of `isAllowedHere` and
   nullable destination. Use `lib/plugins/executors/action_requirements.dart`
   for both button state and command validation. Check current ownership,
   visibility, enabled type, prerequisites, flags, empty meters and energy
   at acceptance. Bind the resolved target through completion.
5. Make `lib/plugins/executors/generic_user_action_executor.dart` consume
   a validated `UserAction` and the explicit target snapshot. Eliminate
   parameter map lookups from the room and direct executor, the implicit
   global registry read and unused `triggeredAt` argument. Supply real time
   to state transitions that actually use it. Retain existing autonomous
   evaluator tests without enabling autonomous gameplay.

Extend `test/unit/plugin_manifest_validation_test.dart` and add
`test/unit/plugin_snapshot_test.dart`. Use the shipped manifest plus both
`assets/plugin_data/` records. Mutate one field per case. Cover duplicate
keys, mismatched owner, dangling scenario, unsupported restriction,
fractional minimum, wrong door duration type and conflicting target.
Require the same previous snapshot after failure. Verify a new action key
with a supported recovery role works without changing Dart.

> **NEXT STEP** — [Step 3](#step-3-keep-saves-compatible).

## Step 3. Keep saves compatible

In `lib/state/offline_storage_service.dart` expose typed game and settings
reads and writes. Keep the Hive `Box<String>` and existing two keys. Pass
the same injected instant through `GameState.fromJson`,
`KaijuInstance.fromJson` and `restoreGame` for missing timestamps. Keep
the existing skip, repair and clamp rules. Preserve missing selection
fallback, sleep checkpoints, old scenario keys and independent settings.
Keep wall time separate from `RoomOffset`.

Make write completion observable in tests. If UI changes remain immediate,
handle write errors explicitly and await outstanding writes before asserting
a reload. Use `test/unit/restored_game_test.dart`,
`test/unit/settings_preferences_test.dart` and `test/integration/room_resume_test.dart`.
Verify read → write → read with fixed time and mutate original input
collections after construction to detect retained mutable references.

> **NEXT STEP** — [03-verification.md, Step 1](03-verification.md#step-1-check-real-signatures).
