# Root Mobile Startup Bugfix

This bugfix makes the monorepo root `pnpm start` command launch the Android app even when no emulator is already running.

## Governing specifications

- [`Documentation/Architecture/03-monorepo-structure.md`](../../Documentation/Architecture/03-monorepo-structure.md) — Flutter project location and root startup behavior.
- [`Documentation/Features/04-poc-scope-and-future-roadmap.md`](../../Documentation/Features/04-poc-scope-and-future-roadmap.md) — Android-only PoC platform boundary.

## Ordered execution chain

1. **[`01-root-startup.md`](01-root-startup.md)** → Start at **[Step 1: Automate Android Startup](01-root-startup.md#step-1-automate-android-startup)**.

> **ENTRYPOINT FOR AGENT**: Begin at Implementation File 1, Step 1, and follow each handoff through the final verification and documentation sync step.
