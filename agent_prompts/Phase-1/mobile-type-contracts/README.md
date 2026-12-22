# Mobile type contracts before Milestone 1.2

**Implemented for the Android 1.1 PoC.** Run `pnpm quality` from the repository root.
Make invalid calls fail analysis, validate content before play and test what
each accepted or rejected command actually changes. The first regression to
capture is feeding the wrong companion after a switch.

This workstream prepares the offline app. Keep 1.1 care behavior throughout.
The [Phase 1 index](../README.md) owns the later exhaustion rollout. Record
Phase 2 prerequisites without adding network, schema or backend code.

## Governing specifications

- [Mobile type contracts](../../../Documentation/Architecture/08-mobile-type-contracts.md),
  [offline state](../../../Documentation/Architecture/06-offline-first-and-state.md),
  [engineering principles](../../../Documentation/Architecture/07-engineering-principles.md)
  and [release scope](../../../Documentation/Features/04-poc-scope-and-future-roadmap.md).
- [Care](../../../Documentation/Features/01-core-kaiju-actions.md),
  [store](../../../Documentation/Features/02-kaiju-store-and-credits.md),
  [switching](../../../Documentation/Features/03-kaiju-inventory-and-switching.md),
  [balance](../../../Documentation/GameDesign/02-balance-curves-and-math.md)
  and [preferences](../../../Documentation/Customization/01-customization-overview.md).
- [Plugin records](../../../Documentation/Plugins/01-plugin-architecture-overview.md),
  [actions](../../../Documentation/Plugins/02-user-triggered-actions.md),
  [scenarios](../../../Documentation/Plugins/04-scenarios-and-environments.md),
  [travel](../../../Documentation/Design/03-kaiju-dithered-sprite-engine.md#overhead-room-and-travel)
  and [verification](../../../Documentation/DevOps/01-github-actions-ci-cd.md#4-mobile-contract-checks).
- For the Phase 2 handoff, compare [remote publication](../../../Documentation/Plugins/05-backend-control-and-schemas.md)
  and [OpenAPI](../../../Documentation/Contracts/01-openapi-spec.yaml).

## Ordered execution chain

1. [Capture the baseline, then type the commands and bind travel to its owner](01-offline-commands.md#step-1-capture-the-baseline).
2. [Validate both plugin inputs and protect save compatibility](02-data-boundaries.md#step-1-decode-supported-fields).
3. [Check signatures, replay behavior and verify documentation](03-verification.md#step-1-check-real-signatures).

Use paths relative to `apps/mobile/` unless stated otherwise. Keep each
migration small enough to run its tests before continuing. Update callers
and tests in the same change as the public signature. Avoid parallel legacy
entry points that still accept arbitrary prices, configs or IDs.

> **NEXT STEP** — [01-offline-commands.md, Step 1](01-offline-commands.md#step-1-capture-the-baseline).
