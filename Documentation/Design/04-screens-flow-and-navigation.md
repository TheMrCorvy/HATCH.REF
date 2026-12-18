# Design: 04 Screens Flow and Navigation (Flutter)

This document specifies the screen navigation architecture, dynamic action bar injection, Flame two-layer compositing, and transition effects for the **Unix Tamagotchi** in Flutter.

---

## 1. Screen Flow Diagram

```mermaid
flowchart TD
    AppLaunch([Flutter App Launch]) --> CheckKaijus{Are any kaijus owned?}

    CheckKaijus -->|No: Empty Inventory| StoreScreen["02: Kaiju Store Screen\n(Acquire kaiju with 240 credits)"]
    CheckKaijus -->|Yes: Active Kaiju Selected| RoomScreen["01: Kaiju Room Screen\n(Flame Viewport + Flutter UI overlay)"]

    subgraph BottomNav["Persistent Bottom Nav Bar"]
        NavRoom["[01:ROOM]"]
        NavStore["[02:SHOP]"]
        NavSwitch["[03:SWAP]"]
        NavSettings["[04:CONF]"]
    end

    RoomScreen <--> BottomNav
    StoreScreen <--> BottomNav

    NavRoom --> RoomScreen
    NavStore --> StoreScreen
    NavSwitch --> SwitchScreen["03: Kaiju Switcher Screen\n(Scrollable list of all owned kaijus)"]
    NavSettings --> SettingsScreen["04: Settings Screen\n(Audio, Luminance, Refresh Rate)"]

    subgraph RoomDynamic["Inside Kaiju Room Screen"]
        CompositingLayer["Two-Layer Compositing\n1. Flame GameWidget (Base)\n2. Flutter UI (Overlay)"]
        ActionBar["Dynamic Action Button Bar\n(Iterates over PluginRegistry.getEnabledUserActions)"]
    end

    RoomScreen --> RoomDynamic
```

---

## 2. Dynamic Room Screen Composition

The Kaiju Room screen utilizes a two-layer compositing architecture:

1. **Flame GameWidget Viewport**: A low-resolution render surface where the 1-bit dithered kaiju sprite and scenario exist, processed via a dithering fragment shader.
2. **Flutter UI Overlay**: High-resolution monospace terminal text, hazard stripes, diagnostic labels, and action buttons overlaid on top of or around the viewport.

The UI also dynamically coordinates an **Action Button Bar** which reads all eligible `USER_TRIGGERED` configurations and renders them horizontally in a scrollable bar.

See the [room screen](../../apps/mobile/lib/features/room/view/room_screen.dart) and [button bar](../../apps/mobile/lib/features/room/widgets/action_button_bar.dart). Render the selected companion in `DitheredViewport`. The labels SATUR, ENERGY and JOY correspond to `hunger`, `energy` and `happiness`. Autonomous activities never appear as direct action buttons.

---

## 3. Screen Summaries

- **Kaiju Store Screen (SHOP)**:
    - Displays available Kaijus from the catalog (e.g., Godzilla 120 credits, Cyber Godzilla 120 credits).
    - Purchase is permitted as long as `credits >= item.price`.
- **Kaiju Switcher Screen (SWAP)**:
    - Displays a scrollable `ListView` of all owned Kaijus.
    - Tapping `[ > DEPLOY_TO_ROOM ]` invokes `ref.read(gameStateProvider.notifier).switchActiveKaiju(kaiju.id)` and redirects to the Room Screen.
    - Includes an `[ > EVO_MGR ]` action button to inspect the static Evolution History teaser (`EvoTeaserScreen`) for the specimen.
- **Settings & Customization Screen (CONF)**:
    - Uses a top terminal sub-tab bar (`[ SYS_DIAG ]` / `[ CUSTOMIZE ]`):
        - **`[ SYS_DIAG ]` sub-tab**: Provides immersive hardware controls (`AUDIO_GAIN` + `[ MUTE ]`, `OS_LUMINANCE` controlling the Bayer shader threshold bias, `REFRESH_RATE` displaying a simulated 15/30/60 Hz readout), a `HARDWARE_INFO` diagnostic panel, and a `[ > EVO_MGR // GROWTH_TIMELINE ]` button.
        - **`[ CUSTOMIZE ]` sub-tab**: Provides per-user `PALETTE` customization plugin selection (dynamically updating `AppPalette` and shader uniforms `uColorLight` / `uColorDark`), `BOOT_MESSAGE` configuration, and read-only specimen designation info through Phase 1. Phase 2 adds the [rename dialog](../Customization/03-kaiju-name-customization.md).

## 4. Compact screen layouts

Settings opens on `SYS_DIAG`. A local enum pairs each tab label with its panel.
Settings and the evolution preview share `TerminalStripe` with 8 logical pixels
of horizontal padding and 6 of vertical padding on each side.

Room, shop and roster share the log, stripe and status footer. The shop and roster
use the same highlighted specimen frame for selection and deployment respectively.
The shop catalog and pricing scroll together so acquisition remains reachable on
short screens. Room actions divide the available width equally and scroll below
100 logical pixels per button. Only a matching animation string highlights an action.
Evolution phases and archived values wrap on narrow screens. The chart scales
down as one block to preserve the alignment of its text.
