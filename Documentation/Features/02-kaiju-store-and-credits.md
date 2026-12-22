# Features: 02 Kaiju Store and Credits

This document specifies the in-game Kaiju store, credit balance economics, and dynamic acquisition rules for the **Unix Tamagotchi**.

---

## 1. Credit Economy & Dynamic Capacity Rules

1. **Starting Capital**: The player begins the game with **240 credits**.
2. **First purchase**: Adopt a Kaiju before buying furniture or cosmetics. Enforce this in the store and on the server from Phase 2. This preserves access to care and event earnings. Free PoC palette and boot settings remain available.
3. **Unbounded Kaiju Ownership (Credit-Bound Only)**:
    - There is no server-side limit on how many Kaiju specimens a player can own.
    - A player may adopt as many Kaijus as their credit balance allows. With 240 starting credits and Kaijus at 120 each, a new player can adopt up to 2 specimens immediately ($2 \times 120 = 240$). As credits accumulate through events, city destruction work or IAP, the roster grows without any code changes.
4. **PoC fixed grant**: For Day 1 PoC, there are no credit top-ups; players spend from their initial 240 credit grant.

---

## 2. Store Catalog

| Item ID               | Kaiju Type       | Display Name       | Cost        | Traits                                                                                                                                           |
| :-------------------- | :--------------- | :----------------- | :---------- | :----------------------------------------------------------------------------------------------------------------------------------------------- |
| `item_godzilla`       | `godzilla`       | **Godzilla**       | 120 Credits | Apex saurian titan, dorsal plates, atomic breath animations, balanced stats, 1-bit dithered pixel sprite (see `Desing References/Godzila.webp`). |
| `item_cyber_godzilla` | `cyber_godzilla` | **Cyber Godzilla** | 120 Credits | Cybernetic apex titan, steel hull, laser blast animations, same PoC decay rates, 1-bit dithered pixel sprite.                                    |

---

## 3. Shop interaction

Show the balance in the shared header. A fresh visit starts without a selection. Tapping a card reveals its description and naming note below the title. The price is independently tappable and opens a confirmation for that card even when a different one was selected. Removing the detached purchase button keeps the cost and target together.

The dialog names the kaiju and shows the price and remaining credits. Insufficient funds show the shortfall and disable Acquire. Cancel, outside dismissal and system back leave the balance and roster intact. Only a confirmed purchase calls the existing transaction, which checks funds again. Success returns to Room with the first companion selected or the existing deployment preserved.

## 4. Transaction Logic

The dialog sends only a `CatalogItemId` to `buyKaiju`. The [adoption service](../../apps/mobile/lib/state/adoption.dart) derives the type and checked nonnegative price from the same catalog the shop displays. The caller cannot supply a price, group or nickname.

1. An absent ID returns `UnknownItem` and leaves state intact. Insufficient balance returns `InsufficientFunds` with the required price and available credits and appends the warning to the log. Neither path creates a companion.
2. After checking the balance, generate a unique local ID and a [per-type name](../NameGeneration/01-name-generation-overview.md). Tests supply both generators. The PoC group stays `solo_local`. Manual rename starts in Phase 2.
3. Debit the catalog price once, append the new companion, select it only on first adoption and log the acquisition. Persist the snapshot and return `Purchased` with its ID and price paid. Only this outcome completes navigation.

In Phase 2+, `POST /store/purchase` selects the catalog price and name on the server. Verify membership, debit the purchaser, record the ledger entry, insert the group Kaiju and set the first active selection in one transaction. The 240-credit opening grant is per player, once. Joining a group or reconnecting never grants it again.
