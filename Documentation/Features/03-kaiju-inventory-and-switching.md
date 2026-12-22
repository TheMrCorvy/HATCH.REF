# Features: 03 Kaiju Inventory and Switching

This document specifies the Kaiju specimen inventory architecture, companion switching mechanics, and stat preservation rules for the **Unix Tamagotchi**.

---

## 1. Dynamic Inventory Model

The player's inventory dynamically accommodates all adopted Kaijus:

The roster grows with each purchase. For a player-facing example see the [Swap wireframe](../Design/05-1bit-terminal-wireframes.md#3-swap).

---

## 2. Active vs. Standby Rules

1. **One Active Companion Per Group Room**: Actions (`Eat`, `Sleep`, `Play`, `Crush Tanks`) target the group's currently designated active companion (`active_group_kaijus`). In multiplayer groups (`COUPLE` or `FRIENDS`), the active Kaiju is shared **per-group** so every member in the group always sees and interacts with the exact same Kaiju in the habitat room.
2. **Standby Stat Decay Suppression**: While resting in standby, a kaiju's stats decay at a heavily reduced rate ($0.1\times$ normal rate) so the player or group is never penalized for rotating companions.
3. **Instant Switching**: The local PoC changes selection immediately. For connected play the server validates membership and ownership, commits the change and broadcasts it. Reconcile optimistic UI with the committed selection.

---

## 3. Roster presentation

Swap lists the owned kaiju in the shared inset frame. Each card places its name above the catalog type, then smaller spaced fullness, energy and joy values. A heavier frame and disabled Deployed action identify the active companion. Deploy switches to the chosen kaiju and returns to Room. View growth opens that card's [preview](../Design/04-screens-flow-and-navigation.md#growth) without changing the deployment. The empty roster points players to Shop.

## 4. Offline switching contract

The following decisions apply to the [planned mobile contracts](../Architecture/08-mobile-type-contracts.md).
The current PoC returns silently for a missing ID and can redirect an in-flight
action to the newly selected companion.

- Look up the requested `KaijuId` in the owned roster. On a miss, return
  `SwitchResult.notOwned`. Preserve selection, roster, credits, log, pending
  actions and timers. Skip the save and stay on the current screen.
- On success, select the owned companion immediately, log the deployment,
  request persistence and return `SwitchResult.selected`. Deploy opens Room
  only on this result.
- A care action targets the companion active when the tap is accepted. If the
  player switches during travel, **finish the action on the original companion
  in standby**. Its destination, animation, stat changes and timer follow it.
  Keep the new selection and allow that companion to act independently.
  Switching back shows the original companion's current progress. Apply the
  effect and append its normal action log exactly once.

These rules cover a live offline session. Restart still follows
[offline hydration](../Architecture/06-offline-first-and-state.md). Connected
play requires a separate server contract for accepting the active target.
