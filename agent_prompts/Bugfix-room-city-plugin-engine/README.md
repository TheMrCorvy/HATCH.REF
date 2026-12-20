# Room and City Plugin Engine

## Objective

Refactor the PoC so its room and city are independent, backend-shaped plugins. Keep actions visible across scenarios when their public action metadata requests it, route scenario changes through core engines, and give each authored mobile folder a README that explains its responsibility.

## Authoritative documentation

- `Documentation/Architecture/03-monorepo-structure.md`
- `Documentation/Plugins/01-plugin-architecture-overview.md`
- `Documentation/Plugins/02-user-triggered-actions.md`
- `Documentation/Plugins/04-scenarios-and-environments.md`
- `Documentation/Features/01-core-kaiju-actions.md`
- `Documentation/Design/04-screens-flow-and-navigation.md`

## Ordered execution chain

1. Read the listed contracts and current `apps/mobile` implementation. Follow `01-plugin-contract-and-layout.md` Step 1.
2. Continue through that file's steps in order, then `02-engine-and-plugin-integration.md` in order.
3. Finish with `03-documentation-and-review.md` Step 1. Update the authoritative specs alongside implementation and inspect the final changes for API consistency and maintainability.

## Scope

Keep Phase 1 offline. Bundled JSON stands in for API responses behind immutable route constants and a fake backend handler. Implement the explicit plugin/action interface, restriction enum, plugin/action/scenario engines, and `city` and `main_room` plugin folders. Keep Eat and Play city-only and Sleep room-only while exposing the shared action toolbar in both scenarios. Move city-specific rendering/action orchestration out of the generic room feature and add room furnishing plus scene transition states using the existing supported rendering approach.

The operator confirmed that this pass should add room visuals and transition sequences, and that Eat leaves the kaiju in the city until Sleep. Use procedural pixel art: walk out of the room before Eat or Play, walk out of the city and close the door before Sleep, then reuse the existing cat-like sleep curl-up. Furnishings use the same 128-pixel visual width as the kaiju.

Do not introduce backend connectivity, new dependencies, or behaviors beyond documented action effects. Preserve the existing PoC stat rules and state persistence.

## Chaining map

```text
README.md
  └──► 01-plugin-contract-and-layout.md -> Step 1
         └──► 01-plugin-contract-and-layout.md -> Step 2
                └──► 02-engine-and-plugin-integration.md -> Step 1
                       └──► 02-engine-and-plugin-integration.md -> Step 2
                              └──► 02-engine-and-plugin-integration.md -> Step 3
                                     └──► 03-documentation-and-review.md -> Step 1
```
