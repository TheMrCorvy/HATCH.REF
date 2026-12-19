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

## 4. Switching Implementation

In the local SOLO PoC, switching logic ensures the new kaiju is correctly loaded into the active scene state:

```text
FUNCTION switchActiveKaiju(gameState, targetKaijuId):
  // Find the requested kaiju in the player's inventory
  targetKaiju = FIND kaiju IN gameState.ownedKaijus WHERE kaiju.id == targetKaijuId

  IF targetKaiju IS NULL THEN
    THROW ERROR("Kaiju not found in memory")

  // Update the active reference in the global state
  gameState.setActiveKaiju(targetKaiju.id)

  LOG(targetKaiju.nickname + " moved into the room.")
```
