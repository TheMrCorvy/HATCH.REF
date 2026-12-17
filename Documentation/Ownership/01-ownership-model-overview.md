# Ownership: 01 Unified Ownership Model Overview

## 1. Core Philosophy

Every user in the Unix Tamagotchi ecosystem gets a personal `SOLO` group upon registration. This group forms the foundation of the player experience.

### Core Principle

**Kaijus belong to GROUPS, not to individual users.**

This unified 'group of 1' ownership model reconciles solo and multiplayer gameplay. Instead of separate `kaijus` and `shared_kaijus` concepts, all kaijus exist within a group context.

## 2. Group Types

The `group_type` dictates not only capacity but also subtle shifts in kaiju personality and behavior.

> **Marketing Note**: The game is **primarily marketed as a couple experience (`COUPLE`)**, while also supporting **friend groups (`FRIENDS`)** and **solo play (`SOLO`)**.

| Type      | Capacity    | Description                                                                         |
| --------- | ----------- | ----------------------------------------------------------------------------------- |
| `SOLO`    | 1 member    | Auto-created upon registration. The foundation of ownership.                        |
| `COUPLE`  | 2 members   | **Primary marketed experience.** Intimate sharing, synchronized push notifications. |
| `FRIENDS` | 2-6 members | Cooperative friend squad care, shared rampage challenges.                           |

## 3. Ownership State Machine

```mermaid
stateDiagram-v2
    [*] --> Solo: Registration (Auto-create SOLO group)
    Solo --> Multiplayer: Touch Phones Once / Redeem Single-Use Code (COUPLE or FRIENDS)
    Multiplayer --> Solo: Leave/Dissolve Group (Check Clone Grant)
    Multiplayer --> Multiplayer: Switch Active Group
    Solo --> [*]: Account Deletion
```

## 4. Unified Entity-Relationship Diagram (ERD)

This replaces the old `profiles -> kaijus` direct relationship.

```mermaid
erDiagram
    PROFILES ||--o{ GROUP_MEMBERS : "is member of"
    GROUPS ||--o{ GROUP_MEMBERS : "contains"
    GROUPS ||--o{ KAIJUS : "owns"
    GROUPS ||--o| ACTIVE_GROUP_KAIJUS : "displays active"

    PROFILES {
        uuid id PK
        string username
        timestamp created_at
    }

    GROUPS {
        uuid id PK
        string name
        uuid admin_id FK
        string group_type
        timestamp created_at
    }

    GROUP_MEMBERS {
        uuid group_id PK, FK
        uuid user_id PK, FK
        string role
        timestamp joined_at
    }

    KAIJUS {
        uuid id PK
        uuid group_id FK
        string kaiju_type FK
        string nickname
        int hunger
        int energy
        int happiness
        jsonb extended_stats
        jsonb status_flags
        int age_in_days
        timestamp last_interaction_at
        timestamp created_at
    }
```

## 5. Schema and roles

Use [Architecture/05](../Architecture/05-database-and-auth.md) for table definitions and same-group selection constraints. The creator reference in `groups.admin_id` does not confer exclusive care, invitation or dissolution rights. Both partners have the ADMIN role. FRIENDS members have equal gameplay and invitation rights, up to six members. Each user keeps exactly one permanent SOLO group.

## 6. Auto-Create SOLO Group Trigger

When a user registers, their foundational SOLO group is instantiated immediately.

```sql
CREATE OR REPLACE FUNCTION handle_new_user_solo_group()
RETURNS TRIGGER AS $$
DECLARE
    new_group_id UUID;
BEGIN
    -- Create the SOLO group
    INSERT INTO groups (name, admin_id, group_type)
    VALUES (NEW.username || '''s Solo Group', NEW.id, 'SOLO')
    RETURNING id INTO new_group_id;

    -- Add the user to their new SOLO group
    INSERT INTO group_members (group_id, user_id, role)
    VALUES (new_group_id, NEW.id, 'ADMIN');

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_user_created_solo_group
    AFTER INSERT ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION handle_new_user_solo_group();
```

## 7. Row Level Security (RLS)

> [!IMPORTANT]
> Users can only interact with kaijus that belong to a group they are currently a member of.

Follow the [membership read policies](../Security/01-security-overview.md). Server operations validate every mutation, including adoption, switching, renaming and transfers. Membership never grants unrestricted table writes.
