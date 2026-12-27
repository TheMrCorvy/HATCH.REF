# Game Design: 02 Balance Curves & Mathematical Models

This document defines the mathematical formulas, decay rates, and deterministic state derivations for the **Unix Tamagotchi**, including time-elapsed autonomous work shifts.

---

## 1. Stat Dynamics Matrix (PoC Core vs. Later Phases)

### 1.1 PoC Core Stats (Phase 1)

In the initial PoC (Milestone 1.1), each digital Kaiju specimen possesses **3 primary attributes** bounded strictly between $[0, 100]$:

| Attribute                     | Normal Decay Rate (Active) | Standby Decay Rate (Inactive) | Replenished By                         | Depleted By                                              |
| :---------------------------- | :------------------------- | :---------------------------- | :------------------------------------- | :------------------------------------------------------- |
| **Hunger / Saturation ($H$)** | $-5\text{ points / hour}$  | $-0.5\text{ points / hour}$   | **Eat Action** ($+25$) (Nuclear core)  | Natural metabolism, Sleep ($-10$), Play ($-15$), Rampage |
| **Energy ($E$)**              | $-4\text{ points / hour}$  | $-0.4\text{ points / hour}$   | **Sleep** (+5 every 5 seconds of rest) | Awake time, Play ($-20$), Eat ($-5$)                     |
| **Happiness / Joy ($M$)**     | $-6\text{ points / hour}$  | $-0.6\text{ points / hour}$   | **Play Action** ($+30$), Eat ($+5$)    | Natural boredom                                          |

At 0%, [matching care](../Features/01-core-kaiju-actions.md) applies to each of the three meters. It clears at 1%. Play still needs its manifest Energy minimum. Immediate deltas apply once per accepted tap. Logs show the difference between the new bounded value and the previous value.

> **Milestone 1.2 (Exhaustion State)**: Once Milestone 1.2 is enabled after the initial PoC, if `Energy == 0` or `Hunger == 0`, the `is_exhausted` flag is set to `true`. An exhausted Kaiju cannot execute `Play` or `Crush Tanks` until its Energy and Hunger are both at least $20$ via `Sleep` and `Eat`.

### 1.2 Progressive Extended Stats (Phase 3+)

Additional stats are stored in `kaijus.extended_stats` and are introduced **only when their paired actions and furniture plugins ship**:

| Extended Stat               | Phase Introduced | Paired Action / Mechanic                                                                                    | Paired Furniture Prerequisite / Modifier                        |
| :-------------------------- | :--------------: | :---------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------- |
| **Intellect (`intel`)**     |     Phase 3      | `destruction_study`, `advanced_demolition` (increases `city_destruction` credit bounty by $+1\%$ per point) | Requires `itm_desk` (`WORK_STN` desktop & chair) placed in room |
| **Comfort (`comfort`)**     |     Phase 3      | Reduces passive `energy` & `happiness` decay rates                                                          | Modified by `itm_couch` (`COUCH_MOD`)                           |
| **Hydration (`hydration`)** |     Phase 3      | Secondary metabolic stat alongside `hunger`                                                                 | Modified by `itm_disp` (`HYDRA_DISP`)                           |
| **Health (`hp`)**           |     Phase 3      | Depleted by prolonged exhaustion or rampage hazards; triggers `hospital_recovery` when critical             | Modified by `itm_pod` (`SLEEP_POD`) & `itm_kit` (`KITCH_UNIT`)  |

---

## 2. Action Deltas (Core Plugins)

$$
\begin{aligned}
\mathbf{\Delta}_{\text{EAT}} &= \begin{bmatrix} \Delta H \\ \Delta E \\ \Delta M \end{bmatrix} = \begin{bmatrix} +25 \\ -5 \\ +5 \end{bmatrix} \quad \text{(Eat Nuclear Core)} \\
\mathbf{\Delta}_{\text{SLEEP}} &= \begin{bmatrix} \Delta H \\ \Delta E \\ \Delta M \end{bmatrix} = \begin{bmatrix} -10 \\ 0 \\ 0 \end{bmatrix} \quad \text{(Kaiju Slumber / Dormancy)} \\
\mathbf{\Delta}_{\text{PLAY}} &= \begin{bmatrix} \Delta H \\ \Delta E \\ \Delta M \end{bmatrix} = \begin{bmatrix} -15 \\ -20 \\ +30 \end{bmatrix} \quad \text{(Smash Toy Buildings / Tanks)} \\
\mathbf{\Delta}_{\text{CRUSH\_TANK}} &= \begin{bmatrix} \Delta H \\ \Delta E \\ \Delta M \\ \Delta\text{Credits} \end{bmatrix} = \begin{bmatrix} -20 \\ -25 \\ +40 \\ +25 \end{bmatrix} \quad \text{(Crush Military Tanks)}
\end{aligned}
$$

---

On entry to sleep, raise an empty Energy meter to 1%. After the configured entry animation, each complete 5 seconds adds 5 Energy up to 100. The first gain arrives 8.2 seconds after the tap with the bundled 3.2-second animation. Use real time for both active and standby sleepers. Replace offline Energy decay with this recovery, keeping the normal Fullness and Joy rates. Carry fractional intervals across restarts and discard them on wake. At 100% wake in the room. On a long absence resume Energy decay only after the first interval that fills Energy.

The first three actions ship in 1.1. `crush_tank` is a Phase 2 event with a minimum of 25 Energy. Its Young–Adult gate starts in Phase 3.

## 3. Autonomous Work Shift Formula (City Destruction)

Phase 3 uses the same rounding as the existing Dart evaluator. For one eligible `city_destruction` shift, measure elapsed whole minutes, divide by 60 and clamp hours to [0, max_shift_hours]. Round each total to the nearest integer with ties away from zero.

```text
credits = round(hours * bounty_per_hour * (1 + intel * intel_bounty_scale))
energyDelta = round(hours * energy_per_hour)
hungerDelta = round(hours * hunger_per_hour)
```

The example in [Plugins/03](../Plugins/03-non-user-triggered-actions.md) caps shifts at 8 hours. With 20 INTEL, four hours yield round(4 × 12 × 1.20) = 58 credits, −24 Energy and −16 Hunger. Apply stat changes once per Kaiju. Each eligible member receives the payout once in their own account.

## 4. Live and offline stat decay

> Phase 1 reads `lastInteractionTimestamp` from Hive on hydration. Phase 2 uses server timestamps and server-side decay for cloud saves. Keep the offline save separate.

Use the same rates on load, on resume and while playing. Calculate whole
minutes of wall time. The active companion loses 5 Fullness, 4 Energy and
6 Joy per hour. Standby runs at one tenth of these rates. Starting from
100% with no previous partial losses, rounded Joy first drops to 99% after
5 whole active minutes, Fullness after 6 and Energy after 8 awake minutes.
Each drop removes that meter's restriction on its [care action](../Features/01-core-kaiju-actions.md).

Do not round each minute independently. A single minute would always round
to zero. Carry each meter's rounding error forward across checks and saves.
One point contains 600 units so a whole minute at either rate has an exact
integer cost. For each meter use the following calculation.

```text
minutes = MAX(0, WHOLE_MINUTES(now - lastInteractionTimestamp))
weight = IF active THEN 10 ELSE 1
units = previousRemainder + hourlyRate * minutes * weight
loss = FLOOR((units + 300) / 600)
nextRemainder = units - 600 * loss
value = CLAMP(value - loss, 0, 100)
```

Recover sleep before applying losses. Sleeping discards the previous Energy
remainder. When a sleeper reaches the cap during the interval, use only whole
minutes since the first full tick for Energy, bounded by the elapsed interval.
While still sleeping use zero Energy minutes. Fullness and Joy use the entire
interval. Advance the saved time by the whole minutes consumed. At the end of
sleep start the next interval from the current check. Applying the calculation
again at the same instant leaves the meters unchanged.
