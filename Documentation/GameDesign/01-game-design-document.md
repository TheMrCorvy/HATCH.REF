# Game Design Document: Unix Tamagotchi

---

## 1. High Concept & Creative Vision

**Unix Tamagotchi** is a retro digital companion **primarily marketed toward couples** — two partners sharing, nurturing, and managing a giant Kaiju specimen (inspired by the Godzillaverse) together. Friend groups (`FRIENDS`) and solo players (`SOLO`) are also fully supported, while the game's flagship identity, onboarding, and social features are centered on the online shared care experience for couples and friends.

Instead of ordinary domestic animals, the companions are towering **Kaijus from the Godzillaverse** rendered in hand-crafted **1-bit dithered pixel art sprites** (taking direct visual inspiration from `Desing References/Godzila.webp`, featuring Godzilla looming over city skylines and unleashing dithered atomic breath). In a delightful retro-surreal contrast, the giant Kaiju lives inside an authentic monospace terminal habitat equipped with an oversized bed, chair/couch, desktop workstation, and kitchen. Its daily routine includes devouring compressed balls of human people for sustenance, going to work to destroy cities, and sitting at its desktop workstation to master urban demolition techniques.

### Key Pillars

1. **Authentic Hacker Aesthetic**: Monospace typography (`VT323`), ANSI block characters (`█ ▓ ▒ ░`), prompt syntax (`[ > ACTION ]`), and retro hardware audio beeps.
2. **Progressive Stakes (No Early Permadeath)**:
    - **Milestone 1.1 (Initial PoC)**: Empty meters restrict [care actions](../Features/01-core-kaiju-actions.md) until they reach 1%. The kaiju never dies.
    - **Milestone 1.2 (Late Phase 1)**: Introduces **Exhaustion** when vital stats reach 0 (requiring rest/feeding to recover).
    - **Phase 3**: Introduces **Clinic Recovery (`hospital_recovery`)** when a Kaiju suffers prolonged exhaustion or rampage injury.
    - **Phase 5+ (Late Future)**: Permanent Kaiju death (`ERR_SYS`) is pushed as late as possible.
3. **Unified 1-Bit Dithered Aesthetic**: A cohesive visual language combining the tactile Game Boy DMG style with a Macintosh-inspired industrial diagnostic terminal layout, shaded dynamically with Bayer matrix dithering as exemplified in `Desing References/Godzila.webp`.
4. **Collaborative Kaiju Care (Couples & Friends)**: Support for online multiplayer group mechanics where a romantic couple (`COUPLE`) or a squad of friends (`FRIENDS`) touch phones once to bond and from then on share responsibility for the exact same giant Kaiju online.

---

## 2. Core Game Loops

```mermaid
flowchart TD
    subgraph MicroLoop["Core Action Loop (10-30 Seconds)"]
        InspectStats["Inspect Stat Meters (Hunger / Energy / Happiness)"]
        ChooseAction["Select Action (Eat / Sleep / Play)"]
        WatchAnimation["Watch Dithered Animation & Hear Retro Sound"]
        StatUpdate["Apply costs and gains, recover sleeping Energy over time"]
        InspectStats --> ChooseAction --> WatchAnimation --> StatUpdate --> InspectStats
    end

    subgraph MacroLoop["Daily Session Loop (1-5 Minutes)"]
        CheckIn["Check in on Active Kaiju"]
        MaintainStats["Top off Hunger & Energy"]
        SwitchCompanion["Switch to another owned Kaiju if available"]
        CheckIn --> MaintainStats --> SwitchCompanion
    end
```

---

## 3. Kaiju Mood States & Expressions

The Kaiju's emotional state is derived dynamically from its 3 core meters ($0$ to $100$):

Evaluate moods in order of precedence using the first matching condition in `KaijuInstance.mood`. The order is Exhausted, Hungry, Bored, Ecstatic, then Content. A sleeping specimen's startup log reports that it is asleep. While awake, the low-energy expression is cosmetic. Action eligibility depends on the meters themselves. The persistent [Milestone 1.2 lock](02-balance-curves-and-math.md) blocks Play beyond its normal 15 Energy prerequisite. Phase 3 also checks age and sickness.

| Mood State       | Trigger Condition                  | Visual Dithered Sprite Cue                                      | Terminal Log Message                                                       |
| :--------------- | :--------------------------------- | :-------------------------------------------------------------- | :------------------------------------------------------------------------- |
| **Ecstatic**     | `Happiness >= 85` & `Hunger >= 70` | Dorsal plates glowing, sparkling eyes with heart stipple effect | `[MOOD] <kaiju> emits a resonant sub-bass rumble of pure affection!`       |
| **Content / OK** | All remaining combinations         | Calm rhythmic breathing, light smoke curling from nostrils      | `[MOOD] Reactor stable. Kaiju is calm and observant.`                      |
| **Hungry**       | `Hunger < 30`                      | Snapping jaws, stomping feet with empty stomach bubble          | `[WARNING] Caloric reserves depleted! Feed <kaiju> a ball of humans soon.` |
| **Exhausted**    | `Energy < 20`                      | Dim dorsal plates, heavy steam exhales, resting head on floor   | `[WARNING] Atomic reactor depleted. Kaiju requires rest/dormancy.`         |
| **Bored**        | `Happiness < 30`                   | Swishing spiked tail, chipping at concrete floor                | `[WARNING] Destructive restlessness detected. Play with <kaiju>!`          |

---

## 4. Audio & Haptic Feedback Guidelines

- **Keystroke Click**: Sharp, subtle mechanical keyboard click on every button press.
- **Action Success Chime**: Authentic retro chiptune rising two-tone chime when feeding or playing.
- **Terminal Error Beep**: Low-frequency 440Hz vintage computer bell (`\a`) when an action is blocked due to low energy or insufficient credits.
- **Haptics**: Subtle micro-vibration on action completion (Android `HapticFeedbackConstants.KEYBOARD_TAP`).
