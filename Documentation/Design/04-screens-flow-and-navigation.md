# Screens and navigation

The [app](../../apps/mobile/lib/app.dart) opens Shop for an empty roster and Room for returning owners. The [terminal shell](../../apps/mobile/lib/features/shared/terminal_shell.dart) shows one navbar and one PID on each screen, in the Room header or otherwise in the footer. See [components](02-terminal-component-library.md) and [wireframes](05-1bit-terminal-wireframes.md).

| Screen          | Credit bar | Log | Main interaction                                           |
| --------------- | ---------- | --- | ---------------------------------------------------------- |
| ROOM            | Yes        | Yes | Care for the active kaiju or visit the shop when empty     |
| SHOP            | Yes        | Yes | Inspect a kaiju, tap its price and confirm                 |
| SWAP            | No         | Yes | Deploy an owned kaiju or view its growth                   |
| CONF (Settings) | No         | No  | Change controls or customize the display                   |
| Growth          | No         | No  | Inspect the chosen kaiju and return to the originating tab |

## Room

[RoomScreen](../../apps/mobile/lib/features/room/view/room_screen.dart) shows energy, fullness and joy from `energy`, `hunger` and `happiness`. It renders either the city skyline or an overhead `main_room` with a bed, desk and separate chair. A hinged door appears in the bottom wall only during travel. On tall screens the shared city sky fills the space above the windowless room. The Flame stage sits at the bottom of the protected frame. A compact layout scrolls the room content below 250 logical pixels of available height. Eat and Play are city actions; Sleep is a room action. All remain visible in both scenarios. Selecting one from the other scenario makes the kaiju walk offstage, fades to black during the scenario swap, and fades the destination back in. On return, the kaiju enters from below, clears the door and curls up on the bed after the door closes. Eat and Play leave the kaiju in the city.

[DynamicActionButtonBar](../../apps/mobile/lib/features/room/widgets/action_button_bar.dart) renders eligible user actions from the registry. Each button shows an icon inside the brackets to the left of its label. The [room action provider](../../apps/mobile/lib/features/room/logic/room_actions.dart) disables unavailable actions according to the [care rules](../Features/01-core-kaiju-actions.md). Space is distributed around the buttons. Their width limit is an equal share of the row with a floor of 92 logical pixels for that limit. The row scrolls horizontally if its controls exceed the available space. A matching animation sequence highlights the running action while enabled. A full recovery meter disables its button immediately. Sleep also stays disabled throughout entry and rest. At full Energy the kaiju gets up in the room and Sleep remains disabled until Energy drops. Autonomous activities have no direct button.

During city Eat or Play, accept the next enabled action immediately. Switching tabs stops the transient animation and leaves the meters and log intact. Keep navigation available during travel, with the care buttons locked until arrival.

## Shop and Swap

The [shop](../Features/02-kaiju-store-and-credits.md) has no preselected item or fixed purchase button. A card reveals details inline and its price opens confirmation for the tapped item. A successful purchase returns to Room. The [roster](../Features/03-kaiju-inventory-and-switching.md) keeps the selected kaiju deployed until a player chooses Deploy on another card. Shop and Swap show a static, palette-aware portrait from the same procedural art beside each name. The text can wrap and the price remains a separate tap target. Both lists scroll within the shared corner frame.

## Settings

One scroll view contains Controls, Game info and Customize. Plus and minus adjust button sound and Room time. The clock shows 24-hour time and its position on a 0–100 scale. Game info lists version, graphics, theme and offline play mode. View growth opens the current kaiju when one exists. Customize offers themes, welcome messages, a read-only kaiju name and a settings reset. See [offline preferences](../Customization/01-customization-overview.md#offline-preferences).

## Growth

[EvoTeaserScreen](../../apps/mobile/lib/features/evolution/view/evo_teaser_screen.dart) uses the kaiju passed by the roster card or Settings. The app previously lost this selection by looking up the active kaiju again. The preview displays the chosen name, catalog type, current stage and actual fullness, energy and joy. Five equal-width, equal-height cells follow AgePhase order and invert the selected phase. Each label scales within its own cell.

[JoyChart](../../apps/mobile/lib/features/evolution/view/joy_chart.dart) shows an explicitly labeled example week. Seven columns use the same baseline and percentage scale, each with a numeric value, day and accessibility label. The chart replaces font-dependent ASCII spacing. No history is collected and growth stays static through Phase 2 per [Features/05](../Features/05-kaiju-lifecycle-and-aging.md). Back and Android system back return to the source tab. Selecting a navigation tab closes the preview.
