# Android emulator control for agents

The same server exposes the [game lab](04-game-lab.md). Use its separate
debug installation for editable state, playtests and visual comparisons.
Emulator gestures and screenshots target the foreground app. `app_launch`
and `app_logs` target the regular game, while `game_launch` and `game_logs`
target the lab.

## Setup

Open the monorepo root on a Windows, Linux or macOS host with the
[project toolchain](01-github-actions-ci-cd.md), Android SDK Platform Tools,
Android Emulator and an Android virtual device (AVD). Install the SDK components
and create the AVD in Android Studio if missing. A remote workspace needs its
own SDK, AVD and virtualization support. There is no network service to connect
to a developer's computer.

```sh
pnpm install --frozen-lockfile
pnpm emu doctor
pnpm emu start
pnpm emu install
pnpm emu launch
pnpm emu screenshot
# Only if start returned started=true, use its session value here.
pnpm emu stop emulator-5554:12
```

The controller finds SDK executables using `ANDROID_HOME`, `ANDROID_SDK_ROOT`,
`sdk.dir` in the mobile project's Android local properties, standard user SDK
directories, then PATH. Flutter must be on PATH. The doctor report lists each
check separately. An empty connected list is expected before first boot.

## MCP clients

Open the root as a trusted workspace, approve the project server if prompted,
and reload the client after installing dependencies. The shared server name
is `emulator`. It runs `node tools/emulator/server.mjs` using stdio. Other
clients can use that command with the repository root as working directory,
or an absolute path to the script. No global MCP package is required.

| Client                                                                 | Repository configuration  |
| ---------------------------------------------------------------------- | ------------------------- |
| [Codex CLI](https://developers.openai.com/codex/mcp/)                  | `.codex/config.toml`      |
| [Claude Code](https://code.claude.com/docs/en/mcp)                     | `.mcp.json`               |
| [Antigravity](https://antigravity.google/docs/mcp/)                    | `.agents/mcp_config.json` |
| [Devin CLI](https://docs.devin.ai/cli/extensibility/mcp/configuration) | `.devin/mcp_config.json`  |

Check the active session for `emulator_devices`. Some client versions or
managed workspaces may skip project servers or start them in another directory.
Use the terminal commands below if tools are unavailable or the client's
timeout is shorter than a cold build. Agents without image support can read
the UI hierarchy but need a vision-capable client for visual review.

## Command reference

Run `pnpm emu help` to list commands. The CLI prints JSON results and exits
nonzero on command errors. Use `node tools/emulator/cli.mjs` directly when
parsing stdout without package manager messages.

| pnpm emu arguments   | MCP tool              | Result                                                  |
| -------------------- | --------------------- | ------------------------------------------------------- |
| `doctor`             | `emulator_doctor`     | SDK, Flutter and device diagnostics                     |
| `devices`            | `emulator_devices`    | AVD names and connected emulator serials                |
| `start`              | `emulator_start`      | Boot or reuse an emulator and wait for Android          |
| `stop session`       | `emulator_stop`       | Shut down the matching emulator and wait for disconnect |
| `install`            | `app_install`         | Build a debug APK and reinstall with `adb install -r`   |
| `launch`             | `app_launch`          | Open the installed game's MainActivity                  |
| `screenshot`         | `emulator_screenshot` | PNG, width, height and serial                           |
| `tap x y`            | `emulator_tap`        | Tap a point                                             |
| `swipe x y x2 y2 ms` | `emulator_swipe`      | Drag between points                                     |
| `hold x y ms`        | `emulator_long_press` | Hold a point                                            |
| `type "Hello world"` | `emulator_type`       | Send `text` to the focused field                        |
| `key BACK`           | `emulator_key`        | Send `key` to Android                                   |
| `ui`                 | `emulator_ui`         | Accessibility XML with screen bounds                    |
| `logs`               | `app_logs`            | Up to 100 recent log lines for the running game PID     |

Use `--serial emulator-5554` (MCP `serial`) to pin a connected emulator.
Only local `emulator-N` targets are considered. With no serial, `ANDROID_AVD`
filters by name. Multiple matches need explicit selection. With no match,
`start` boots the requested AVD or the first configured AVD. Use
`start --avd NAME` (MCP `avd`) for a one-time selection and use the returned
serial thereafter. `--headless` (MCP `headless: true`) boots without a window
or sound and is automatic on Linux without a display. It applies to new boots.

On Windows the launcher hides the terminal automatically. Keep the original
`session` from a `started: true` result. It combines the emulator serial and
ADB transport ID. A reused emulator returns `started: false` without a session.
At task completion or on failure, agents must call `emulator_stop` with the
original session or run `pnpm emu stop <session>`, then close their task
terminals. Stop requests an emulator shutdown through ADB and waits up to
30 seconds for disconnection. It accepts an already stopped emulator and
refuses a changed connection. Never substitute a different session.

Coordinates are zero-based pixels from the upper left or percentages such as
`"50%"` of the current display. Duration is 1–10000 ms. Text accepts 1–256
ASCII letters, digits, spaces and `.,!?@_+-`. Supported keys are BACK, HOME,
ENTER, DEL, TAB, DPAD_UP, DPAD_DOWN, DPAD_LEFT, DPAD_RIGHT and DPAD_CENTER.
Inputs operate on the visible emulator screen. Check the foreground before acting.

For launch or input commands, add `--capture` (MCP `capture: true`) to request
a frame after 500 ms. A `captureError` means the action already ran. Request a
fresh screenshot before repeating it. CLI PNGs have unique paths in the ignored
`artifacts/emulator/` directory. MCP returns image content directly.

## Verification and troubleshooting

Follow the [shared skill](../../.agents/skills/emulator-control/SKILL.md).
Check a screenshot, tap a shop card away from its price and verify details
appear. Open CONF and swipe up to reveal Edit message. Exercise text entry
and dismiss without saving. Check game logs for errors. Device checks are
separate from `pnpm quality` so CI can run without an emulator.

A frozen API 37 Quick Boot session left the game on the Flutter logo. Android reported `sys.boot_completed=1` while the system server stalled and package commands timed out. The regular launcher and emulator tools now start new AVDs with `-no-snapshot-load`. This skips saved RAM and preserves installed apps and user data. Allow extra time on the first launch. Before launching Flutter, verify that `cmd package path android` and `wm size` respond. Each ADB probe has a four-second timeout. If an already running emulator is unresponsive, close it and run `pnpm start` again. No wipe or uninstall is required.

If Android does not boot within 120 seconds, inspect
`artifacts/emulator/startup.log`, Windows `artifacts/emulator/startup-error.log`
and the host's virtualization support.
Startup checks that the SDK launcher is still running before claiming a new
session. On timeout it requests shutdown if it can identify the new connection.
If a session ends its child processes, start the AVD from Android Studio
and use its serial. If a build or install fails, resolve the reported SDK,
Gradle or signing issue. Uninstalling the app would erase the offline save.
