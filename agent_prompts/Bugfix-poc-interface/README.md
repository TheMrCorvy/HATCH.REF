# PoC interface improvements

Address the eight phone captures in `../PoC-improvements/` in the offline Android app.
Keep the current catalog, credit rules and static growth preview. Include the
follow-up changes to action icons, activity log, empty meters, PID placement,
one-page settings, a running room clock, day and night lighting, persistent
sleep, timed Energy recovery and wake-up animations. Keep room behavior in
focused modules.

## Governing specifications

- [Room modules](../../Documentation/Architecture/03-monorepo-structure.md), [care rules](../../Documentation/Features/01-core-kaiju-actions.md), [game loop](../../Documentation/GameDesign/01-game-design-document.md) and [balance](../../Documentation/GameDesign/02-balance-curves-and-math.md)
- [Action plugins](../../Documentation/Plugins/02-user-triggered-actions.md), [room scenario](../../Documentation/Plugins/04-scenarios-and-environments.md) and [schema examples](../../Documentation/Plugins/05-backend-control-and-schemas.md)
- [Engineering](../../Documentation/Architecture/07-engineering-principles.md) and [storage](../../Documentation/Architecture/06-offline-first-and-state.md)
- [Theme](../../Documentation/Design/01-design-system-and-theming.md), [components](../../Documentation/Design/02-terminal-component-library.md), [screens](../../Documentation/Design/04-screens-flow-and-navigation.md) and [wireframes](../../Documentation/Design/05-1bit-terminal-wireframes.md)
- [Rendering](../../Documentation/Design/03-kaiju-dithered-sprite-engine.md) and [compositing](../../Documentation/Design/06-1bit-dithering-rendering-pipeline.md)
- [Shop](../../Documentation/Features/02-kaiju-store-and-credits.md), [roster](../../Documentation/Features/03-kaiju-inventory-and-switching.md), [phase limits](../../Documentation/Features/04-poc-scope-and-future-roadmap.md) and [personal settings](../../Documentation/Customization/01-customization-overview.md)

## Ordered execution chain

1. Begin at [01-interface.md, Step 1](01-interface.md#step-1-shared-components) and follow each handoff in order.
