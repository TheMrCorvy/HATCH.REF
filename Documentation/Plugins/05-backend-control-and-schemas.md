# Plugins: 05 Backend Control & Schemas

This document defines the backend database schemas, remote configuration payloads, and management workflows for orchestrating **Plugin Bundles** (scenarios, user actions, autonomous actions, and customizations like furniture and clothing) in the **Unix Tamagotchi**.

---

## 1. Backend Orchestration Model

The backend acts as the mission control for the generic Flutter plugin engine. Product managers and game operators can:

1. **Create or toggle entire Event/Feature Plugin Bundles** (`plugins` table) or individual items (`scenario_plugins`, `action_plugins`, `customization_plugins`) in PostgreSQL / Supabase.
2. **Schedule limited-time events** by setting `valid_from` and `valid_until` timestamps.
3. **Rebind Scenarios & Furniture Prerequisites**: Point an action to any scenario (e.g. binding `crush_tank` to `hospital_bed`) or require specific room furniture (e.g. requiring `itm_desk` for `destruction_study`).
4. **Ship New Customizations & Events Without Code Changes**: Add new furniture, Kaiju clothing/accessories, room palettes, actions, or scenarios via JSON payloads and remote sprite assets.

```mermaid
flowchart LR
    Manager["Product Team / Game Ops Dashboard"] -->|1. Configure Plugin Bundles & JSON Params| DB[(PostgreSQL Tables:\nplugins\nscenario_plugins\naction_plugins\ncustomization_plugins)]
    DB -->|2. Client Handshake / Realtime Sync| Client["Flutter Mobile App (Generic Engine)"]
    Client -->|3. Updates PluginRegistry| UI["Dynamically Rendered UI, Customizations & Flame Scenes"]
```

---

## 2. Schema and seed data

Use the [Architecture/05 DDL](../Architecture/05-database-and-auth.md) once. The following rows illustrate the Phase 3 catalog. For Phase 2, seed `crush_tank` with both age bounds NULL. Enable the event bundle, its action and the bundle supplying `metropolis_ruins` together. Leave work disabled until Phase 3 even when the scenario is available.

```sql
-- Seed Default Plugin Bundles
INSERT INTO public.plugins (id, display_name, is_enabled) VALUES
('core_base',              'Core Habitat & Care Pack',   true),
('study_academy_pack',     'Demolition Academy Pack',    false),
('city_rampage_pack',      'Metropolis Rampage Pack',    false),
('clinic_recovery_pack',   'Containment Clinic Pack',    false),
('military_defense_event', 'Military Defense Event Pack',false);

-- Seed Default Scenarios
INSERT INTO public.scenario_plugins (id, plugin_id, display_name, is_enabled, parameters) VALUES
('default_room',     'core_base',            'Terminal Habitat Room',     true, '{"supports_furniture": true, "ambient_fog": true, "dither_pattern": "bayer4x4"}'::jsonb),
('metropolis_ruins', 'city_rampage_pack',    'Metropolis Ruins',          true, '{"supports_furniture": false, "dither_pattern": "bayer4x4", "skyline_theme": "TOKYO_1954"}'::jsonb),
('hospital_bed',     'clinic_recovery_pack', 'Clinic Recovery Ward',      true, '{"supports_furniture": false, "vital_monitor": true, "iv_drip_level": "FULL"}'::jsonb),
('containment_silo', 'core_base',            'Sub-Zero Containment Silo', true, '{"supports_furniture": false, "radiation_shielding": "MAX", "cryo_temp_k": 77}'::jsonb);

-- Seed Default Actions
INSERT INTO public.action_plugins (id, plugin_id, display_name, action_type, is_enabled, target_scenario_id, min_age_phase, max_age_phase, required_furniture, priority, blocking_conditions, parameters) VALUES
('eat',                'core_base',              'Eat (Ball of Humans)', 'USER_TRIGGERED', true,  'default_room',     NULL,    NULL,    '[]'::jsonb,          50, '[]'::jsonb, '{"icon": "meal", "recovery_stat": "hunger", "hunger_delta": 25, "energy_delta": -5, "happiness_delta": 5}'::jsonb),
('sleep',              'core_base',              'Sleep (Dormancy)',     'USER_TRIGGERED', true,  'default_room',     NULL,    NULL,    '[]'::jsonb,          50, '[]'::jsonb, '{"icon": "moon", "recovery_stat": "energy", "animation_sequence": "sleeping", "duration_ms": 3200, "wake_duration_ms": 850, "recovery_interval_ms": 5000, "energy_per_interval": 5, "hunger_delta": -10, "energy_delta": 0, "happiness_delta": 0}'::jsonb),
('play',               'core_base',              'Play (Smash Toys)',    'USER_TRIGGERED', true,  'default_room',     'child', NULL,    '[]'::jsonb,          50, '["is_sick", "is_exhausted"]'::jsonb, '{"icon": "game", "recovery_stat": "happiness", "hunger_delta": -15, "energy_delta": -20, "happiness_delta": 30, "min_energy": 15}'::jsonb),
('crush_tank',         'military_defense_event', 'Crush Tanks',          'USER_TRIGGERED', false, 'metropolis_ruins', 'young', 'adult', '[]'::jsonb,          60, '["is_sick", "is_exhausted"]'::jsonb, '{"credit_reward": 25, "min_energy": 25, "hunger_delta": -20, "energy_delta": -25, "happiness_delta": 40}'::jsonb),
('destruction_study',  'study_academy_pack',     'Demolition Academy',   'AUTONOMOUS',     false, 'default_room',     'child', 'young', '["itm_desk"]'::jsonb, 40, '["is_sick", "is_exhausted"]'::jsonb, '{"extended_stat_rates_per_hour": {"intel": 5}}'::jsonb),
('advanced_demolition','study_academy_pack',     'Advanced Demolition',  'AUTONOMOUS',     false, 'default_room',     'young', 'young', '["itm_desk"]'::jsonb, 35, '["is_sick", "is_exhausted"]'::jsonb, '{"extended_stat_rates_per_hour": {"intel": 12}}'::jsonb),
('city_destruction',   'city_rampage_pack',      'City Rampage',         'AUTONOMOUS',     false, 'metropolis_ruins', 'young', 'adult', '[]'::jsonb,          30, '["is_sick", "is_exhausted"]'::jsonb, '{"bounty_per_hour": 12, "intel_bounty_scale": 0.01}'::jsonb),
('hospital_recovery',  'clinic_recovery_pack',   'Hospital Recovery',    'AUTONOMOUS',     false, 'hospital_bed',     NULL,    NULL,    '[]'::jsonb,           0, '[]'::jsonb, '{"required_status_flag": "is_sick", "recovery_rate": 5}'::jsonb);
```

---

## 3. Remote capability manifest

`GET /v1/plugins/manifest` returns the [OpenAPI PluginManifest](../Contracts/01-openapi-spec.yaml). Use the [bundled JSON](../../apps/mobile/assets/manifests/poc_default_manifest.json) as a complete example of its shape. The gateway maps database values into the same snake_case records the client parses.

| Collection       | Publication checks                                                                                                                                                                                                                |
| ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `plugins`        | Enabled parent within its server-time window.                                                                                                                                                                                     |
| `scenarios`      | Enabled child of an active parent. Lift `layers` and `kaiju_anchor_point` out of stored parameters into the top-level scenario record. Preserve `supports_furniture` inside parameters. Use the 4×4 Bayer renderer.               |
| `actions`        | Enabled, scheduled and supported, with an active parent and available target scenario. Emit `blocking_conditions` as flag names and `required_furniture` as catalog IDs. Age bounds are inclusive and ordered by lifecycle index. |
| `customizations` | Enabled with active parent and an available `required_stat`, if any. Publish only active modifier keys, along with `price_credits` and `render_data`.                                                                             |

Validate JSON types and references before publishing. Keep `main_room` and `city` available for the current PoC contract. Existing local saves that contain `default_room` restore as `main_room`. Apply the [direct-action parameters](02-user-triggered-actions.md) or [autonomous rates](03-non-user-triggered-actions.md) for the selected action type. The Phase 5+ minigame extension also requires its matching template and configuration. A scenario change alone never changes the action type or bypasses a health check.

The seed above omits some presentation and rate fields. Merge the complete bundled care parameters and the Phase 3 examples before enabling those rows. Eligibility depends on the selected Kaiju and occupied furniture slots. Recheck it at execution time.
