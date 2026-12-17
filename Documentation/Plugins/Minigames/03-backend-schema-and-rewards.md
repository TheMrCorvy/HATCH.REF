# Minigames Plugin: 03 Backend Schema, Control & Rewards

This document defines the PostgreSQL DDL, backend management workflow, reward configuration, and scoring roadmap for the Minigame Plugin subsystem.

---

## 1. PostgreSQL DDL Schema

Minigames extend the existing `action_plugins` table via a 1:1 composition relationship. Every row in `minigame_plugins` must have a corresponding row in `action_plugins` with `action_type = 'MINIGAME'`.

```sql
-- Architecture/05 already reserves MINIGAME in the action_type constraint.
-- 1. Minigame Plugins Table (extends action_plugins 1:1)
CREATE TABLE public.minigame_plugins (
    -- Shares PK with action_plugins
    id TEXT PRIMARY KEY REFERENCES public.action_plugins(id) ON DELETE CASCADE,

    -- Category: determines opponent model and session behavior
    category TEXT NOT NULL CHECK (category IN ('SOLO', 'SOLO_VS_PC', 'PVP')),

    -- Session constraints
    session_duration_seconds INTEGER NOT NULL DEFAULT 60
        CHECK (session_duration_seconds BETWEEN 10 AND 120),
    min_energy_required INTEGER NOT NULL DEFAULT 0
        CHECK (min_energy_required BETWEEN 0 AND 100),

    -- PVP ghost configuration (ignored for SOLO and SOLO_VS_PC)
    ghost_pool_strategy TEXT NOT NULL DEFAULT 'RANDOM'
        CHECK (ghost_pool_strategy IN ('RANDOM', 'CLOSEST_SCORE', 'RANDOM_RECENT')),
    ghost_capture_on_pass BOOLEAN NOT NULL DEFAULT true,
    ghost_capture_on_fail BOOLEAN NOT NULL DEFAULT false,
    ghost_pool_max_size INTEGER NOT NULL DEFAULT 500,

    -- Reward config: defines what is awarded on PASS and on FAIL.
    -- See Section 3 for the full JSON schema.
    reward_config JSONB NOT NULL DEFAULT '{}'::jsonb,

    -- Phase-gated feature flags (disabled until Phase 5+)
    score_tracking_enabled BOOLEAN NOT NULL DEFAULT false,
    leaderboard_enabled BOOLEAN NOT NULL DEFAULT false,

    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);


-- 2. Ghost Recordings Table
CREATE TABLE public.minigame_ghost_recordings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    minigame_id TEXT NOT NULL REFERENCES public.minigame_plugins(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    kaiju_id UUID NOT NULL REFERENCES public.kaijus(id) ON DELETE CASCADE,
    score INTEGER,
    result TEXT NOT NULL CHECK (result IN ('PASS', 'FAIL', 'PRACTICE')),
    -- Sparse event timeline for client-side ghost replay (see doc 02 for schema)
    recording_payload JSONB NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Index for efficient ghost pool queries
CREATE INDEX idx_ghost_recordings_minigame_id ON public.minigame_ghost_recordings(minigame_id);
CREATE INDEX idx_ghost_recordings_recent ON public.minigame_ghost_recordings(minigame_id, recorded_at DESC);


-- 3. Seed: Example Minigames
-- Step 1: insert the base action_plugins rows
INSERT INTO public.action_plugins
    (id, plugin_id, display_name, action_type, is_enabled, valid_from, valid_until,
     target_scenario_id, min_age_phase, max_age_phase, priority, blocking_conditions, parameters)
VALUES
(
    'stomp_skyscraper',
    'city_rampage_pack', 'Stomp Skyscraper',
    'MINIGAME', false, NULL, NULL,
    'metropolis_ruins', 'child', NULL, 60,
    '["is_sick", "is_exhausted"]'::jsonb,
    '{"score_threshold": 50, "lives": 3, "obstacle_density": "medium"}'::jsonb
),
(
    'skyline_demolition_race',
    'city_rampage_pack', 'Demolition Race',
    'MINIGAME', false, NULL, NULL,
    'metropolis_ruins', 'child', NULL, 60,
    '["is_sick", "is_exhausted"]'::jsonb,
    '{}'::jsonb
);

-- Step 2: insert the minigame-specific rows
INSERT INTO public.minigame_plugins
    (id, category, session_duration_seconds, min_energy_required,
     ghost_pool_strategy, ghost_capture_on_pass, reward_config)
VALUES
(
    'stomp_skyscraper',
    'SOLO',
    60,
    20,
    'RANDOM',
    true,
    '{
        "pass": {"credits": 50, "stats": {"energy": -10, "hunger": -5}},
        "fail": {"credits": 0,  "stats": {"energy": -5}}
    }'::jsonb
),
(
    'skyline_demolition_race',
    'PVP',
    60,
    20,
    'RANDOM',
    true,
    '{
        "pass": {"credits": 80, "stats": {"energy": -15, "happiness": 15}},
        "fail": {"credits": 10, "stats": {"energy": -10}}
    }'::jsonb
);
```

---

## 2. Backend Management Workflow

Game operators interact with two tables to publish a minigame event:

```mermaid
flowchart TD
    subgraph Ops["Game Operations Dashboard"]
        CreateAction["1. Create / Update\naction_plugins row\n(set action_type='MINIGAME',\nvalid_from, valid_until,\npriority, blocking_conditions)"]
        CreateMinigame["2. Create / Update\nminigame_plugins row\n(category, session_duration_seconds,\nreward_config, ghost settings)"]
        Enable["3. Flip is_enabled = true\non action_plugins"]
    end

    subgraph Flutter["Flutter Client"]
        Manifest["PluginRegistry fetches\ncapability manifest on handshake"]
        UI["Dynamic button bar renders\n[ DEMOLITION_RACE ] alongside Eat, Sleep, Play"]
    end

    CreateAction --> CreateMinigame --> Enable
    Enable -->|Realtime push| Manifest --> UI
```

### Key Operator Controls (via `action_plugins`)

| Column                       | Purpose                                                                                                 |
| :--------------------------- | :------------------------------------------------------------------------------------------------------ |
| `is_enabled`                 | Master on/off switch. Flipping to `false` removes the button instantly for all clients.                 |
| `valid_from` / `valid_until` | Time-bound event window. Client enforces locally; backend validates on reward dispatch.                 |
| `priority`                   | Lower value = higher precedence. Minigame priority never bypasses clinic recovery.                      |
| `blocking_conditions`        | JSON array of runtime conditions (e.g. `is_sick`, `is_sleeping`) that suppress the button.              |
| `parameters`                 | Minigame-specific runtime config (score thresholds, difficulty, obstacle density) without redeployment. |

---

## 3. Reward Configuration

The `reward_config` JSONB column on `minigame_plugins` defines what the player receives for a PASS or FAIL result. All fields are optional; omitted fields produce no effect.

### Full Reward Config Schema

```jsonc
{
    "pass": {
        "credits": 80, // Integer credits added to the player's balance
        "stats": {
            "energy": -15, // Negative = cost; positive = bonus (clamped 0-100)
            "hunger": -10,
            "happiness": 15,
        },
    },
    "fail": {
        "credits": 0,
        "stats": {
            "energy": -5,
        },
    },
}
```

### Reward Type Availability by Phase

| Reward Type        | Available | Phase Gate                     |
| :----------------- | :-------: | :----------------------------- |
| Credits            |    Yes    | Phase 5+ (when minigames ship) |
| Stat bonuses/costs |    Yes    | Phase 5+                       |

Consumable bags have no scheduled release. Aging uses elapsed days. Neither inventory rewards nor lifecycle XP is part of this reward contract. The server grants credits to the player and applies stat deltas to the session Kaiju once.

---

## 4. Scoring & Leaderboard Roadmap

Per the current design decision, scoring in the initial minigame release is **pass/fail only**. Numeric scores are computed client-side during the session but are not persisted or displayed unless `score_tracking_enabled = true`.

### Phased Scoring Rollout

| Target              | Scope                                                      |
| ------------------- | ---------------------------------------------------------- |
| Phase 5+            | SOLO and SOLO_VS_PC with pass/fail rewards, then ghost PVP |
| Later proposal      | Opt-in score tracking and player history                   |
| Subsequent proposal | Group leaderboards, then global leaderboards               |

When `score_tracking_enabled` is flipped to `true` on a specific minigame row, the client begins persisting session scores and displaying them on the result screen. These controls require compatible client support. Keep CLOSEST_SCORE disabled until there is score history.

### Seeding the ghost pool

Offer unranked practice when no compatible opponent exists. Store verified practice recordings with `result = 'PRACTICE'` and a null score. This initial recording path is independent of PASS/FAIL capture flags and grants no competitive result. Only a recording from another player can start a ghost match.

---

## 5. Security & Anti-Cheat Considerations

Because rewards are applied server-side on result dispatch, the client cannot self-award credits or stats:

1. **Server-side reward application**: The client posts only `{ session_token, minigame_id, result, inputs, score?, ghost_recording? }` to the backend. The backend reads `reward_config` from `minigame_plugins` and validates the session outcome from the inputs before applying rewards. A client PASS alone is insufficient.
2. **Session token**: Each session start issues a short-lived token (`session_token`) from the backend. The result endpoint checks its binding to the player, Kaiju, minigame and configuration, then consumes it atomically with the result. Replays cannot grant rewards.
3. **Time window enforcement**: Even if `is_enabled` is cached locally, the backend re-validates `valid_from`/`valid_until` on reward dispatch and rejects out-of-window submissions.
4. **Score bounds**: If `score_tracking_enabled`, the backend validates that the submitted score is plausible given `session_duration_seconds` and the minigame's known maximum score rate. Reject implausible submissions without a reward, including any FAIL payout.

> Cross-reference: [Security/03-attack-prevention.md](../../Security/03-attack-prevention.md) for the broader anti-cheat framework.
