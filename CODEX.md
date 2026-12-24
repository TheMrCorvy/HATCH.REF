# ChatGPT Codex Project Instructions

This file onboards ChatGPT Codex to the Unix Tamagotchi monorepo. Follow the
repository's shared rules in [`AGENTS.md`](AGENTS.md) first. `Documentation/` is
the product and technical source of truth; this file adds Codex-specific
navigation and working guidance without replacing that contract.

## Instruction order

1. Follow applicable system, developer, and user instructions.
2. Follow the nearest applicable `AGENTS.md`, including the root
   [`AGENTS.md`](AGENTS.md). If another instruction file conflicts, preserve
   the user's explicit task while honoring the repository's safety and
   documentation requirements.
3. Read [`CLAUDE.md`](CLAUDE.md) for the project's stack, architectural
   constraints, phase boundaries, and canonical work sequence. Its project
   rules apply to Codex even though it is named for Claude.
4. For implementation work, read [`agent_prompts/README.md`](agent_prompts/README.md)
   and the active prompt folder's `README.md`, then follow its technical files
   and handoffs in order.
5. Read the specific governing files under `Documentation/<Domain>/` before
   changing behavior or code. Update those specs alongside any change or
   discovered deviation, as required by `AGENTS.md`.
6. Follow [`Documentation/Architecture/07-engineering-principles.md`](Documentation/Architecture/07-engineering-principles.md)
   for KISS, small-file guidance, and dynamic game configuration. `AGENTS.md`
   makes these shared requirements mandatory for every harness.

## Codex workflow

- For Android screenshots and game interaction, follow the shared
  [emulator-control skill](.agents/skills/emulator-control/SKILL.md) using
  the project `emulator` MCP server or `pnpm emu` from the repository root.
- Start by identifying the requested outcome, the relevant app/package, and
  the governing documentation. In this monorepo, mobile application source is
  under `apps/mobile/`; do not assume a root-level Flutter project.
- Treat `Documentation/` as canonical and `agent_prompts/` as the ordered
  implementation procedure. Do not infer future-phase behavior from a phase
  title when its technical prompt files or governing specification are not
  present.
- Place a new workstream plan under the active phase folder, such as
  `agent_prompts/PoC/<workstream>/`. Use the user's stated phase when provided;
  otherwise use the roadmap and repository state. Do not create new plans
  directly under `agent_prompts/`.
  Reuse and update the plan already created for this conversation/session as
  follow-up requests arrive; make a separate chain only for distinct work or a
  new session needing an independent plan. New bugfix plans also belong under
  the active phase; existing root-level bugfix folders are legacy.
- Keep changes within the user's request. Preserve existing local edits and
  inspect the diff before finishing.
- Follow the active prompt chain's required verification steps. Use its listed
  commands and report what ran and its result; do not broaden the test scope
  without a reason tied to the requested change.
- Do not delegate or parallelize work unless the user or applicable repository
  instructions explicitly request it.
- Do not create, publish, merge, deploy, or contact external services unless
  the user authorized that action.
- If a requirement is ambiguous, contradictory, or would require a product
  decision absent from `Documentation/`, explain the exact conflict and ask
  before implementing that behavior. Continue independent, non-dependent work
  where possible.

## Starting points

- Shared agent protocol and domain roster: [`AGENTS.md`](AGENTS.md)
- Stack, constraints, and project roadmap: [`CLAUDE.md`](CLAUDE.md)
- Prompt index and authoring/execution protocol: [`agent_prompts/README.md`](agent_prompts/README.md)
- Documentation index: [`Documentation/README.md`](Documentation/README.md)
- Mobile app notes: [`apps/mobile/README.md`](apps/mobile/README.md)
