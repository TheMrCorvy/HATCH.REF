# Features: 04 PoC Scope and Future Roadmap

This document establishes the strict boundaries of the Initial Proof of Concept (PoC) versus the multi-phase product roadmap for the **Unix Tamagotchi**.

---

## 1. Scope Boundary Matrix

| Feature Domain                |                     Included in Initial PoC (Milestone 1.1)                     |                                                                         Deferred to Post-PoC Phases                                                                         | Rationale                                                                                                                            |
| :---------------------------- | :-----------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------------------------------- |
| **Framework**                 |                          🟢 **Flutter + Flame Engine**                          |                                                                                      —                                                                                      | Single codebase prevents costly migrations; Flame drives kaiju viewport.                                                             |
| **Plugin Subsystem**          | 🟢 **Bundled JSON registry (`eat`, `sleep`, `play`, `default_room`, palettes)** |                                      🟡 **Phase 2+**: Remote backend plugin bundles (scenarios, actions, auto-actions, customizations)                                      | The PoC reads scenario data but still constructs the default scene directly. Phase 2 connects the live room to the scenario builder. |
| **Backend & Cloud**           |                          🔴 100% Offline (Local Hive)                           |                                                          🟢 **Phase 2+**: Supabase PostgreSQL, Storage & Realtime                                                           | Zero cloud infrastructure required on Day 1.                                                                                         |
| **Kaiju Stats**               |           🟢 **3 Core Stats only (`Hunger`, `Energy`, `Happiness`)**            |                                                   🟢 **Phase 3+**: Extended stats (`INTEL`, `COMFORT`, `HYDRATION`, `HP`)                                                   | Extra stats ship only when their paired actions and furniture are implemented.                                                       |
| **Failure / Recovery States** |                         🟢 **Matching care at 0%**                          | 🟡 **Milestone 1.2**: Exhaustion state<br>🟢 **Phase 3**: Clinic Recovery (`hospital_recovery`)<br>🔴 **Phase 5+**: Permanent Death (`ERR_SYS`, pushed as late as possible) | Each empty meter restricts care until it reaches 1%. No persistent exhaustion flag.                                                                |
| **Kaiju Capacity**            |             🟢 **Unbounded (Credit-bound only — no server quota)**              |                                                                                      —                                                                                      | Players may own as many kaijus as their credits allow. No backend limit field exists.                                                |
| **Credit sources**            |                              🟢 Fixed 240 Credits                               |                          🟢 **Phase 2**: Crush Tanks event rewards<br>🟡 **Phase 3**: Autonomous work payouts<br>🟢 **Phase 4**: In-App Purchases                           | Pre-calculates exact initial acquisition testing.                                                                                    |
| **Core Actions**              |                    🟢 Eat, Sleep, Play (Data-driven plugins)                    |                                 🟡 **Phase 2+**: Event actions (`Crush Tanks`)<br>🟢 **Phase 3**: `Demolition Study`, `City Rampage` shifts                                 | Sleep lasts until an eligible Eat or Play action.                                                                                                 |
| **Scenarios**                 |                            🟢 Default Room Scenario                             |                                              🟡 **Phase 2**: Metropolis Ruins for events<br>**Phase 3**: Clinic Recovery Ward                                               | Proves generic scenario layer rendering.                                                                                             |
| **Kaiju Lifecycle**           |            🟡 **Growth preview with current stats and an example chart**            |                                                    🟢 **Phase 3**: 5-phase Aging, Autonomous Work & Study, Illness logic                                                    | Keeps early state models minimal.                                                                                                    |
| **Visual System**             |                         🟢 1-Bit Dithered Visual System                         |                                                                       🟡 Additional stippling effects                                                                       | Proves the core dithering and terminal UI aesthetics.                                                                                |
| **Social & Multiplayer**      |                                🔴 Solo play only                                |                                       🟢 **Phase 4**: Collaborative Multiplayer Care for **Couples (`COUPLE`) & Friends (`FRIENDS`)**                                       | Flagship selling point launched in Phase 4 with one-time phone-touch pairing + single-use invite code fallback.                      |
| **Furniture & Habitat**       |                                 🔴 **Excluded**                                 |             🟢 **Phase 2**: Base furniture (for 3 core stats)<br>🟢 **Phase 3**: Stat/Action-paired furniture (e.g. Desk & Chair `WORK_STN` for Study/`INTEL`)              | Furniture that modifies or gates a specific stat is implemented only when that stat is implemented.                                  |
| **Consumable Item Bags**      |                                 🔴 **Excluded**                                 |                                                     🔴 Deferred (actions execute directly without item bag management)                                                      | Avoids inventory bloat; actions are direct plugin buttons.                                                                           |
| **Customization**             |                    🟢 **Room clock, palette themes, boot messages**                    |                                                      🟡 **Phase 2+**: Kaiju clothing/accessories, skins, manual rename                                                      | Per-user and group-scoped visual personalization via customization plugins.                                                          |
| **Ownership Model**           |                      🟢 **Solo-as-group-of-1 data model**                       |                                               🟢 **Phase 4**: `COUPLE` & `FRIENDS` group transitions & per-group active Kaiju                                               | Foundation for seamless solo ↔ multiplayer transition.                                                                               |
| **iOS Platform**              |                                   🔴 Excluded                                   |                                                                🟢 **Phase 3** — before Couple & Friends Mode                                                                | Android-first for PoC. iOS ships in Phase 3 before multiplayer launch.                                                               |

---

## 2. Release dependencies

The matrix sets the earliest release for each mechanic. The dates below are planning estimates. The repository contains the Android PoC. The Phase 1–5 prompt folders currently outline future work.

| Release  | What changes for players                                                                                                                                                                                                                                                                                             | What stays unavailable                                                                                                                |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| 1.1      | SOLO play runs locally. Every specimen stays at Child. Play needs at least 15 Energy. [Care at zero](01-core-kaiju-actions.md) is evaluated per tap.                                                                                                                                                                                                                                | No persistent exhaustion lock, even at zero.                                                                                          |
| 1.2      | Zero Hunger or Energy sets `is_exhausted`. Eat and Sleep remain available. Both meters must reach **at least 20** to clear the lock.                                                                                                                                                                                 | No clinic or permanent loss.                                                                                                          |
| Phase 2  | Android starts a fresh cloud save. The local PoC save stays separate. The server owns progression and credits. Remote manifests drive room rendering. Rename, core furniture, clothing and SOLO alerts become possible. During enabled `crush_tank` events, the acting player earns 25 credits without an age check. | No aging, autonomous work, shared membership or paid credits.                                                                         |
| Phase 3  | iOS, aging, autonomous study and work, illness and clinic recovery launch. Crush Tanks and City Rampage require Young or Adult. Existing cloud specimens start at Child’s configured lower bound and new ones at Baby. The four new stats are INTEL, COMFORT, HYDRATION and HP.                                      | LUME and the lamp’s proposed secondary bonus remain deferred until gameplay rules exist.                                              |
| Phase 4  | Couples and Friends share care. Group alerts and native credit packs launch. A player receives a clone grant at most once per shared group, even after rejoining.                                                                                                                                                    | No minigames or permanent loss.                                                                                                       |
| Phase 5+ | Launch SOLO and SOLO_VS_PC minigames first. When no opponent exists, unranked practice runs seed the ghost pool.                                                                                                                                                                                                     | Permanent death remains optional and disabled until its triggers and recovery window are approved. Old age alone never kills a Kaiju. |

New content can use the existing client interpreters. New mechanics, renderers and minigame templates require compatible client support before the server advertises them.

## 3. Cross-phase acceptance checks

| Situation                                         | Expected outcome                                                                                                                                                            |
| ------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Hunger 20, Energy 19 after exhaustion             | The lock remains. At 20 and 20 it clears. Play still checks its other prerequisites.                                                                                        |
| New cloud account with an existing PoC save       | Start with 240 credits and an empty SOLO roster. Leave local data intact. Signing in again restores the cloud roster and balance.                                           |
| First purchase in Phase 2                         | Reject a 150-credit lamp before first adoption. A 120-credit adoption leaves 120 credits. Two successful Crush Tanks actions bring the balance to 170, enough for the lamp. |
| Phase 3 rollout                                   | Existing cloud specimens start at Child. New ones start at Baby. Neither can use Crush Tanks until Young.                                                                   |
| A Young Kaiju qualifies for work and both studies | Select one activity. Clinic recovery takes precedence, followed by paid work, advanced study and basic study.                                                               |
| Three friends share a 58-credit shift             | Apply the Kaiju’s stat changes once and credit each member 58. A manual event pays only the acting player.                                                                  |
| A friend leaves, rejoins and leaves again         | The first departure with shared specimens grants clones. Later departures from that group grant none. Always return the player’s own assets.                                |
| Two members remain and one leaves                 | Close the group and check each player’s clone eligibility. A voluntary group-wide vote remains a separate operation.                                                        |
| No eligible ghost opponent                        | Offer unranked practice. Only another player can face the resulting recording.                                                                                              |

## 4. Multi-Phase Product Roadmap

```mermaid
gantt
    title Unix Tamagotchi Product Roadmap
    dateFormat  YYYY-MM
    section Phase 1: Core Flutter & Flame Foundation (Offline)
    Milestone 1.1 - Flame Viewport & Dithering Shader      :done, p1_1, 2026-09, 2026-10
    Milestone 1.1 - Bundled Registry and Action Executor :done, p1_2, 2026-09, 2026-10
    Milestone 1.1 - Terminal UI, Store & Palette Custom     :done, p1_3, 2026-10, 2026-11
    Milestone 1.2 - Kaiju Exhaustion State (Zero-Stat Lock) :active, p1_4, 2026-11, 2026-12

    section Phase 2: Cloud Backend, Dynamic Plugins & Base Customizations
    Supabase DB & Unified Plugin Bundle Tables              :p2_1, 2026-12, 2027-01
    Social Auth (Google/Apple) & Manual Rename              :p2_2, 2027-01, 2027-02
    Remote Manifest, Room Integration & Base Furniture/Clothing   :p2_3, 2027-02, 2027-03

    section Phase 3: iOS, Lifecycle, Extended Stats & Autonomous Actions
    iOS Platform Support                                    :p3_0, 2027-03, 2027-04
    5-Stage Aging & INTEL, COMFORT, HYDRATION, HP   :p3_1, 2027-04, 2027-05
    Study Furniture (Desk/Chair) & Demolition Study Plugin  :p3_2, 2027-05, 2027-06
    City Destruction Work & Clinic Recovery Scenario        :p3_3, 2027-05, 2027-06

    section Phase 4: Couple & Friends Mode (Flagship) & IAP
    Couple & Friends Mode — One-Time Touch Pairing + Codes  :crit, p4_0, 2027-06, 2027-07
    Couple Anniversaries & Group Milestones                 :crit, p4_1, 2027-07, 2027-08
    Shared Kaiju Care Realtime Sync (Per-Group Active Kaiju):crit, p4_2, 2027-08, 2027-09
    Native credit packs & Argentina payout setup  :p4_3, 2027-09, 2027-10

    section Phase 5+: Post-Launch Expansions
    Minigame Plugins (SOLO, SOLO_VS_PC, PVP Ghost)          :p5_1, 2027-10, 2027-12
    Optional Critical Failure / Permanent Death (ERR_SYS)   :p5_2, 2027-12, 2028-01
```
