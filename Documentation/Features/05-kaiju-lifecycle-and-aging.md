# Features: 05 Kaiju Lifecycle & Aging

## 1. Overview

> **PoC Status**: Aging is **deferred to Phase 3** (requires the Supabase backend and progressive stat system). Through Phase 2, all Kaijus remain in a static phase (`child`). The local `ageInDays` field starts at 1 but does not increment. Phase thresholds and durations come from the backend (`kaiju_lifecycle_config` table, per kaiju type) and are never hardcoded in the client.

The Unix Tamagotchi Kaiju lifecycle is divided into **5 sequential phases**. Each phase unlocks or locks specific plugins, changes the Kaiju's animations and personality responses, and affects the rate at which stats decay. The total lifespan of a Kaiju titan is open-ended — old age alone cannot kill a Kaiju. An Elder enters a stable late-life state with altered behavior.

---

### Phase 3 activation

On activation, initialize each existing cloud specimen exactly once at its type’s configured Child threshold. Count elapsed days from activation for these specimens. New adoptions begin at Baby, day zero. Do not replay time from the PoC or Phase 2. Clones preserve the source’s age and `age_updated_at`. Advance this timestamp by settled whole days to preserve the remainder across retries.

## 2. The 5 Lifecycle Phases

| Phase     | Index | Suggested Duration (TBD) | `age_in_days` Range (TBD) | Description                                                                                                             |
| --------- | ----- | ------------------------ | ------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| **Baby**  | 0     | ~1 day                   | 0 ≤ age < 1               | Freshly hatched titan. Highly dependent, rapid stat decay, minimal interaction set.                                     |
| **Child** | 1     | ~3 days                  | 1 ≤ age < 4               | Juvenile titan. Becomes playful and stompy. Destruction Academy plugin unlocks.                                         |
| **Young** | 2     | ~7 days                  | 4 ≤ age < 11              | Sub-adult titan. Near peak energy. Advanced Demolition Study unlocks. City Destruction and Crush Tanks become eligible. |
| **Adult** | 3     | ~14 days                 | 11 ≤ age < 25             | Full Apex Titan. City Destruction remains available. Study plugins lock.                                                |
| **Elder** | 4     | Indefinite               | 25 ≤ age                  | Ancient Titan. Slower stat decay. City Destruction work plugins lock. Requires more care.                               |

> All numeric values above are **TBD**. Final durations will be defined per kaiju type in the `kaiju_lifecycle_config` backend table. The values here are design reference points, not implementation targets.

---

## 3. Plugin Availability Matrix

The backend can override any cell in this matrix via the `min_age_phase`, `max_age_phase`, and `required_furniture` fields on `action_plugins`. Before Phase 3, `crush_tank` has no age bounds. `hospital_recovery` requires `is_sick` regardless of age. This table represents the **default intended design**.

| Plugin                                      | Baby | Child | Young | Adult | Elder | Furniture Prerequisite           |
| ------------------------------------------- | ---- | ----- | ----- | ----- | ----- | -------------------------------- |
| `eat` (Ball of Humans)                      | ✅   | ✅    | ✅    | ✅    | ✅    | None                             |
| `sleep` (Dormancy)                          | ✅   | ✅    | ✅    | ✅    | ✅    | None                             |
| `play` (Smash Toys)                         | ❌   | ✅    | ✅    | ✅    | ✅    | None                             |
| `destruction_study` (Demolition Academy)    | ❌   | ✅    | ✅    | ❌    | ❌    | `itm_desk` (Workstation & Chair) |
| `advanced_demolition` (Advanced Demolition) | ❌   | ❌    | ✅    | ❌    | ❌    | `itm_desk` (Workstation & Chair) |
| `city_destruction` (City Rampage Work)      | ❌   | ❌    | ✅    | ✅    | ❌    | None                             |
| `crush_tank` (Crush Tanks)                  | ❌   | ❌    | ✅    | ✅    | ❌    | None                             |
| `hospital_recovery`                         | ✅   | ✅    | ✅    | ✅    | ✅    | None                             |

---

## 4. Aging Algorithm — Design Principles

Inspired by the mechanics of the most successful Tamagotchi lineups (Gen 1-4, Tamagotchi P's, Tamagotchi Uni), adapted for this game's backend-driven architecture:

### 4.1 Real-Time Age Progression

Age advances based on **real-world elapsed time**, not on app usage sessions. A kaiju ages whether or not the player opens the app. This is computed server-side via a daily `pg_cron` job that increments `kaijus.age_in_days` and checks phase thresholds.

```
EVERY DAY:
  For each kaiju:
    apply each elapsed day once, including missed days
    new_phase = resolve_phase(kaiju_type, age_in_days)
    IF new_phase != current_phase:
      trigger phase_transition event
      broadcast to all group members
      re-evaluate which plugins are now active
```

### 4.2 Phase Transition Events

When a phase boundary is crossed:

- A push notification is sent to all group members: `[ EVO_MGR ] <KaijuName> has reached phase: <PHASE_NAME>.`
- The kaiju's sprite and animation pool update to the new phase's assets.
- The `PluginRegistry` is re-synced with the backend to apply any new age-gate changes.
- A phase transition animation plays on next app open (similar to the Tamagotchi evolution animation).

### 4.3 Care Quality Influence (TBD)

In classic Tamagotchis, how well you care for the kaiju during childhood determines which character variant it evolves into. A similar system is **planned but not yet designed** for this game:

- High average stats during `child` phase → unlocks premium `young` sprite variant.
- Consistent feeding during `young` → unlocks bonus stat multiplier in `adult` phase.
- This is a post-Phase-2 consideration and must not be implemented prematurely.

### 4.4 Stat Decay Modifiers Per Phase

Each phase has a stat decay multiplier applied on top of the base rates from `GameDesign/02-balance-curves-and-math.md`:

| Phase | Hunger Multiplier | Energy Multiplier | Happiness Multiplier |
| ----- | ----------------- | ----------------- | -------------------- |
| Baby  | 1.5× (fast)       | 1.5× (fast)       | 1.5× (fast)          |
| Child | 1.2×              | 1.2×              | 1.2×                 |
| Young | 1.0× (baseline)   | 1.0×              | 1.0×                 |
| Adult | 1.0×              | 1.0×              | 1.0×                 |
| Elder | 0.7× (slower)     | 0.7× (slower)     | 0.8×                 |

> These multipliers are **TBD** and will be tunable from the backend via `kaiju_lifecycle_config.stat_decay_modifiers`.

---

## 5. Backend Configuration — `kaiju_lifecycle_config` Table

Phase durations are **per kaiju type** and come exclusively from the backend. This ensures different kaiju types feel distinct without requiring client updates.

```sql
-- Defines the aging schedule for each kaiju type
CREATE TABLE public.kaiju_lifecycle_config (
    kaiju_type TEXT NOT NULL REFERENCES public.kaiju_catalog(kaiju_type) ON DELETE CASCADE,
    phase_index INTEGER NOT NULL CHECK (phase_index BETWEEN 0 AND 4),
    phase_name TEXT NOT NULL CHECK (phase_name IN ('baby', 'child', 'young', 'adult', 'elder')),
    min_age_days INTEGER NOT NULL,           -- Age (in days) at which this phase begins
    stat_decay_modifiers JSONB NOT NULL DEFAULT '{
        "hunger": 1.0,
        "energy": 1.0,
        "happiness": 1.0
    }'::jsonb,
    sprite_pool_id TEXT,                    -- Which sprite set to load for this phase
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (kaiju_type, phase_index)
);

-- Example seed data (all durations TBD)
INSERT INTO public.kaiju_lifecycle_config (kaiju_type, phase_index, phase_name, min_age_days, stat_decay_modifiers, sprite_pool_id) VALUES
('godzilla', 0, 'baby',   0,  '{"hunger": 1.5, "energy": 1.5, "happiness": 1.5}'::jsonb, 'godzilla_baby'),
('godzilla', 1, 'child',  1,  '{"hunger": 1.2, "energy": 1.2, "happiness": 1.2}'::jsonb, 'godzilla_child'),
('godzilla', 2, 'young',  4,  '{"hunger": 1.0, "energy": 1.0, "happiness": 1.0}'::jsonb, 'godzilla_young'),
('godzilla', 3, 'adult',  11, '{"hunger": 1.0, "energy": 1.0, "happiness": 1.0}'::jsonb, 'godzilla_adult'),
('godzilla', 4, 'elder',  25, '{"hunger": 0.7, "energy": 0.7, "happiness": 0.8}'::jsonb, 'godzilla_elder');
```

### Client-Side Phase Resolution

The client resolves the current phase from the cached lifecycle config and `kaiju.ageInDays`:

```dart
AgePhase resolvePhase(String kaijuType, int ageInDays, List<LifecycleConfig> config) {
  final sorted = config
      .where((c) => c.kaijuType == kaijuType)
      .toList()
      ..sort((a, b) => b.minAgeDays.compareTo(a.minAgeDays)); // descending

  for (final entry in sorted) {
    if (ageInDays >= entry.minAgeDays) {
      return AgePhase.values[entry.phaseIndex];
    }
  }
  return AgePhase.baby;
}
```

---

## 6. Plugin Age Gates

See `Plugins/01-plugin-architecture-overview.md` for the `AgePhase` enum and updated `ActionPluginConfig` contract.

Age gates are stored as `min_age_phase` and `max_age_phase` string fields on each `action_plugins` row in the backend. The client reads these as part of the capability manifest and the `PluginRegistry` enforces them before rendering any action button.

```
Plugin is renderable only if:
  kaiju.currentPhase >= plugin.minAgePhase  (if defined)
  kaiju.currentPhase <= plugin.maxAgePhase  (if defined)
  AND all other enable conditions are met
```

---

## 7. Plugin Priority & Conflict System (TBD)

> **Status**: This section is in early definition. The infrastructure will be built with this in mind, but numeric values are tunable. Preserve the order clinic → paid work → advanced study → basic study.

When multiple autonomous plugins could trigger simultaneously (e.g., a kaiju is both sick and at working age), a priority system resolves conflicts. Lower priority values win.

### Intended Priority Tiers

| Priority | Intent                                | Example Plugins                                           |
| -------- | ------------------------------------- | --------------------------------------------------------- |
| 0–10     | Critical overrides — block all others | `hospital_recovery`                                       |
| 11–30    | Paid work                             | `city_destruction` (30)                                   |
| 31–60    | Study                                 | `advanced_demolition` (35), then `destruction_study` (40) |
| 61–100   | Low priority / optional               | Optional autonomous routines (TBD)                        |

### `blocking_conditions` Format

Each plugin can declare conditions that prevent it from running. These are checked per Kaiju before execution. The global manifest carries the rules:

```json
{
    "id": "city_destruction",
    "priority": 30,
    "blocking_conditions": ["is_sick", "is_exhausted"]
}
```

The `hospital_recovery` plugin, by contrast, declares no blocking conditions — it requires `is_sick` and takes priority over work and study.

Check eligibility before priority. For example, a Young Kaiju with the workstation and 15 Energy can study even though the example work shift requires 20 Energy.

See `Plugins/05-backend-control-and-schemas.md` for the manifest contract and seed rows.
