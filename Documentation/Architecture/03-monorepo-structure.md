# Architecture: 03 Monorepo & Project Structure

This document details the monorepo and directory layout for the **Unix Tamagotchi**, accommodating the **Flutter mobile application**, the **data-driven plugin subsystem**, and the **Supabase backend services**.

---

## Target workspace layout

The Android PoC lives in `apps/mobile`. Backend paths start in Phase 2, iOS in Phase 3 and multiplayer in Phase 4. Future paths below are planning references.

```
tamagotchi/
├── apps/
│   ├── mobile/                           # Primary Flutter Mobile Application
│   │   ├── android/                      # Native Android project (Gradle, Keystore)
│   │   ├── ios/                          # Native iOS project (Xcode, Podfile)
│   │   ├── assets/
│   │   │   ├── manifests/
│   │   │   │   ├── manifests/poc_default_manifest.json # Action effects, scenarios and customizations
│   │   │   │   └── plugin_data/              # Backend-shaped plugin response records
│   │   │   ├── shaders/
│   │   │   └── sprites/
│   │   ├── lib/
│   │   │   ├── main.dart                 # Application entry point & Riverpod Scope
│   │   │   ├── app.dart                  # MaterialApp, themes & routes
│   │   │   │
│   │   │   ├── const/                    # Immutable API routes and restriction identifiers
│   │   │   ├── handlers/                 # Offline API facade; replaceable by Phase 2 client
│   │   │   ├── engines/                  # Plugin, action and scenario orchestration
│   │   │   ├── plugins/                  # Generic contracts and scenario plugin modules
│   │   │   │   ├── plugin_registry.dart  # Central data-driven plugin registry & manifest loader
│   │   │   │   ├── models/               # Data models: PluginBundle, ScenarioConfig, ActionConfig, CustomizationConfig
│   │   │   │   ├── executors/            # Generic interpreters (no hardcoded event classes)
│   │   │   │   │   ├── generic_user_action_executor.dart    # Executes user-tapped actions from JSON rules
│   │   │   │   │   ├── generic_autonomous_evaluator.dart    # Evaluates autonomous work/study/recovery from JSON
│   │   │   │   │   ├── generic_scenario_builder.dart        # Builds Flame scenes dynamically from layer configs
│   │   │   │   │   └── generic_customization_renderer.dart  # Renders furniture, clothing layers & palettes
│   │   │   │   └── minigames/            # Parameterized Flame minigame templates (Phase 5+)
│   │   │   │
│   │   │   ├── features/                 # Screen feature modules
│   │   │   │   ├── room/
│   │   │   │   │   ├── logic/            # Room clock, action selection and scene state
│   │   │   │   │   ├── view/             # Room composition
│   │   │   │   │   └── widgets/          # Viewport and dynamic action controls
│   │   │   │   ├── store/                # Dynamic Kaiju store & credits
│   │   │   │   ├── switch/               # Kaiju switcher & specimen roster
│   │   │   │   └── multiplayer/          # Shared Kaiju care (Couples & Friends) & pairing logic
│   │   │   │
│   │   │   ├── core/                     # Core utilities & design system
│   │   │   │   ├── theme/                # Industrial Terminal Palette & Styling
│   │   │   │   ├── widgets/              # Bracket Buttons, Hazard Stripes
│   │   │   │   ├── sprite_engine/        # Kaiju spritesheet loader & animation engine
│   │   │   │   ├── naming/               # themed Kaiju name generator
│   │   │   │   └── dither_engine/        # Flame Game component & Shaders
│   │   │   │
│   │   │   └── state/                    # Riverpod State Notifiers
│   │   │       ├── kaiju_state_notifier.dart
│   │   │       └── inventory_notifier.dart
│   │   │
│   │   └── pubspec.yaml                  # Flutter dependencies & assets
│   │
│   └── backend/                          # Supabase Edge Functions & Database
│       ├── supabase/
│       │   ├── migrations/               -- PostgreSQL DDL & RLS policies
│       │   ├── functions/                -- Deno Edge Functions
│       │   │   ├── verify-iap/           -- Google Play / StoreKit receipt validation
│       │   │   └── sync-manifest/        -- Capability manifest generator
│       │   └── config.toml               -- Local Supabase CLI configuration
│       └── package.json
│
├── Documentation/                        # Full technical architecture documentation
├── melos.yaml                            # Optional multi-package manager for Dart
└── README.md
```

---

## Flutter dependencies and assets

[apps/mobile/pubspec.yaml](../../apps/mobile/pubspec.yaml) defines the current constraints and registrations. The PoC uses Flutter Riverpod, Flame, Hive and `google_fonts`. It loads `assets/manifests/poc_default_manifest.json` and registers `assets/shaders/bayer_dither.frag` under `flutter.shaders`.

The offline fake backend reads independent JSON records from `assets/plugin_data/`. `lib/handlers/call_fake_backend_handler.dart` returns a backend-shaped response. `PluginEngine` validates and publishes available plugin records through Riverpod; `ActionEngine` evaluates action restrictions; `ScenarioEngine` sequences scenario transitions. Numeric scenario IDs in that public contract map to stable string keys in the existing Hive save so stored PoC data remains compatible. `plugins/city/` and `plugins/main_room/` own their scenario renderers. Authored mobile folders contain a README describing their responsibility.

Add the Supabase client in Phase 2 and `in_app_purchase` in Phase 4. The PoC does not require code generation.

## Starting the mobile app

Run `pnpm start` from the monorepo root (`HATCH_REF`) to launch the Android app on Windows. The command must run from this directory because pnpm needs the root `package.json` before it can invoke the launcher; running it from the parent folder fails before the launcher starts. The [PowerShell launcher](../../scripts/start-mobile.ps1) runs Flutter from `apps/mobile` on the target selected by [android-target.mjs](../../scripts/android-target.mjs). It reuses the first connected Android device after checking boot completion and the package and window services. When a connected device fails the probes, retry for about 30 seconds and report the recovery steps. Leave that device running. With no device connected, the [shared launcher](../../tools/emulator/devices.mjs) cold boots the first configured AVD unless `ANDROID_AVD` selects another by ID. Allow up to 120 seconds for startup. This avoids restoring a frozen Android session and keeps the installed game and its save. See [troubleshooting](../DevOps/03-emulator-control.md#verification-and-troubleshooting).

## Agent access to the Android emulator

The [emulator tools](../../tools/emulator/) run on the agent's host. The root
`pnpm emu` command and the local stdio MCP server share one set of commands,
Zod input schemas and ADB operations. This keeps terminal-only agents and MCP
clients on the same device selection and input rules. The server uses the
official Node MCP SDK. Neither development dependency ships in the APK.

The controller builds the debug APK with Flutter and installs it with ADB,
preserving the offline save. It captures the Android display so the Flutter
interface and the shader output are visible together. The accessibility tree
can help locate controls but cannot describe arbitrary pixels drawn by Flame.
Each workspace needs its own emulator. See the [setup and verification guide](../DevOps/03-emulator-control.md).

On Windows a detached SDK launcher could open a console for QEMU. Closing
that console also shut down the emulator. The agent tools now launch the SDK
through a short-lived, hidden PowerShell process with a hidden console and
redirected logs. The graphical emulator remains visible by default.
The controller checks launcher liveness before assigning a new session.
Agents close only sessions they booted, using the serial and ADB transport ID
returned by startup. Cleanup belongs to the task because an MCP server may
span tasks and each CLI command runs in a separate process.

## Game lab

[Host tools](../../tools/lab/) share the existing stdio server and expose
the same operations through root scripts. The [debug entrypoint](../../apps/mobile/tool/lab/main.dart)
mounts the real widgets with in-memory saves in a separate Android package.
The standard Flutter entrypoint stays independent of the lab. The simulator
uses the same offline transitions on the host. See [operation and limits](../DevOps/04-game-lab.md).
