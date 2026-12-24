---
name: emulator-control
description: Inspect and control Unix Tamagotchi on an Android emulator. Use for live game screenshots, reproducing input issues, and checking Flutter layouts, Flame scenes or shader output.
---

# Inspect the running game

Use the project `emulator` MCP tools when available. Otherwise run `pnpm emu`
from the repository root and open the returned PNG with your image viewer.
See the [tool reference](../../../Documentation/DevOps/03-emulator-control.md)
for setup, arguments and troubleshooting.

Use the [game lab](../game-lab/SKILL.md) for isolated state changes,
repeatable scenarios, regression images, profiling and automated play.
Its separate APK uses `pnpm game install` and `pnpm game launch`.

1. Check `emulator_doctor` or `pnpm emu doctor`. Use `emulator_start` or
   `pnpm emu start` to boot or reuse an emulator. Pass the same `serial`
   (`--serial emulator-5554`, for example) to subsequent calls. If `started`
   is true, keep the returned `session` for cleanup, even if you call start again.
2. For a new build run `app_install` then `app_launch`, or `pnpm emu install`
   then `pnpm emu launch`. For a live bug report capture the current state
   before restarting or rebuilding.
3. Inspect `emulator_screenshot` or `pnpm emu screenshot`. Expect SHOP on a
   fresh save and ROOM with an owned kaiju. Use the bottom ROOM, SHOP, SWAP
   and CONF tabs. Read the current image or `emulator_ui` bounds before tapping.
   Use original PNG pixels or percentage strings if the viewer scales the image.
4. Use `emulator_tap` or `emulator_swipe` with `capture: true` (CLI
   `--capture`). Inspect another frame after transitions. Verify sprites,
   dithering and clipping visually. Accessibility XML can omit painted content.
   Avoid spending credits, resetting settings or saving edits during exploration.
5. For a requested fix, repeat the same interaction on the updated build.
   Report the observed result, relevant screenshots and any checks blocked by
   missing tools. Use CLI screenshots for durable local evidence.
6. Before finishing, including after an error or cancellation, automatically
   call `emulator_stop` with that original `session` or run `pnpm emu stop <session>`.
   Check for `stopped` or `alreadyStopped` and close any task terminals you opened.
   Leave reused emulators (`started: false`) and user terminals open. If the
   connection changed, report it and leave the replacement alone.
