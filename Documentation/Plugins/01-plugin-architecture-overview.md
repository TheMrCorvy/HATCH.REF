# Plugins: 01 Plugin Architecture Overview

This document specifies the core architecture for the **100% Data-Driven Plugin System** in the **Unix Tamagotchi**, explaining how plugins (which bundle scenarios, user-triggered actions, autonomous actions, and customizations like furniture and clothing) are defined in the backend and interpreted generically by the Flutter frontend without requiring codebase modifications.

---

## 1. Architectural Philosophy: Data-Driven Plugin Bundles

In traditional mobile apps, adding a new event, seasonal action, room environment, furniture piece, or Kaiju clothing item requires writing new client classes, compiling a new binary, passing app store review, and forcing users to update.

The target architecture uses a shared interpreter for supported content types.

- A **Plugin** is a logical package/bundle (`plugins` table) managed by the product team that can contain any combination of:
    1. **Scenarios** (`scenario_plugins`): Visual room environments, background/foreground sprite layers, z-index priorities, and anchor points.
    2. **User-Triggered Actions** (`action_plugins` where `action_type = 'USER_TRIGGERED'`): Interactive terminal buttons, prerequisites (energy, age phase, required furniture), stat deltas, credit rewards, animation triggers, and target scenarios.
    3. **Autonomous Actions** (`action_plugins` where `action_type = 'AUTONOMOUS'`): Time- or condition-triggered routines (e.g., City Rampage work shifts, Demolition Academy study, Clinic recovery) with hourly stat/credit formulas, furniture prerequisites (e.g., desk & chair required to study), and priority rules.
    4. **Customizations** (`customization_plugins`): Habitat **Furniture**, Kaiju **Clothing/Accessories**, **Skins**, **Room Palette Themes**, and **Boot Messages**, including prices, required stats, passive stat modifiers, and sprite/shader rendering metadata.

The backend controls:

1. **Activation State**: Whether the plugin bundle or individual item is enabled (`is_enabled: true`).
2. **Availability Window**: Specific dates and times when the plugin is active (`valid_from`, `valid_until`).
3. **Execution & Rendering Parameters**: Dynamic JSON payloads (payout rates, stat deltas, required furniture, remote sprite sheet URLs, coordinates) interpreted directly by the frontend's generic executors.
4. **Target Scenario Binding**: Which environment scenario the Kaiju transitions to when an action is executed.

```mermaid
flowchart TD
    subgraph Backend["Backend Management (Supabase / Product Team)"]
        ParentPlugin["plugins Table\n(Event / Feature Bundles)"]
        ActionTable["action_plugins Table\n(User & Autonomous Actions)"]
        ScenarioTable["scenario_plugins Table\n(Dynamic Environments)"]
        CustomTable["customization_plugins Table\n(Furniture, Clothing, Palettes)"]
        Manager["Product Team / Game Ops\n(Creates events & tunes JSON data)"]
        Manager --> ParentPlugin
        ParentPlugin --> ActionTable
        ParentPlugin --> ScenarioTable
        ParentPlugin --> CustomTable
    end

    subgraph Codebase["Flutter Client (lib/plugins/ — 100% Generic Engine)"]
        Registry["PluginRegistry (Manifest Loader & Cache)"]
        ExecUser["GenericUserActionExecutor"]
        ExecAuto["GenericAutonomousEvaluator"]
        ExecScene["GenericScenarioBuilder"]
        ExecCustom["GenericCustomizationRenderer"]
        Registry --> ExecUser
        Registry --> ExecAuto
        Registry --> ExecScene
        Registry --> ExecCustom
    end

    Backend -->|Pushes JSON Capability Manifest + Asset URLs| Registry
    ExecUser & ExecAuto & ExecScene & ExecCustom --> ActiveEngine["Active Flame Viewport & Terminal UI"]
```

---

## 2. Codebase Directory Organization

Inside the Flutter application (`lib/plugins/`), no specific event or action is hardcoded as a standalone class (except parameterized interactive minigame templates in Phase 5+). Instead, the directory houses data models and generic interpreters:

```
lib/plugins/
├── plugin_registry.dart                        # Per-boot registry and snapshot provider
├── models/                                     # Decoders and typed projections
│   ├── plugin_bundle_config.dart               # Parent plugin package metadata & schedule
│   ├── action_plugin_config.dart               # User-triggered & autonomous action rules/deltas
│   ├── scenario_plugin_config.dart             # Layer definitions, sprite URLs & anchor points
│   └── customization_plugin_config.dart        # Furniture, clothing, skin & palette definitions
│
├── executors/                                  # Generic data-driven runtime interpreters
│   ├── generic_user_action_executor.dart       # Computes the requested CareEffect
│   ├── generic_autonomous_evaluator.dart       # Deferred autonomous previews
│   ├── generic_scenario_builder.dart           # Deferred generic scene assembly
│   └── generic_customization_renderer.dart     # Resolves active and fallback palettes
│
└── minigames/                                  # Parameterized Flame minigame engines (Phase 5+)
```

The offline loader reads the bundled manifest and two public records. The fake handler returns the public response for `ApiRoute.plugins`. The [snapshot](../../apps/mobile/lib/plugins/models/plugin_snapshot.dart) connects labels and restrictions to the manifest effects before the room opens. The numeric scenario ID stays at the public boundary. Hive stores the stable string scenario key.

### Offline public action contract

`PluginInterface` contains `plugin_key`, integer `plugin_id`, nullable `plugin_actions`, and integer `plugin_scenario`. Each `ActionInterface` contains `action_key`, integer `action_id`, `action_label`, `action_plugin`, integer owning `plugin_id`, and nullable `action_restrictions`. The restriction enum in `lib/const/api_routes.dart` currently defines `only_from_associated_scenario` and `plugins_should_know_public_action_info`.

- `only_from_associated_scenario`: the owning plugin's `plugin_scenario` is the execution destination. If the current scenario differs, `ScenarioEngine` completes the configured scene exit and destination transition before the effect executes.
- `plugins_should_know_public_action_info`: other available plugins expose the action in their action toolbar. The action key and label are public; its execution details remain in the owning action configuration.

The PoC uses `main_room` / plugin 1 / scenario 1 for Sleep, and `city` / plugin 2 / scenario 2 for Eat and Play. Both action restrictions are present on all three core actions, so all buttons render in both scenarios.

---

## 3. Core Dart data contracts

The [mobile contracts](../Architecture/08-mobile-type-contracts.md) specify the functions and outcomes. The production types are the executable examples.

- [ActionPluginConfig](../../apps/mobile/lib/plugins/models/action_plugin_config.dart) parses the wire shape. Only supported direct actions can project to [UserAction](../../apps/mobile/lib/plugins/models/user_action.dart). This binds the target scene, age bounds, blockers, furniture requirements, signed changes, recovery role, thresholds, presentation and messages.
- [resolveCare](../../apps/mobile/lib/engines/action_engine.dart) returns a decision to act here, travel or reject. The [executor](../../apps/mobile/lib/plugins/executors/generic_user_action_executor.dart) computes the requested effect from an accepted action and its target. The [state transition](../../apps/mobile/lib/state/game_transitions.dart) clamps the result and uses the actual changes in both the outcome and log.
- [ScenarioPluginConfig](../../apps/mobile/lib/plugins/models/scenario_plugin_config.dart) exposes lighting and immutable coordinate pairs. Rendering obtains fresh vectors. [CustomizationPluginConfig](../../apps/mobile/lib/plugins/models/customization_plugin_config.dart) projects supported categories to palette and greeting presets.

## 4. Plugin registry

[PluginEngine](../../apps/mobile/lib/engines/plugin_engine.dart) reads `assets/manifests/poc_default_manifest.json` and the public records in `assets/plugin_data/main_room.json` and `city.json`. [PluginRegistry](../../apps/mobile/lib/plugins/plugin_registry.dart) uses the same replacement operation for startup and candidate tests. Each instance owns its last valid snapshot. A first-load error stops startup. Riverpod exposes the validated snapshot through `pluginRegistryProvider`.

The [remote contract](05-backend-control-and-schemas.md) adds server-side schedule, bundle and dependency filtering in Phase 2. Define the public metadata feed before connecting it. Backend configuration never delivers executable code.

### Offline manifest decoding

Require all four manifest arrays (`plugins`, `scenarios`, `actions` and `customizations`) and the public `plugins` array. Individual records retain documented missing and null defaults. An omitted action type or customization category defaults to user-triggered or palette. An explicit unknown value fails. Validate field types, dates, age bounds, string furniture IDs, enabled flags and finite numbers. Integer fields reject fractions. Preserve decimal coordinates, palette color fallback, invalid lighting pair defaults and positive sleep timing defaults.

Check unique keys before indexing. Resolve manifest bundle references separately from numeric public owners. Match each public action key to an effect, both owner fields to its plugin and restricted destinations to the owning scenario. A parameter cannot override the route. Reject unknown restrictions, missing destinations, ambiguous sleeping sequences and offline credit rewards. Unpublished effects, disabled content and unsupported action kinds stay out of executable choices. Nullable public lists remain valid.

A malformed candidate raises `FormatException` and leaves the previous snapshot intact. Field errors identify paths such as `actions[2].parameters.min_energy`. Collections and nested JSON containers are read-only. Validate before publishing so malformed known parameters cannot first fail during gameplay.
