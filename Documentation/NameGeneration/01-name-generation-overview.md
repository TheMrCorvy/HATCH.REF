# Name Generation: 01 System Overview

This document defines the automated kaiju naming system for the **Unix Tamagotchi**. Every kaiju receives a generated designation at the moment of adoption. Names are **generated once and persist across launches, subject to the [one-time legacy conversion](02-per-type-name-pools.md#save-compatibility)** — they can only be changed manually through the post-PoC backend rename feature.

---

## 1. Design Philosophy

Kaiju designations in Unix Tamagotchi serve a dual purpose:

1. **Lore Immersion**: Names read as internal system designations, consistent with the Tactical 1-Bit Cyber-Specimen OS aesthetic. A kaiju designation like `ORBIT_BRASS_PAUSE` or `MENDING_OPAL_PULSE` feels like a classified biological specimen ID.
2. **Indirect references** come from expressive word pairs, material imagery and powers such as time skips or repair. Compose original identifiers.

> The names should feel like they belong in a classified government database of living digital weapons.

---

## 2. Scope Matrix (PoC vs. Post-PoC)

| Capability                        |     PoC (Offline / Hive)      |      Post-PoC (Supabase Backend)      |          Future (Token-Bank Engine)          |
| :-------------------------------- | :---------------------------: | :-----------------------------------: | :------------------------------------------: |
| Auto-generate name at adoption    |  🟢 Client-side static pool   |       🟢 Server-side flat pool        |       🟢 Server-side token composition       |
| Name pool per kaiju type          |  🟢 Hardcoded in Dart source  |  🟢 Stored in `name_pools` DB table   |       🟢 Token bank + affinity weights       |
| Combinatorial name space          |    20 Pipscale, 21 Boltbud    |        20 Pipscale, 21 Boltbud        |          4,000+ combinations / type          |
| Global uniqueness guarantee       |        🔴 Not enforced        |            🔴 Not enforced            |       Best-effort collision avoidance        |
| New kaiju type without app update |    🔴 Requires Dart change    |       Add catalog and pool rows       | Add catalog, fallback pool and affinity rows |
| Player-initiated rename           |       🔴 Not available        | 🟢 Via `PATCH /kaijus/{kaijuId}/name` |    🟢 Via `PATCH /kaijus/{kaijuId}/name`     |
| Rename UI (`[ RENAME ]` button)   |        🔴 Not rendered        |  🟢 Rendered in Customization screen  |     🟢 Rendered in Customization screen      |
| Name validation rules             |            🔴 N/A             | 🟢 Server enforced (length, charset)  |     🟢 Server enforced (length, charset)     |
| Group-synced nickname             | 🟢 Local Hive key (solo only) |   🟢 Synced via Realtime broadcast    |       🟢 Synced via Realtime broadcast       |

---

## 3. Name Structure

Generated names consist of **2 to 5 uppercase tokens** separated by underscores, following the terminal identifier format already established by the UI (e.g. `VITALS.ENERGY`, `STAT: IDLE_ID_004`).

```
[TOKEN_A]_[TOKEN_B]                   → 2 words  (e.g. MENDING_OPAL)
[TOKEN_A]_[TOKEN_B]_[TOKEN_C]         → 3 words  (e.g. ORBIT_BRASS_PAUSE)
[TOKEN_A]_[TOKEN_B]_[TOKEN_C]_[D]     → 4 words  (e.g. ORBIT_BRASS_PAUSE_ECHO)
[A]_[B]_[C]_[D]_[E]                   → 5 words  (rarest, reserved for legendary variants)
```

**Rules:**

- All uppercase, no special characters beyond `_`.
- Minimum 2 tokens, maximum 5 tokens.
- Use original concepts and short system suffixes.
- Each kaiju **type** has its own curated token pool (see Section 5).

---

## 4. PoC Implementation: Static Client-Side Pools

In the PoC, there is **no backend call** for name generation. Each kaiju type has a pre-composed list of valid names embedded directly in the Dart source. One name is randomly selected at adoption time and persisted to Hive.

[generateKaijuName](../../apps/mobile/lib/core/naming/kaiju_name_generator.dart) chooses a rarity tier, then samples uniformly within that tier. Unknown types fall back to Pipscale. See [the full pools](02-per-type-name-pools.md) for probabilities. The store calls this function at adoption. Players can change the result only through the separate Phase 2 rename operation.

## 5. Kaiju-Type Pool Assignment

Each registered Kaiju type maps to a thematic pool designed to match the titan's personality and lore role:

| Kaiju Type | Theme                     | Pool Source                      |
| :--------- | :------------------------ | :------------------------------- |
| `pipscale` | Organic, rounded, curious | Minerals, growth and restoration |
| `boltbud`  | Clockwork, energetic      | Orbits, tempo and sparks         |

See the [complete wordlists and offline migration](02-per-type-name-pools.md).

---

## 6. Post-PoC: Backend-Driven Generation

When the Supabase backend is introduced (Phase 2), name generation moves server-side:

```mermaid
sequenceDiagram
    participant Client as Flutter Client
    participant API as Supabase Edge Function
    participant DB as PostgreSQL

    Client->>API: POST /store/purchase { kaijuType: "pipscale", groupId }
    API->>DB: Sample the configured rarity tier, then one matching pipscale name
    DB-->>API: "MENDING_OPAL_PULSE"
    API->>DB: INSERT INTO kaijus (nickname = 'MENDING_OPAL_PULSE', ...)
    API-->>Client: 201 { id: "...", nickname: "MENDING_OPAL_PULSE", ... }
```

The `name_pools` table stores the same curated entries currently hardcoded in Dart, but becomes remotely extensible — new pools for new kaiju types can be added without an app update.

```sql
CREATE TABLE name_pools (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    kaiju_type    TEXT NOT NULL REFERENCES kaiju_catalog(kaiju_type) ON DELETE CASCADE,
    name          TEXT NOT NULL,
    token_count   SMALLINT NOT NULL,       -- number of underscore-separated tokens
    rarity        TEXT DEFAULT 'common',   -- 'common' | 'rare' | 'legendary'
    created_at    TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (kaiju_type, name)
);
```

---

## 7. Future System: Composable Token-Bank Generation

The Phase 2 backend (Section 6) migrates the static Dart pool to a PostgreSQL table but still picks from a flat list of **pre-composed** names. This is sufficient for the initial catalog of 2 kaiju types, but it does not scale: adding a new kaiju type requires manually curating a new list, and the total number of reachable names is bounded by the list size.

The following system is proposed for a later phase. It augments the flat `name_pools` table with a **token bank** from which the backend **composes** names at generation time, reducing repeat names. A finite pool cannot guarantee unique names for unbounded ownership. IDs distinguish specimens, including same-name clones.

### 7.1 Core Concept

Instead of storing `MENDING_OPAL_PULSE` as a single row, the system stores its three constituent tokens separately, each tagged with a semantic role and per-type affinity weights:

| Token     | Role       | pipscale affinity | boltbud affinity |
| :-------- | :--------- | :---------------- | :--------------- |
| `MENDING` | `MODIFIER` | 0.9               | 0.4              |
| `OPAL`    | `NOUN`     | 0.9               | 0.3              |
| `PULSE`   | `SUFFIX`   | 0.7               | 0.7              |
| `ORBIT`   | `MODIFIER` | 0.2               | 1.0              |
| `BRASS`   | `NOUN`     | 0.2               | 1.0              |
| `PAUSE`   | `SUFFIX`   | 0.1               | 0.9              |

A name is generated by sampling one token per required role in order, biased by the Kaiju type's affinity weights. The result is joined with underscores. The `pipscale` specimen will statistically rarely receive `ORBIT_BRASS_PAUSE` and the `boltbud` specimen will statistically rarely receive `MENDING_OPAL_PULSE` — but neither combination is technically impossible, which preserves the element of surprise.

### 7.2 Token Bank Schema

```sql
CREATE TABLE name_tokens (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    token       TEXT NOT NULL UNIQUE,
    role        TEXT NOT NULL,    -- 'MODIFIER' | 'NOUN' | 'SUFFIX'
    rarity      TEXT NOT NULL DEFAULT 'common',  -- 'common' | 'rare' | 'legendary'
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Per-type affinity: how likely a token is to appear for a given kaiju type (0.0 – 1.0)
CREATE TABLE name_token_affinity (
    token_id    UUID NOT NULL REFERENCES name_tokens(id) ON DELETE CASCADE,
    kaiju_type  TEXT NOT NULL REFERENCES kaiju_catalog(kaiju_type) ON DELETE CASCADE,
    weight      NUMERIC(3,2) NOT NULL DEFAULT 0.5,  -- 0.00 to 1.00
    PRIMARY KEY (token_id, kaiju_type)
);

```

### 7.3 Generation Algorithm

```
FUNCTION composeName(kaijuType, tokenCountRange = [2, 5], maxAttempts = 10):

  FOR attempt IN 1..maxAttempts:
    tokenCount = weightedRandom(tokenCountRange)  -- 2 most common, 5 rarest

    roles = ['MODIFIER', 'NOUN']
    IF tokenCount >= 3: roles += ['SUFFIX']
    IF tokenCount >= 4: roles += ['SUFFIX']        -- second suffix tier
    IF tokenCount == 5: roles += ['SUFFIX']        -- third suffix tier (legendary)

    tokens = []
    FOR role IN roles:
      candidates = tokens for this role and kaijuType with positive affinity and eligible rarity
      tokens.append(weightedRandom(candidates, by = affinity))

    candidate = JOIN(tokens, '_')

    IF length(candidate) <= 24 AND candidate is unused:
      RETURN candidate

  RETURN sampleFromCuratedPool(kaijuType)
```

**Key properties:**

- Repeated names are permitted. Keep the curated pool as a fallback.
- **Rarity** is derived from the rarest token in the composed name, not from a hard-coded pool position. A name containing a `legendary` token is itself legendary.
- **Combinatorial space** before length and affinity filters with 20 MODIFIERs × 20 NOUNs × 10 SUFFIXes yields 20 × 20 + 20 × 20 × 10 = **4,400 unique 2-3 token combinations** per kaiju type with the initial token set — trivially extensible by adding tokens without any app update.

### 7.4 Extending the System

For a supported type with a catalog entry, compatible assets and a fallback pool, configure token composition in two steps.

1. Insert rows into `name_token_affinity` for the new `kaiju_type` against existing tokens, setting weights that reflect the archetype.
2. Optionally insert new token rows into `name_tokens` if the archetype demands vocabulary not yet in the bank.

Adding a new token to the bank automatically benefits **all** kaiju types that have an affinity row for it.

---

## 8. Name Display in the UI

Generated names keep their uppercase letters and underscores in the VT323 theme. Surrounding labels and log text use normal sentence case.

| Location        | Example                                                    |
| --------------- | ---------------------------------------------------------- |
| Swap and growth | `MENDING_OPAL_PULSE` with `Type: Pipscale` on its own line |
| Customize       | `MENDING_OPAL_PULSE (assigned automatically)`              |
| Log             | `MENDING_OPAL_PULSE rumbles happily.`                      |

The shared header carries only credits in Room and Shop. The room overlay shows the type alone. See the [screen flow](../Design/04-screens-flow-and-navigation.md).

---

## 9. Cross-References

- [02-per-type-name-pools.md](./02-per-type-name-pools.md) — Full curated wordlists per kaiju type with rarity rules.
- [Customization/03-kaiju-name-customization.md](../Customization/03-kaiju-name-customization.md) — Post-PoC manual rename feature, UI spec, and validation rules.
- [Features/02-kaiju-store-and-credits.md](../Features/02-kaiju-store-and-credits.md) — `processStorePurchase` integration point.
- [Architecture/05-database-and-auth.md](../Architecture/05-database-and-auth.md) — `KAIJUS.nickname` column definition.
