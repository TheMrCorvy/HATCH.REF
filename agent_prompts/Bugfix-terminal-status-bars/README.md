# Bugfix: Terminal Status Bar Overflow

## Objective

Prevent `SystemHeaderBar` and `SystemFooterBar` from overflowing on the Android
phone viewport used for the PoC. Preserve all three diagnostic fields and
truncate labels that do not fit.

## Governing specification

- [`Documentation/Design/02-terminal-component-library.md`](../../Documentation/Design/02-terminal-component-library.md)

## Ordered execution chain

1. [`01-terminal-status-bars.md`](01-terminal-status-bars.md) — Step 1: Constrain the diagnostic rows.
2. [`01-terminal-status-bars.md`](01-terminal-status-bars.md) — Step 2: Rebuild on Android and complete documentation sync.

> **Entrypoint:** Proceed to [`01-terminal-status-bars.md` — Step 1](01-terminal-status-bars.md#step-1-constrain-the-diagnostic-rows).
