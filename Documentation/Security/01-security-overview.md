# Security: 01 Security Architecture Overview

This document consolidates the security posture of Unix Tamagotchi across client hardening, backend access control, and anti-abuse mechanisms. It supplements the payment-specific security covered in `Payments/04-security-and-anti-cheat.md`.

**Related documents in this section:**

- [02-supabase-self-hosted.md](02-supabase-self-hosted.md) — Docker network isolation, TLS, PostgreSQL hardening, secrets, backups
- [03-attack-prevention.md](03-attack-prevention.md) — Credit manipulation, DDoS, SQL injection, auth security, audit logging

---

## 1. Defense Layers Summary

| Layer          | Mechanism                                                          | Phase                      |
| -------------- | ------------------------------------------------------------------ | -------------------------- |
| Client         | Flutter AOT obfuscation + `--split-debug-info`                     | PoC → Production           |
| Client         | `flutter_secure_storage` for JWT tokens (Keystore / Keychain)      | Phase 2                    |
| Client         | Clock tamper heuristic (monotonic vs wall clock)                   | Proposed client diagnostic |
| Infrastructure | VPS firewall — only ports 80/443 exposed                           | Phase 2                    |
| Infrastructure | Docker internal network — PostgreSQL never internet-facing         | Phase 2                    |
| Infrastructure | Cloudflare WAF — L3/L7 DDoS absorption                             | Phase 2                    |
| Infrastructure | Nginx rate limiting — 20 req/s per IP                              | Phase 2                    |
| Backend        | Server-side timestamp validation (authoritative guard)             | Phase 2                    |
| Backend        | Supabase RLS — deny-first, per-table access policies               | Phase 2                    |
| Backend        | `add_credits` server function — client cannot write credit balance | Phase 2                    |
| Backend        | Immutable `credit_ledger` — append-only audit trail                | Phase 2                    |
| Backend        | Kaiju action rate limiting (cooldown enforcement)                  | Phase 2                    |
| Backend        | IAP receipt idempotency via `store_order_id` UNIQUE                | Phase 4                    |
| Backend        | IAP server-side verification (Google RTDN / Apple App Store V2)    | Phase 4                    |
| Pairing        | One-time NFC/BLE tokens (and 1-use fallback codes) with 60s TTL    | Phase 4                    |

---

## 2. Server-Side Timestamp Validation (Phase 2)

The proposed client-side `TimeIntegrityCheck` (see `Payments/04`) has a known bypass: the monotonic baseline resets on app kill + restart. Once the Supabase backend is live, **all `last_interaction_at` writes must be validated server-side**. The client anti-tamper check is only a diagnostic. Set interaction timestamps on the server.

```sql
-- Reject writes where the stored timestamp deviates more than 30 seconds from server time
CREATE OR REPLACE FUNCTION validate_interaction_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    IF ABS(EXTRACT(EPOCH FROM (NEW.last_interaction_at - NOW()))) > 30 THEN
        RAISE EXCEPTION
            'TIMESTAMP_TAMPER: stored timestamp deviates from server time by >30s';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER enforce_interaction_timestamp
BEFORE UPDATE OF last_interaction_at ON public.kaijus
FOR EACH ROW EXECUTE FUNCTION validate_interaction_timestamp();
```

---

## 3. Row-Level Security (RLS) Policy Checklist

Enable RLS and define explicit access policies when introducing each table. Apply minimum role grants alongside policies. Clients read their own profile and group data. Server operations authorize and commit changes. For private preferences limit access to the owner and current membership. Keep tokens, votes, clone grants, receipts and reward settlement behind server operations. Public catalog reads require an authenticated session.

These excerpts cover core tables. Verify all grants and policies against [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security) and [PostgreSQL privileges](https://www.postgresql.org/docs/current/sql-grant.html) before deployment.

```sql
-- profiles: each user can only read their own row
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "profiles_self_only" ON public.profiles
    FOR SELECT TO authenticated USING (auth.uid() = id);

-- Helper function (SECURITY DEFINER with search_path locked) to avoid infinite RLS recursion on group_members
CREATE OR REPLACE FUNCTION public.get_user_group_ids(uid UUID)
RETURNS SETOF UUID
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT group_id FROM public.group_members WHERE user_id = uid AND uid = auth.uid();
$$;

-- kaijus: only members of the owning group can read
ALTER TABLE public.kaijus ENABLE ROW LEVEL SECURITY;
CREATE POLICY "kaijus_group_members_only" ON public.kaijus
    FOR SELECT TO authenticated USING (group_id IN (SELECT public.get_user_group_ids(auth.uid())));

-- active_group_kaijus: only members of the group can read the group's active Kaiju
ALTER TABLE public.active_group_kaijus ENABLE ROW LEVEL SECURITY;
CREATE POLICY "active_group_kaijus_members_only" ON public.active_group_kaijus
    FOR SELECT TO authenticated USING (group_id IN (SELECT public.get_user_group_ids(auth.uid())));

-- group_members: users can only see members of groups they belong to
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY "group_members_visibility" ON public.group_members
    FOR SELECT TO authenticated USING (group_id IN (SELECT public.get_user_group_ids(auth.uid())));

-- plugins / scenario_plugins / action_plugins / customization_plugins: read-only for all authenticated users
ALTER TABLE public.plugins ENABLE ROW LEVEL SECURITY;
CREATE POLICY "plugin_bundles_read_only" ON public.plugins
    FOR SELECT USING (auth.role() = 'authenticated');

ALTER TABLE public.action_plugins ENABLE ROW LEVEL SECURITY;
CREATE POLICY "plugins_read_only" ON public.action_plugins
    FOR SELECT USING (auth.role() = 'authenticated');

ALTER TABLE public.scenario_plugins ENABLE ROW LEVEL SECURITY;
CREATE POLICY "scenario_plugins_read_only" ON public.scenario_plugins
    FOR SELECT USING (auth.role() = 'authenticated');

ALTER TABLE public.customization_plugins ENABLE ROW LEVEL SECURITY;
CREATE POLICY "customization_plugins_read_only" ON public.customization_plugins
    FOR SELECT USING (auth.role() = 'authenticated');
```

---

## 4. Kaiju Action Rate Limiting (Phase 2)

During a connected action, lock the active Kaiju, verify membership, selection and eligibility and check the server’s `last_action_at` against the configured cooldown. Reject an overlapping request before applying deltas. Record acceptance and its reward in the same transaction. Keep action cooldowns separate from the elapsed-decay timestamp so background updates never initiate a player cooldown.

## 5. Pair-Bond Token Security (Phase 4)

As specified in `Multiplayer/03-pair-bond-connection.md`:

- **Single-use (1 user only)**: Whether exchanged via first-time physical NFC/BLE phone touch or entered as a no-NFC fallback code, a token is marked `used = true` on first acceptance and binds **only 1 user** into the target `COUPLE` or `FRIENDS` group. Re-use returns `409 CONFLICT`.
- **First-time pairing only**: Once bonded, group membership is persisted in `group_members` and reconnecting members keep access until departure or dissolution.
- **60-second TTL**: Enforced server-side. Expired tokens return `410 GONE`.
- **Server-generated only**: Tokens are never computed on the client.
- **Not logged**: Excluded from analytics, crash reporting, and FCM pipelines.

```sql
CREATE TABLE public.pair_bond_tokens (
    token_hash TEXT PRIMARY KEY,
    initiator_user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    invitee_user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    kaiju_id UUID REFERENCES public.kaijus(id) ON DELETE CASCADE,
    accepted_at TIMESTAMPTZ,
    target_group_id UUID REFERENCES public.groups(id) ON DELETE CASCADE,
    group_type TEXT NOT NULL CHECK (group_type IN ('COUPLE', 'FRIENDS')),
    used BOOLEAN NOT NULL DEFAULT false,
    redeemed_by_user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL DEFAULT NOW() + INTERVAL '60 seconds'
);

ALTER TABLE public.pair_bond_tokens ENABLE ROW LEVEL SECURITY;
CREATE INDEX idx_pair_bond_tokens_expires ON public.pair_bond_tokens(expires_at);
```

---

## 6. Local Storage — What Must Never Go Into Hive

The PoC uses Hive for game state persistence. The following data must never be stored in Hive plain-text:

| Data              | Correct Storage                                            |
| ----------------- | ---------------------------------------------------------- |
| JWT / auth tokens | `flutter_secure_storage` (Android Keystore / iOS Keychain) |
| Pairing tokens    | In-memory only — never persisted                           |
| User PII          | Supabase only (post-PoC)                                   |
| IAP receipt data  | Supabase only (post-PoC)                                   |

Hive stores local game state and personal display settings. Never authentication material.

---

## 7. Plugin Management — Admin Access Control

Authenticate operators individually through the private admin tool. Authorize changes on its backend. Only trusted server code may hold a service-role credential. It bypasses RLS, so RLS cannot restrict a leaked credential. Never ship it to a Flutter client or dashboard browser.
