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
├── plugin_registry.dart                        # Centralized manifest loader, cache & query API
├── models/                                     # Immutable JSON-serializable data configs
│   ├── plugin_bundle_config.dart               # Parent plugin package metadata & schedule
│   ├── action_plugin_config.dart               # User-triggered & autonomous action rules/deltas
│   ├── scenario_plugin_config.dart             # Layer definitions, sprite URLs & anchor points
│   └── customization_plugin_config.dart        # Furniture, clothing, skin & palette definitions
│
├── executors/                                  # Generic data-driven runtime interpreters
│   ├── generic_user_action_executor.dart       # Evaluates prerequisites & computes ActionResult
│   ├── generic_autonomous_evaluator.dart       # Evaluates time-elapsed work, study & recovery
│   ├── generic_scenario_builder.dart           # Builds Flame Component tree from JSON layers
│   └── generic_customization_renderer.dart     # Renders room furniture, Kaiju clothing & palettes
│
└── minigames/                                  # Parameterized Flame minigame engines (Phase 5+)
```

> **Offline PoC Note**: `PluginRegistry` continues to load action effects, scenario parameters and customization presets from `assets/manifests/poc_default_manifest.json`. In parallel, `PluginEngine` loads backend-shaped plugin/action visibility records from `assets/plugin_data/main_room.json` and `city.json` through `callFakeBackendHandler(ApiRoute.plugins)`. `ActionEngine` exposes public actions to both scenarios and checks their associated plugin scenario. `ScenarioEngine` sequences exits and room door closure. The public contract uses numeric scenario IDs while persisted `KaijuInstance.activeScenarioId` remains a string key for Hive compatibility. The Phase 2 remote adapter will replace the fake handler without changing these interfaces.

### Offline public action contract

`PluginInterface` contains `plugin_key`, integer `plugin_id`, nullable `plugin_actions`, and integer `plugin_scenario`. Each `ActionInterface` contains `action_key`, integer `action_id`, `action_label`, `action_plugin`, integer owning `plugin_id`, and nullable `action_restrictions`. The restriction enum in `lib/const/api_routes.dart` currently defines `only_from_associated_scenario` and `plugins_should_know_public_action_info`.

- `only_from_associated_scenario`: the owning plugin's `plugin_scenario` is the execution destination. If the current scenario differs, `ScenarioEngine` completes the configured scene exit and destination transition before the effect executes.
- `plugins_should_know_public_action_info`: other available plugins expose the action in their action toolbar. The action key and label are public; its execution details remain in the owning action configuration.

The PoC uses `main_room` / plugin 1 / scenario 1 for Sleep, and `city` / plugin 2 / scenario 2 for Eat and Play. Both action restrictions are present on all three core actions, so all buttons render in both scenarios.

---

## 3. Core Dart Data Contracts

### A. Age Phase Enum (`lib/models/age_phase.dart`)

All age-gate logic references this enum. Through Phase 2, every Kaiju starts at `AgePhase.child` as a static value; real aging computation is introduced in Phase 3 via `Features/05-kaiju-lifecycle-and-aging.md`. Starting at `child` ensures the three core PoC actions (Eat, Sleep, Play) are all unlocked from day one.

```dart
/// Ordered by lifecycle progression — ordinal comparisons are intentional.
enum AgePhase { baby, child, young, adult, elder }

extension AgePhaseName on AgePhase {
  String get label => name.toUpperCase(); // e.g. 'ADULT'
}
```

---

### B. Data-Driven Action Config & Generic Executor (`lib/plugins/models/action_plugin_config.dart`)

```dart
import 'package:flutter/foundation.dart';
import '../../models/age_phase.dart';
import '../../models/kaiju_state.dart';

enum ActionType { userTriggered, autonomous, minigame }

@immutable
class ActionPluginConfig {
  final String id;                // e.g. 'eat', 'crush_tank', 'city_destruction', 'destruction_study'
  final String? pluginId;         // Parent plugin bundle ID
  final String displayName;       // User-facing terminal button label
  final ActionType actionType;    // userTriggered | autonomous | minigame
  final bool isEnabled;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final String targetScenarioId;  // e.g. 'default_room', 'metropolis_ruins'
  final AgePhase? minAgePhase;
  final AgePhase? maxAgePhase;
  final List<String> requiredFurniture; // e.g. ['itm_desk'] for study
  final int priority;             // Lower value = higher precedence (0 overrides all)
  final List<String> blockingConditions; // e.g. ['is_sick', 'is_exhausted']
  final Map<String, dynamic> parameters; // Stat deltas, hourly rates, messages, animation key, duration

  const ActionPluginConfig({
    required this.id,
    this.pluginId,
    required this.displayName,
    required this.actionType,
    this.isEnabled = true,
    this.validFrom,
    this.validUntil,
    required this.targetScenarioId,
    this.minAgePhase,
    this.maxAgePhase,
    this.requiredFurniture = const [],
    this.priority = 50,
    this.blockingConditions = const [],
    this.parameters = const {},
  });

  bool isAgeEligible(AgePhase kaijuPhase) {
    final min = minAgePhase;
    final max = maxAgePhase;
    if (min != null && kaijuPhase.index < min.index) return false;
    if (max != null && kaijuPhase.index > max.index) return false;
    return true;
  }

  bool hasRequiredFurniture(List<String> placedFurnitureIds) {
    return requiredFurniture.every((reqId) => placedFurnitureIds.contains(reqId));
  }
}

class ActionResult {
  final bool success;
  final String message;
  final int hungerDelta;
  final int energyDelta;
  final int happinessDelta;
  final Map<String, int> extendedStatDeltas; // e.g. {'intel': 10} in Phase 3+
  final int creditsEarned;
  final String animationSequence;
  final String targetScenarioId;
  final Duration duration;

  const ActionResult({
    required this.success,
    required this.message,
    this.hungerDelta = 0,
    this.energyDelta = 0,
    this.happinessDelta = 0,
    this.extendedStatDeltas = const {},
    this.creditsEarned = 0,
    required this.animationSequence,
    required this.targetScenarioId,
    required this.duration,
  });
}
```

---

### C. Data-Driven Scenario Config (`lib/plugins/models/scenario_plugin_config.dart`)

```dart
import 'package:flame/components.dart';

class ScenarioLayerConfig {
  final String spriteAssetOrUrl;
  final Vector2 position;
  final Vector2 size;
  final int priority; // Z-index (0-20 bg, 21-49 props/furniture behind Kaiju, 50 Kaiju, 51+ foreground)

  const ScenarioLayerConfig({
    required this.spriteAssetOrUrl,
    required this.position,
    required this.size,
    required this.priority,
  });
}

class ScenarioPluginConfig {
  final String id; // e.g. 'default_room', 'hospital_bed', 'metropolis_ruins'
  final String? pluginId;
  final String displayName;
  final bool isEnabled;
  final Vector2 kaijuAnchorPoint;
  final List<ScenarioLayerConfig> layers;
  final Map<String, dynamic> parameters;

  const ScenarioPluginConfig({
    required this.id,
    this.pluginId,
    required this.displayName,
    this.isEnabled = true,
    required this.kaijuAnchorPoint,
    this.layers = const [],
    this.parameters = const {},
  });
}
```

---

### D. Data-Driven Customization Config (`lib/plugins/models/customization_plugin_config.dart`)

```dart
enum CustomizationCategory { furniture, clothing, skin, palette, bootMessage }

class CustomizationPluginConfig {
  final String id; // e.g. 'itm_desk', 'clothing_mech_visor', 'palette_amber'
  final String? pluginId;
  final CustomizationCategory category;
  final String displayName;
  final int priceCredits;
  final bool isEnabled;
  final String? requiredStat; // Item is only active if this stat is enabled in current game phase
  final Map<String, num> statModifiers; // e.g. {'intel': 25, 'happiness': -10}
  final Map<String, dynamic> renderData; // Sprite URL, slot position, z-priority, or shader hex colors

  const CustomizationPluginConfig({
    required this.id,
    this.pluginId,
    required this.category,
    required this.displayName,
    this.priceCredits = 0,
    this.isEnabled = true,
    this.requiredStat,
    this.statModifiers = const {},
    this.renderData = const {},
  });
}
```

---

## 4. Central Data-Driven Plugin Registry (`lib/plugins/plugin_registry.dart`)

The `PluginRegistry` stores the active data configurations loaded from the local PoC JSON manifest (Phase 1) or the Supabase backend (Phase 2+):

The [PoC registry](../../apps/mobile/lib/plugins/plugin_registry.dart) parses four collections, applies enabled entries, and exposes action, scenario and customization lookups. The [remote contract](05-backend-control-and-schemas.md) adds server-side schedule, bundle and dependency filtering. The registry receives all four collections together via `applyBackendManifest(activeBundles: ..., activeActions: ..., activeScenarios: ..., activeCustomizations: ...)`.

A new event can reuse a supported interpreter and assets. A new action type, renderer or minigame template needs a client release. Backend configuration never delivers executable code.

### Offline manifest decoding

The registry decodes all collections before replacing its active entries.
An omitted or null action type or customization category retains the original
user-triggered or palette default. Previously an unrecognized string also
selected that default, exposing unsupported content. Explicit unknown values
now raise FormatException and preserve the previous registry. Furniture
requirements must contain string IDs. Parsed lists and parameter maps are
read-only at the top level. Both executors use the same ordered status flag
checks and inclusive minimum energy threshold.

Manifest readers check string keys and value types before use. Missing or
null optional fields retain their defaults. Invalid record shapes, mistyped
enable flags, unparseable dates and malformed numeric modifiers raise
`FormatException` before registry replacement. Executors check individual
parameter types and finite numbers when reading them.
