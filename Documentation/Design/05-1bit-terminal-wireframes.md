# Design: 05 1-Bit Terminal Wireframes

This document provides visual wireframe approximations of the core screens in the **Unix Tamagotchi** app, adhering strictly to the industrial terminal UI and 1-bit dithered pixel art aesthetic.

---

These mockups span releases. Use [Features/04](../Features/04-poc-scope-and-future-roadmap.md) for timing and [Furniture/01](../Furniture/01-furniture-catalog-and-store.md) for the catalog. Prototype artwork illustrates layout. Its prices, consumable bags and failure screens do not define PoC behavior.

The following PoC layouts share bracketed navigation and a single PID, in the Room header and elsewhere in the footer. The [screen flow](04-screens-flow-and-navigation.md) governs interaction and [Design/02](02-terminal-component-library.md) governs controls. The future concepts below retain their own phase limits.

## 1. Room

```text
PID: 8832                             Credits: 120
//////////////////////////////////////////////////
ENERGY  [||||||||..]   FULLNESS  [||||||||..]   JOY  [||||||||..]

┌                                                ┐
   Type: Godzilla

                   (Flame scene)
          skyline     kaiju     skyline
   ____________________________________________
└                                                ┘

[ 🍴 EAT ]        [ ☾ SLEEP ]         [ 🎮 PLAY ]

> Welcome to your kaiju’s room.
CRAZY_DIAMOND is calmly watching the city.
//////////////////////////////////////////////////
    [ROOM]      [SHOP]      [SWAP]      [CONF]
```

## 2. Shop

```text
                                      Credits: 240
┌                                                ┐
   Choose a kaiju
   Tap a kaiju for details or its price to buy.

   Godzilla                              120 CR
   Cyber Godzilla                        120 CR
   An armored kaiju with a reinforced steel
   body and a built-in laser.
   Your kaiju gets a name when you acquire it.
└                                                ┘
```

Tapping the second price opens this dialog. The catalog remains behind it.

```text
Acquire Cyber Godzilla?
Spend 120 credits? You’ll have 120 credits left.
                   [ CANCEL ]    [ ACQUIRE ]
```

## 3. Swap

```text
┌                                                ┐
   CRAZY_DIAMOND
   Type: Godzilla

   Fullness: 80%    Energy: 60%    Joy: 100%
   [ DEPLOYED ]               [ VIEW GROWTH ]

   KING_CRIMSON_LOOP
   Type: Cyber Godzilla

   Fullness: 75%    Energy: 90%    Joy: 70%
   [ DEPLOY ]                 [ VIEW GROWTH ]
└                                                ┘
```

## 4. Settings

```text
Controls
Button sound                                  75%
[ - ]  |||||||||||||||||||                  [ + ]
Room time                             12:00 (50%)
[ - ]  ||||||||||||                         [ + ]
The room clock runs in real time.

Game info
┌                                                ┐
   Version                                1.0.4
   Graphics                     1-bit pixel art
   Theme                Classic Khaki (default)
   Play mode                            Offline
└                                                ┘
                 [ VIEW GROWTH ]

Customize
Color theme
Welcome message
Kaiju name
              [ RESET ALL SETTINGS ]
```

On the same page, Customize shows the palette choices, welcome text and presets, Edit message, the assigned kaiju name and Reset all settings. See [Customization/01](../Customization/01-customization-overview.md).

## 5. Growth preview

```text
KING_CRIMSON_LOOP
Type: Cyber Godzilla

Growth stage: Child
   Baby    [Child]    Young    Adult    Elder
Growth is a preview. Your kaiju stays at this stage for now.

How your kaiju feels now
Fullness                                      75%
Energy                                        90%
Joy                                           70%

Joy over a week (example)
      50%   65%   65%   90%   95%   75%   70%
             (proportional columns)
      Mon   Tue   Wed   Thu   Fri   Sat   Sun
                    [ BACK ]
```

---

## 6. Critical Failure (ERR_SYS)

> [!NOTE]
> **Progressive Failure Roadmap**:
>
> - **Milestone 1.1 (Initial PoC)**: No failure states; stats clamp at `0`.
> - **Milestone 1.2 (Late Phase 1)**: **Kaiju Exhaustion** when vital stats reach `0` (Kaiju enters a non-destructive exhausted state until cared for).
> - **Phase 3**: **Clinic Recovery (`hospital_recovery`)** for severe exhaustion/injury.
> - **Phase 5+ (Late Future)**: **Permanent Death (`ERR_SYS`)** (below) is pushed as late as possible in the roadmap.

Optional late concept only. A zero meter triggers exhaustion. Permanent death requires separately approved failure rules.

```text
\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
ERR_SYS // CRITICAL FAILURE DETECTED
\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\

FATAL ERROR: REACTOR_SHUTDOWN
SPECIMEN: TITAN-01

CAUSE: UNRECOVERED CRITICAL FAILURE
TIME_OF_FAILURE: 14:32:11

┌──────────────────────────────────────────────┐
│ SYSTEM HALTED.                               │
│ SPECIMEN CANNOT BE RECOVERED.                │
│                                              │
│ [ EMERGENCY REBOOT ]                       │
│ [ ARCHIVE_LOGS ]                           │
└──────────────────────────────────────────────┘

\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
WARNING: ACTION CANNOT BE UNDONE.
\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
```

---

## 7. Furniture Store (STORE_MGR)

> [!NOTE]
> **Phase 2+ Feature**: The Furniture Store (`STORE_MGR`) is excluded from the Phase 1 PoC (which uses static `default_room` furniture props) and launches in Phase 2 alongside `customization_plugins` (`FURNITURE`). Furniture items that modify or unlock Phase 3 extended stats/actions (such as `WORK_STN` / `itm_desk` for `INTEL` and `Demolition Study`) are released in Phase 3 alongside their corresponding stat.

Scrollable catalog for habitat customization.

```text
==================================================
SYS: STORE_MGR // HABITAT OUTFITTING   CR: 1,450
==================================================

┌──────────────────────────────────────────────┐
│ ITEM: SLEEP_POD                              │
│ TYPE: FURNITURE                              │
│ BOOSTS: +40 ENERGY                           │
│ PRICE: 800 CR                                │
│ [ ACQUIRE ]                                │
└──────────────────────────────────────────────┘

┌──────────────────────────────────────────────┐
│ ITEM: NEON_LAMP                              │
│ TYPE: FURNITURE                              │
│ BOOSTS: +10 JOY                              │
│ PRICE: 150 CR                                │
│ [ ACQUIRE ]                                │
└──────────────────────────────────────────────┘

--------------------------------------------------
PID: 8832
==================================================
 [ROOM]      [SHOP]      [SWAP]      [CONF]
```
