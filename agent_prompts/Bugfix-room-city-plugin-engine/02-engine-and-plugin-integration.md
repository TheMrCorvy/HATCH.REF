# Engine and Plugin Integration

## Step 1: Add bundled API data, constants, handlers, and interfaces

Create separate JSON files for `main_room` and `city`; define immutable API routes and action restrictions in `const/`; add `callFakeBackendHandler()` in a dedicated handler file; and add typed models/parsers for the specified plugin/action interfaces. Keep the handler boundary shaped like a future backend response and avoid embedding response data in the engine.

**Next:** `02-engine-and-plugin-integration.md` -> Step 2.

## Step 2: Implement core plugin, action, and scenario engines

Add a plugin engine that loads and validates available plugins from the handler response into Riverpod-accessible global state. Add a scenario engine for active scenario transitions. Add an action engine that evaluates every restriction, provides public actions from available plugins to both toolbar contexts, checks the associated scenario before execution, and routes any needed scenario transition through ScenarioEngine before delegating action effects to the existing generic executor/state notifier. Keep restriction behavior generic and reusable.

**Next:** `02-engine-and-plugin-integration.md` -> Step 3.

## Step 3: Split city and main room responsibilities and connect the screen

Move city-only rendering and Eat/Play orchestration into `plugins/city/`; move room rendering and Sleep orchestration into `plugins/main_room/`. Render an actual room with a bed, desk, and window sized consistently with the kaiju, using dynamic configuration where supported. Keep all three actions visible in both scenarios. Connect city-entry and sleep-exit transitions to the active scenario state and preserve existing stat/action behavior. Keep all authored `apps/mobile` folders documented with a README.

**Next:** `03-documentation-and-review.md` -> Step 1.
