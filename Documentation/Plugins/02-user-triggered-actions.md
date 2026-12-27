# Plugins: 02 User-Triggered Actions

This document specifies the data-driven architecture and generic execution of **User-Triggered Action Plugins** in the **Unix Tamagotchi**.

---

In Phase 2, `crush_tank` has no age bounds. In Phase 3 and later apply the Young–Adult bounds shown below. The 25-credit reward goes only to the player who executed the action. The server revalidates every connected action and commits its effects once.

## 1. Architectural Concept

User-triggered actions represent interactions initiated directly by the player tapping a terminal button in the UI.

Everything is **data-driven**:

- In the initial PoC (Milestone 1.1), **Eat**, **Sleep**, and **Play** are defined in the bundled JSON manifest (`poc_default_manifest.json`) and executed by `GenericUserActionExecutor`.
- In Phase 2+, seasonal events or special abilities (such as **Crush Tanks** or **Search for Relic**) are created and enabled in the backend `action_plugins` table by the product team. They automatically appear as interactive buttons in the UI without any client code changes.

```mermaid
flowchart LR
    Backend["Backend Capability Manifest"] -->|"actions: [eat, sleep, play, crush_tank]"| Registry["PluginRegistry"]
    Registry -->|"Filters Enabled & Eligible Actions"| UIRow["Dynamic Action Button Bar"]
    UIRow --> Btn1["[ EAT ]"]
    UIRow --> Btn2["[ SLEEP ]"]
    UIRow --> Btn3["[ PLAY ]"]
    UIRow --> Btn4["[ CRUSH TANKS ]\n(Dynamically Injected!)"]
```

---

## 2. Dynamic UI Action Injection

The [room action provider](../../apps/mobile/lib/features/room/logic/room_actions.dart) reads public labels, restrictions and effects joined in the validated snapshot during boot. `plugins_should_know_public_action_info` makes an action visible in both plugin contexts. `only_from_associated_scenario` binds execution to the owning plugin scenario; the notifier routes a tap through `ScenarioEngine` when `resolveCare` returns `TravelTo`. The kaiju walks offstage, the Flutter overlay fades to black, the scenario state changes, and the destination fades back in. The [button row](../../apps/mobile/lib/features/room/widgets/action_button_bar.dart) consumes the public label, icon, availability and running state. The effect manifest's `parameters.icon` selects a supported glyph (`meal`, `moon`, `game`, or the terminal fallback). Keep icon selection independent of plugin IDs.

## 3. Generic user action executor

The [decision function](../../apps/mobile/lib/engines/action_engine.dart) checks the same [action requirements](../../apps/mobile/lib/plugins/executors/action_requirements.dart) for both the button and the command, including status flags and `min_energy`. The [executor](../../apps/mobile/lib/plugins/executors/generic_user_action_executor.dart) produces a `CareEffect` for the accepted target. The notifier applies that effect exactly once, even if the selection changed during travel. The [core action rules](../Features/01-core-kaiju-actions.md) use the optional `parameters.recovery_stat` (`hunger`, `energy`, `happiness`) and a positive corresponding delta or timed sleep recovery. Other actions cannot bypass an empty meter. The Energy exception reads the minimum of the eligible Joy action from the same registry.

When the meter named by `recovery_stat` is full, the shared decision returns `CareBlock.fullMeter` before routing or applying any costs. Secondary bonuses never block a tap. A missing role adds no full-meter restriction. The action bar keeps the button visible with a null callback. An accepted Eat or Play may finish its last animation at the cap.

The supported `sleeping` animation persists until Energy reaches 100% or another allowed action starts. For this sequence `duration_ms` controls entry and `wake_duration_ms` controls rising. The bundled manifest has one enabled sleeping sequence. Its `recovery_interval_ms` (5000) and `energy_per_interval` (5) define recovery. Use positive intervals and gains. Sleep has no instant Energy delta beyond bringing zero to 1%. For transient sequences `duration_ms` controls the reset timer. A successful tap resolves `{nickname}` and optional `{changes}` in `success_message`. The latter expands to signed percentages after clamping for every configured nonzero core delta. Other messages retain their text.

### Example Data Configurations (PoC & Event Actions)

```json
[
    {
        "id": "eat",
        "plugin_id": "core_base",
        "display_name": "Eat",
        "action_type": "USER_TRIGGERED",
        "is_enabled": true,
        "target_scenario_id": "city",
        "parameters": {
            "icon": "meal",
            "recovery_stat": "hunger",
            "hunger_delta": 25,
            "energy_delta": -5,
            "happiness_delta": 5,
            "animation_sequence": "eating",
            "duration_ms": 3500,
            "success_message": "You fed {nickname} a nuclear core. {changes}"
        }
    },
    {
        "id": "crush_tank",
        "plugin_id": "military_defense_event",
        "display_name": "Crush Tanks",
        "action_type": "USER_TRIGGERED",
        "is_enabled": true,
        "target_scenario_id": "metropolis_ruins",
        "min_age_phase": "young",
        "max_age_phase": "adult",
        "blocking_conditions": ["is_sick", "is_exhausted"],
        "parameters": {
            "min_energy": 25,
            "hunger_delta": -20,
            "energy_delta": -25,
            "happiness_delta": 40,
            "credit_reward": 25,
            "animation_sequence": "tank_crush_stomp",
            "duration_ms": 4000,
            "success_message": "{nickname} pulverized incoming military tanks! Joy +40%, Salvaged 25 credits!"
        }
    }
]
```
