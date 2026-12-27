# Game lab for terminal and MCP clients

Use the commands below from the monorepo root. Any harness with local process
access can use them. The existing [emulator server](03-emulator-control.md)
also exports these operations over stdio. Its command is
`node tools/emulator/server.mjs`. Restart the client to refresh the tool list.
No client extension, account, global MCP installation or network listener is
required. Run one device operation at a time on a dedicated test emulator.

## First run

Install the [project toolchain](01-github-actions-ci-cd.md). Android work
needs an SDK and a local AVD on the agent's host. The simulator only needs
the Flutter and Node toolchains. The documentation check needs Node and pnpm.

```sh
pnpm install --frozen-lockfile
pnpm quality:prepare
pnpm docs:check
pnpm balance --scenario fresh --steps "buy:item_pipscale,sleep,8h,eat,play"
pnpm emu doctor
pnpm emu start --headless
pnpm game install
pnpm game scenario sleeping-kaiju
pnpm game time advance 30s
pnpm game state
pnpm emu screenshot
pnpm playtest --flow travel
pnpm game close
```

If start returned `started: true`, **always** run `pnpm emu stop <session>` with
its original session at task end, even on failure. Leave reused emulators
open. Close only lab processes and terminals you started. Use the returned
`--serial emulator-N` (MCP `serial`) on device operations when working with
multiple emulators. An interactive emulator can be started without `--headless`.

## Interfaces

Append `--help` to a command group for arguments. Use
`node tools/lab/cli.mjs game state` for JSON without package-manager messages.
The CLI exits nonzero on command errors or failed checks. MCP returns the same
JSON in text content and PNGs as native images. Inspect `passed` and the
reported paths. Reports are local to the running host under
`artifacts/lab/`. Each group tracks its latest result. Pass IDs or names
explicitly when other agents share that directory.

| Root command             | MCP tool               | Arguments                                                                    |
| ------------------------ | ---------------------- | ---------------------------------------------------------------------------- |
| `pnpm game install`      | `game_install`         | Build, reinstall and launch the lab                                          |
| `pnpm game launch`       | `game_launch`          | Bring the installed lab forward                                              |
| `pnpm game close`        | `game_close`           | Stop the lab and discard its session                                         |
| `pnpm game state`        | `game_get_state`       | Inspect save, tab, lifecycle, enabled button centers, preferences and time   |
| `pnpm game errors`       | `game_get_errors`      | Last 20 captured errors since loading a fixture                              |
| `pnpm game logs`         | `game_logs`            | Last 100 Android log lines for the running lab PID                           |
| `pnpm game plugins`      | `game_inspect_plugins` | Resolved actions, palette IDs, scenarios, greetings, catalog and sleep rules |
| `pnpm game scenario`     | `game_load_scenario`   | `name` and optional `--palette` ID                                           |
| `pnpm game reset`        | `game_reset`           | Fresh in-memory shop                                                         |
| `pnpm game stats`        | `game_set_stats`       | One or more of `--hunger`, `--energy`, `--happiness` from 0 to 100           |
| `pnpm game credits`      | `game_set_credits`     | Integer `amount` from 0 to 1000000                                           |
| `pnpm game time set`     | `game_set_time`        | `time` as HH:MM on the room clock                                            |
| `pnpm game time advance` | `game_advance_time`    | `duration` like 30s, 5m, 8h or 7d, optional `--resume`                       |
| `pnpm visual capture`    | `visual_capture`       | Optional `--scene` and `--palette`                                           |
| `pnpm visual compare`    | `visual_compare`       | Optional `--id` and `--against` capture IDs                                  |
| `pnpm visual report`     | `visual_report`        | Optional `--id`                                                              |
| `pnpm perf record`       | `perf_record`          | `--name` defaults to sample, `--seconds` defaults to 5                       |
| `pnpm perf compare`      | `perf_compare`         | Recording names `before after`                                               |
| `pnpm perf report`       | `perf_report`          | Optional `--name`                                                            |
| `pnpm playtest`          | `playtest_run`         | `--flow sleep`, `travel` or `tabs`                                           |
| `pnpm balance`           | `balance_simulate`     | Optional `--scenario`, `--credits`, `--steps`, `--repeat`                    |
| `pnpm docs:check`        | `docs_check`           | No arguments                                                                 |

MCP uses the same field names without dashes. Booleans and integers use JSON
types. For example, `game_set_stats` accepts `{"energy":0}`.

## State and time

[Lab code](../../apps/mobile/tool/lab/) is a separate Flutter debug entrypoint.
The debug APK has a distinct application ID ending in `.lab` and label
**Tamagotchi Lab**. Installation checks the Gradle output ID before ADB
installation. The normal entrypoint imports no lab code. The lab never opens
Hive. It overrides the clock, validated plugin snapshot and in-memory storage
in Riverpod. The local controller sends fixed commands via Android
`run-as` and process-specific private cache files. This requires a debuggable
installation on the primary emulator user. No application permissions are added.

The lab starts in `room` at noon UTC with Kai. The other fixtures are `fresh`,
`insufficient-credits`, `sleeping-kaiju`, `city` and `roster`. Loading a fixture
replaces the temporary state. Credit and meter edits simulate reloading the
save, which clears transient poses, reapplies hydration rules and resets tab
selection. Make edits in the foreground after travel completes.

Game time stays fixed until advanced. Real animation and travel timers still
run. Setting room time changes only the displayed offset. Advancing up to
366 days applies normal offline hydration, including decay and complete sleep
intervals. Use `--resume` to keep the live roster, settle sleep and decay, and preserve
the tab and live animations. To test actual backgrounding, send `pnpm emu key HOME`, advance
with `--resume`, then `pnpm game launch` and inspect state. Android may suspend
or kill a background process. A timeout can mean a request already ran.
Inspect state before retrying. Process death discards all lab state.

## Visual review

```sh
pnpm visual capture --scene night --palette palette_amber_monitor
pnpm visual compare
pnpm visual report
```

Capture replaces the fixture. Choose `day` (default), `night`, `city`, `sleep`,
`shop`, `swap` or `conf`. Run each combination on the desired AVD. The lab
holds frame timestamps steady during loading, advances 400 ms and captures
the Flutter surface at device pixel ratio using
[RenderRepaintBoundary](https://api.flutter.dev/flutter/rendering/RenderRepaintBoundary/toImage.html).
The lab disables network fonts and uses the [offline fallback](../Design/01-design-system-and-theming.md).
Use `pnpm emu screenshot` on the regular app for downloaded VT323 or OS chrome.
Keep emulator image, scale, font settings and renderer consistent.

[PNGJS 7.0.0](https://github.com/pngjs/pngjs) is a host development dependency.
Comparison checks every RGBA pixel against a scene, palette and resolution
specific PNG under `tools/lab/baselines/`. Review the HTML comparison, hot
pink changed pixels and JSON count. A missing baseline fails comparison.
Only a human should run `pnpm visual approve <capture-id>` in an interactive
terminal after reviewing the exact image. Commit approved PNGs to share them.
No automatic or MCP approval exists. For a temporary before/after review
use `pnpm visual compare --id <after-id> --against <before-id>` (MCP
`against`). This reports `temporary-capture` and never approves either PNG.

## Performance and repeatable play

Warm up the animated room. Use `pnpm perf record --name before --seconds 10`,
repeat under the same conditions with a different name and run
`pnpm perf compare before after`. A name reuses its local file. Samples last
1–60 seconds. Comparisons report after minus before and check the OS build,
display size, refresh rate, duration, scene and tab. Recordings use
[Flutter frame timings](https://api.flutter.dev/flutter/scheduler/SchedulerBinding/addTimingsCallback.html)
for observed FPS, build, raster and total p95 latency. Over-budget frames
exceed one refresh interval in either build or raster. They estimate jank.
The sample cannot confirm individual display drops. Process CPU uses Android user and
system ticks as percent of one core. RSS and its change are bytes. A single
increase does not establish a leak. These debug emulator samples support
triage. Verify release performance on [physical hardware in profile mode](https://docs.flutter.dev/perf/ui-performance).

[Playtests](../../tools/lab/flows.json) replace lab state, locate enabled
buttons from the widget tree, check Android focus before ADB taps and poll
actual state after each step. Sleep tests zero Energy, automatic wake in the room and eight hours of awake decay.
Travel exercises Eat, Play and Sleep. Tabs checks navigation and selection.
Inspect the JSON history, failed step and final screen when available.
The expected values are independent of the implementation.

## Host checks

Quote the step list to keep it a single shell argument. The host sends the
validated plan as unpadded Base64URL. Dart normalizes padding before decoding
so plans of any supported length can run. The simulator runs the bundled Flutter asset loader and real
adoption, care, effect and hydration functions. The default steps are
`sleep,8h,eat,play`. Use comma-separated plugin IDs, `buy:<catalog-item-id>`
or offline waits. Repeat 1–366 times with a maximum of 2000 total steps.
These bounds keep a single agent request finite. Each wait simulates a
restart. Travel completes immediately and only explicit waits advance time.
Each report includes the timeline of active meters, balances, selection,
purchases and refusals. Future growth and currency systems remain outside
the [offline scope](../Features/04-poc-scope-and-future-roadmap.md).

The documentation check validates simple relative file links in Documentation
outside fenced examples, lab CLI and MCP coverage here, and the structured
[core action specifications](../Features/01-core-kaiju-actions.md) against
bundled targets, numeric deltas, Play minimum and Eat/Play durations.
It skips URL availability, anchors, prose-only rules and future phases.
The host tests run in `pnpm quality` without an emulator.
