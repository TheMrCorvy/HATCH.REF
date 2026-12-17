# Ownership: 02 Group Dissolution & Kaiju Cloning

## 1. Dissolution Overview

Any member can leave without a vote. If at least two members remain, the group continues with its original Kaijus. Only the departing member is eligible for clones and receives their own items. If a two-person group loses either member, close it and evaluate **both** players for SOLO clones. Snapshot membership before removal.

A voluntary request to close the whole group follows a separate vote. Any member may initiate it. Count the initiator’s approval once. COUPLE needs both approvals. FRIENDS needs a strict majority, `floor(n / 2) + 1`.

| Members   | 2   | 3   | 4   | 5   | 6   |
| --------- | --- | --- | --- | --- | --- |
| Approvals | 2   | 2   | 3   | 3   | 4   |

Record one response per member in `dissolution_votes`. Only approvals count toward `votes_cast`. An unresolved request expires after 48 hours. Verify membership and quorum under lock before applying a decision. A changed electorate requires a fresh vote.

## 2. Kaiju Cloning Protocol

Upon group dissolution, **each eligible member receives a clone of every shared Kaiju**, placed into their personal `SOLO` group.

### One grant per player and group

The first departure that awards clones consumes the player’s grant for that group. If the player later rejoins the same group, leaving again grants **no additional clones**, even if the roster changed. Apply the same check during closure. Personal assets still return to their owner. Leaving an empty group awards no clones.

Record the grant in the same transaction as the full batch of clones. The record must survive membership removal and rejoining. A duplicate key skips the entire batch for that player.

```sql
CREATE TABLE public.group_clone_grants (
    group_id UUID NOT NULL, -- historical identifier retained after closure
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (group_id, user_id)
);
ALTER TABLE public.group_clone_grants ENABLE ROW LEVEL SECURITY;
-- Only the server reconciliation operation can write grants.
```

### Clone Properties

- **Retained**: Kaiju type, nickname, current stats (hunger, energy, happiness), extended stats, status flags, age, `age_updated_at` and sprite references. Recompute benefits from the receiving room’s placed items.
- **New**: The clone receives a NEW unique `UUID` and a new `last_interaction_at` timestamp.

## 3. Asset Reconciliation

> [!NOTE]
> Items and customizations are bound to the original purchaser to prevent duplication exploits.

- **Furniture**: Returns to the user who purchased it (`furniture_instances.purchased_by_user_id`). It is placed back in their `SOLO` group's room inventory.
- **Customizations**: Personal preferences stay with the user. Return shared clothing and skins to their owners. Cloned nicknames persist. Preserve each SOLO room’s existing settings and occupied slots.

## 4. Dissolution Sequence

```mermaid
sequenceDiagram
    participant MemberA
    participant API
    participant MemberB
    participant DB as Database function
    participant Member_Solo_X

    MemberA->>API: POST /groups/{groupId}/dissolution-request
    API->>API: INSERT dissolution_requests (votes_required=2, votes_cast=1)
    API-->>MemberB: Push notification — dissolution requested
    MemberB->>API: POST /dissolution-requests/{requestId}/vote { accepted: true }
    API->>API: votes_cast=2 ≥ votes_required=2 → status=ACCEPTED
    API->>DB: dissolve_group_and_clone_kaijus(group_id)
    DB->>Member_Solo_X: Insert cloned kaijus (New UUIDs) for each eligible member
    DB->>Member_Solo_X: Transfer purchased furniture/customizations
    DB->>API: DELETE groups CASCADE
    API-->>MemberA: Dissolution Complete
    API-->>MemberB: Dissolution Complete
```

## 5. Transaction boundary

Only the server calls `dissolve_group_and_clone_kaijus()`. The same reconciliation steps apply to a single departure with a smaller recipient set.

1. Lock the group, membership and affected roster. Verify the authorized vote or departure, snapshot recipients and settle pending progress once.
2. Resolve all destination SOLO groups. Abort the whole transaction if any destination is missing. Check `group_clone_grants` and clone each shared Kaiju once per eligible recipient. Keep existing SOLO selections and establish a selection for newly populated rooms.
3. Move only the recipients’ items from the affected group. Clear furniture slots. Never duplicate credits, purchases, cosmetics or pending rewards.
4. For a continuing group, remove only the departing membership and clear a departing creator reference. For a closing group, delete the group and original shared rows only after every transfer succeeds. A retry must never duplicate clones.
5. Notify clients after commit.

## 6. Edge Cases

- **Kicked Members**: If removal is supported in a future release and a member is involuntarily removed from a group, the _exact same cloning rules apply_. Prior grants still count.
