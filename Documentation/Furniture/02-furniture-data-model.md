# Furniture: 02 Data Model & Ownership

## 1. Relational Schema (PostgreSQL)

To support the data-driven plugin architecture and the multiplayer 'group of 1' ownership model in the Supabase backend, furniture catalog definitions live in `customization_plugins` (`category = 'FURNITURE'`), separated from instantiated player inventory (`furniture_instances`).

```sql
-- Catalog Definitions are managed via public.customization_plugins (category = 'FURNITURE')
-- See Architecture/05-database-and-auth.md for the full customization_plugins DDL.

-- Purchased & Placed Furniture Inventory
CREATE TABLE public.furniture_instances (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    catalog_item_id TEXT NOT NULL REFERENCES public.customization_plugins(id),
    purchased_by_user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    placed_in_group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    position_slot INT CHECK (position_slot BETWEEN 1 AND 12),
    UNIQUE (placed_in_group_id, position_slot),
    purchased_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexing for fast lookups in habitats
CREATE INDEX idx_furniture_group_id ON public.furniture_instances(placed_in_group_id);
```

## 2. Ownership & Dissolution Rules

The Unix Tamagotchi ecosystem groups kaijus, but limits true asset ownership to individuals.

> [!IMPORTANT]
> A user's `purchased_by_user_id` **never changes**. This ensures no loss of virtual property when relationships/groups change.

*   **Group Sharing:** All members (`SOLO`, `COUPLE`, `FRIENDS`) in a group can see the furniture in their shared habitat. Only placed items (non-null slot) count toward the 12-unit limit or provide effects. Any kaiju belonging to the group receives the passive stat modifiers and action unlocks (e.g., `itm_desk` unlocking `destruction_study`).
*   **Dissolution Protocol:** If a group is dissolved (e.g., a COUPLE breaks up):
    *   The backend triggers a re-assignment query.
    *   Move only instances from the closing group to each purchaser’s SOLO inventory and set `position_slot = NULL` before deleting the group.
    *   Preserve the existing SOLO layout. Returned items grant no benefits until placed again.

## 3. Dart Data Models

Using Freezed for immutable local data models in `lib/models/furniture_model.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'furniture_model.freezed.dart';
part 'furniture_model.g.dart';

@freezed
class FurnitureItem with _$FurnitureItem {
  const factory FurnitureItem({
    required String id,
    @JsonKey(name: 'catalog_item_id') required String catalogItemId,
    @JsonKey(name: 'purchased_by_user_id') required String purchasedByUserId,
    @JsonKey(name: 'placed_in_group_id') required String placedInGroupId,
    @JsonKey(name: 'position_slot') int? positionSlot,
    @JsonKey(name: 'purchased_at') required DateTime purchasedAt,
  }) = _FurnitureItem;

  factory FurnitureItem.fromJson(Map<String, dynamic> json) => _$FurnitureItemFromJson(json);
}
```

## 4. State Management (Riverpod)

The Riverpod layer monitors the active group ID and fetches the respective furniture subset. 

```dart
// lib/providers/furniture_provider.dart

final activeGroupFurnitureProvider = FutureProvider<List<FurnitureItem>>((ref) async {
  final currentGroupId = ref.watch(currentGroupIdProvider);
  final repository = ref.read(furnitureRepositoryProvider);
  
  if (currentGroupId == null) return [];
  
  return await repository.fetchFurnitureForGroup(currentGroupId);
});
```
