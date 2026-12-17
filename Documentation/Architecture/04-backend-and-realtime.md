# Architecture: 04 Backend and Realtime Architecture

While the Initial Proof of Concept (PoC) operates 100% offline, the backend architecture is designed to connect the Flutter mobile client to **Supabase** (PostgreSQL, GoTrue Auth, Realtime WebSockets) for dynamic plugin manifests, cloud backups, and multiplayer shared kaiju care interactions.

---

## 1. High-Level Backend Topology

```mermaid
sequenceDiagram
    autonumber
    actor Player as Flutter Client
    participant ClientSDK as Supabase Flutter SDK
    participant GoTrue as GoTrue Auth Service
    participant Postgres as PostgreSQL DB (RLS)
    participant Realtime as Supabase Realtime (WebSockets)
    actor Manager as Game Operations Manager

    Note over Player,ClientSDK: App Launch & Handshake
    Player->>ClientSDK: Fetch Capability Manifest
    ClientSDK->>Postgres: Via GET /v1/plugins/manifest, resolve active bundles and dependencies
    Postgres-->>ClientSDK: Returns active plugin bundles & data configs
    ClientSDK-->>Player: Populates Data-Driven PluginRegistry

    Note over Manager,Player: Dynamic Operation (Zero Code Changes)
    Manager->>Postgres: INSERT / UPDATE plugins & action_plugins (e.g. 'city_destruction' or new event pack)
    Postgres-->>Realtime: Logical Replication Change Event
    Realtime-->>Player: Broadcast 'PLUGIN_MANIFEST_UPDATED' on public:plugins
    Player->>Player: Refresh manifest and recompute buttons and autonomous eligibility
```

---

## 2. Dynamic Plugin Synchronization in Flutter

When the app launches or reconnects, a Riverpod provider queries the capability manifest (including parent plugin bundles, scenarios, user/autonomous actions, and customizations such as furniture, clothing, and palettes) and synchronizes the local `PluginRegistry`:

The gateway returns one consistent snapshot. It evaluates bundle and action schedules against server time and includes only available children and scenarios. See [Plugins/05](../Plugins/05-backend-control-and-schemas.md) for field names and dependency checks.

```text
on launch or reconnect:
    subscribe to public:plugins
    request GET /v1/plugins/manifest with the current session
    validate and parse plugins, scenarios, actions and customizations
    replace the registry together and refresh the UI
```

The PoC loads the bundled manifest directly. Phase 2 reuses the same data model. On sync failure, keep the last complete snapshot for display and retry. A stale client cannot approve actions, purchases or payouts.

## 3. Realtime and execution

Treat [PLUGIN_MANIFEST_UPDATED](../Contracts/02-websocket-asyncapi-events.md) as a signal to fetch the snapshot again. Handle deletions, disabled parents, expired schedules and changed dependencies. Refresh at schedule boundaries even when no row changes.

Only eligible `USER_TRIGGERED` entries become direct action buttons. The server runs `AUTONOMOUS` activities from Phase 3. Phase 5+ `MINIGAME` controls open dedicated sessions. Every connected mutation rechecks current server rules.
