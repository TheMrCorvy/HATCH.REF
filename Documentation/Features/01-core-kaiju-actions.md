# Features: 01 Core Kaiju Actions (As Plugins)

This document specifies how the **3 core Tamagotchi actions** (**Eat**, **Sleep**, and **Play**) are implemented as the initial **User-Triggered Action Plugins** in the **Unix Tamagotchi**.

---

## 1. Action Mechanics & Plugin Architecture

In accordance with the plugin engine architecture:

- Core actions are **modular plugins** described by `ActionPluginConfig` and interpreted by `GenericUserActionExecutor`.
- The UI reads visible actions from the validated plugin snapshot. The notifier accepts only an `ActionKey` and repeats the shared eligibility check at tap time.
- Apply an accepted action immediately in its own scene or once on arrival after travel. Keep the [original target](03-kaiju-inventory-and-switching.md#4-offline-switching-contract) through completion. The diagram below shows the effects after routing.
- Future actions (e.g. `Crush Tanks`, `Search for Artifact`) plug into this exact same pipeline.

```mermaid
stateDiagram-v2
    [*] --> Idle

    Idle --> Eating: executePluginAction(eat)
    Eating --> Idle: After 3.5s duration

    Idle --> Sleeping: executePluginAction(sleep)
    Sleeping --> Eating: Eligible Eat wakes the kaiju
    Sleeping --> Playing: Eligible Play wakes the kaiju

    Idle --> Playing: executePluginAction(play)
    Playing --> Idle: After 3.0s duration
```

---

## 2. Action Specifications

Evaluate each tap against the active kaiju's current meters. At 0% Fullness,
Energy or Joy, allow only the corresponding Eat, Sleep or Play action. If
several are empty, any matching action that passes its prerequisites works.
Allow Sleep when empty Joy needs Play and Energy is below Play's configured
minimum. Eat's small Joy bonus alone never qualifies it as the Joy action.
Recheck all three meters after each change. At 1% a meter stops restricting
actions. Keep navigation, purchases and switching available throughout.

A successful Eat or Play tap immediately applies the configured changes and
restarts that action's animation and timer, including repeated taps. Log each
result with the actual changes after clamping, including zero for a full meter.
Rejected actions leave stats, timers and poses intact. Both the action bar and
executor use the same [plugin requirements](../Plugins/02-user-triggered-actions.md).

### Action 1: Eat (Devour Ball of Humans)

- **Plugin ID**: `'eat'`
- **Target Scenario**: `city`. From `main_room`, the kaiju walks through the room exit before eating and remains in the city when the action ends.
- **Visual Animation**: Eating sprite sequence (1-bit dithered bitmap animation: giant Kaiju lifting and devouring a compressed ball of human people, with micro-silhouette particle dispersal rendered via stipple dithering).
- **Stat Deltas**:
    - **Hunger**: $+25$ (Clamped at $100$).
    - **Energy**: $-5$ (Digestion fatigue, minimum $0$).
    - **Happiness**: $+5$ (Satisfaction bonus).
- **Duration**: $3.5\text{ seconds}$.

---

### Action 2: Sleep (Dormancy / Slumber)

- **Plugin ID**: `'sleep'`
- **Target Scenario**: `main_room`. From `city`, the kaiju walks off screen, the scene fades to black during the swap, and the room fades in. The door swings inward from its right hinge. The kaiju enters from below with its arms held still and its feet stepping in turn. Once the tail clears the opening the door swings shut flush with the wall, and the kaiju climbs onto the bed.
- **Visual Animation**: Walk a small oval toward the bed, turn, tuck the paws, curve the tail around the body and lower the head. Keep breathing with closed eyes until an eligible Eat or Play tap. Rise over the configured 1.8-second wake duration before walking down through the same bottom entrance. Disable Sleep during entry and rest. A blocked tap, navigation or switching never wakes a sleeper.
- **Stat Deltas**:
    - **Energy**: If empty, start at 1%. Otherwise keep the current value. Starting when the curl-up ends, restore 5 percentage points per complete five seconds of real sleep, up to 100%. Count offline time and standby sleep. Sleeping replaces Energy decay. Fullness and Joy keep their usual offline decay.
    - **Hunger**: $-10$ (Metabolism during rest).
    - **Happiness**: $+0$.
- **Duration**: The manifest times the entry and wake transitions. Sleep persists per kaiju through restarts. Charge Fullness once on entry. At full Energy the kaiju stays asleep. If only Joy is empty and Energy is below the Play minimum, wait for recovery to unlock Play.

---

### Action 3: Play (Demolition Practice / Smash Toys)

- **Plugin ID**: `'play'`
- **Target Scenario**: `city`. From `main_room`, the kaiju walks out before play and stays in the city after the action.
- **Visual Animation**: Playful destruction sprite sequence (1-bit dithered bitmap animation: Kaiju playfully swatting miniature tanks, stomping toy skyscrapers, and flashing mini atomic sparks with ordered Bayer matrix fading).
- **Stat Deltas**:
    - **Happiness**: $+30$ (Clamped at $100$).
    - **Hunger**: $-15$ (Physical exertion burns calories).
    - **Energy**: $-20$ (Tires out the Kaiju).
- **Prerequisite Check**:
    - If `Energy < 15`, action is rejected with warning:
      `> [ALERT] <nickname> is too exhausted to play! Needs dormancy.`
    - From Milestone 1.2, `is_exhausted` also blocks Play until Hunger and Energy are both ≥ 20. From Phase 3, sickness and the Baby age gate also block it.
- **Duration**: $3.0\text{ seconds}$.
