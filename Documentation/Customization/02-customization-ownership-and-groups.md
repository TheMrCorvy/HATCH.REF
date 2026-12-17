# Customization ownership and group visibility

## 1. What each player sees

| Data                            | Owner and storage                                                                            | On departure or dissolution                                                                              |
| ------------------------------- | -------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| Palette and boot message        | Personal settings, keyed by user and group in connected play                                 | Preserve existing SOLO preferences. Retire only the departing user’s settings for the closed membership. |
| Nickname                        | Shared `kaijus.nickname`                                                                     | Each clone retains its name.                                                                             |
| Placed furniture                | Purchaser owns the instance. The group sees the layout and shares its benefits.              | Return the instance to its purchaser’s SOLO inventory with a null slot.                                  |
| Clothing, accessories and skins | The purchaser owns the entitlement. The equipped appearance is visible to all group members. | Return the entitlement to the owner without duplicating it across clones.                                |

Apply [Ownership/02](../Ownership/02-group-dissolution-and-cloning.md) before deleting group rows. Preserve unrelated groups. Personal display settings never change another member’s terminal. The group greeting can accompany the player’s own boot message.

## 2. Connected preferences

Use the [plugin catalog](../Architecture/05-database-and-auth.md) for preset definitions. Validate the selected category against the referenced plugin. Allow only the authenticated owner to read or change a preference within a current membership.

```sql
CREATE TABLE public.user_customizations (
    user_id UUID NOT NULL,
    group_id UUID NOT NULL,
    customization_type TEXT NOT NULL CHECK (customization_type IN ('PALETTE', 'BOOT_MESSAGE')),
    preset_id TEXT REFERENCES public.customization_plugins(id),
    custom_params JSONB,
    set_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, group_id, customization_type),
    FOREIGN KEY (group_id, user_id) REFERENCES public.group_members(group_id, user_id) ON DELETE CASCADE
);
```

## 3. Flutter rendering

Milestone 1.1 uses immutable Dart models, `copyWith` and manual JSON serialization in Hive. `SettingsNotifier` owns the local palette and boot message. `GenericCustomizationRenderer` resolves the selected palette and falls back to Classic Khaki. Riverpod passes the resulting `AppPalette` to the theme and the shader’s `uColorLight` and `uColorDark` uniforms.

In connected play, reload the signed-in user’s preferences when switching groups. Render shared items from the group’s layout and equipment separately from personal settings.
