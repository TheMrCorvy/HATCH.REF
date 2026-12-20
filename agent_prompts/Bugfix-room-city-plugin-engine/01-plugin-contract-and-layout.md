# Plugin Contract and Mobile Layout

## Step 1: Define canonical contracts and layout

Read the authoritative documentation in this folder's README, plus the current manifest models, registry, action execution, room screen, and renderer. Record the implementation layout as distinct responsibilities: `const/`, `handlers/`, `engines/`, `plugins/city/`, `plugins/main_room/`, and bundled PoC data under `assets/`. Each authored directory under `apps/mobile` must have a concise README. Preserve existing features and model fields needed by the PoC while adding the user's public `PluginInterface` and `ActionInterface` fields and nullable action/restriction arrays. Keep server-facing IDs and scenario IDs typed as integers, plugin keys as strings, and validate malformed JSON at the boundary.

Do not change runtime code in this step. Confirm the action IDs, plugin keys, scenario IDs, and existing feature compatibility from the user request and current manifest. Any product ambiguity must be resolved with the operator before implementation.

**Next:** `01-plugin-contract-and-layout.md` -> Step 2.

## Step 2: Document the local API facade and folder responsibilities

Specify immutable route constants, fake-backend route responses, restriction enum names/semantics, and the state ownership split between PluginEngine, ActionEngine, ScenarioEngine, plugin renderers, and the existing game state notifier. Define how public action metadata produces toolbar visibility and how scenario-only execution is checked. Preserve the documented Eat, Sleep, and Play effects.

**Next:** `02-engine-and-plugin-integration.md` -> Step 1.
