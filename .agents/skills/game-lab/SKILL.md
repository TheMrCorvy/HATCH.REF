---
name: game-lab
description: Reproduce Unix Tamagotchi bugs with isolated Android state and simulated time, check visual changes, profile the game, replay playtests, simulate balance or check documentation drift from any agent harness.
---

# Verify game changes

Use the [game lab reference](../../../Documentation/DevOps/04-game-lab.md)
for commands and MCP fields. The shared terminal interface works without MCP.

- Start with `pnpm docs:check` for spec drift or `pnpm balance --steps "sleep,8h,eat,play"` for offline balance. Both run without Android.
- For device work follow [emulator control](../emulator-control/SKILL.md).
  Keep the startup session. Use `pnpm game install` for an isolated build.
  Use `pnpm game state` and `pnpm game errors` to inspect the running lab.
  Use `pnpm emu` for taps and screenshots. Check foreground before inputs.
- Load a scenario and reproduce the bug. Stat edits, scenarios, playtests
  and visual captures replace temporary state. Capture evidence first.
  Repeat the same steps after the fix. Report JSON and PNG paths.
- Use `pnpm playtest --flow sleep`, `travel` or `tabs` for device checks.
  For visuals run `pnpm visual capture` then `pnpm visual compare --id <id>`.
  Report missing baselines or differences. Never approve baselines for the human.
- For performance compare equally long recordings on the same warmed-up screen.
  Treat emulator timings as diagnostic only.
- On completion or failure run `pnpm game close` for the lab you started.
  Stop only your own emulator session with `pnpm emu stop <session>`
  and close task terminals. Preserve existing emulators and sessions.
