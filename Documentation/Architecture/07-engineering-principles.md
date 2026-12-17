# Architecture: 07 Engineering Principles

These principles apply to every implementation in the Unix Tamagotchi
monorepo, regardless of the agent or harness doing the work. The shared
repository entrypoint is [`../../AGENTS.md`](../../AGENTS.md).

## 1. KISS is the highest priority

Keep the design as simple as possible while meeting the approved behavior.
Prefer clear, direct code over speculative frameworks, unnecessary layers, or
clever abstractions. Extract logic when it is reusable, independently
testable, or when separation reduces coupling; do not add indirection without
a concrete benefit.

Keep responsibilities separate. For example, database access should live
behind a repository or helper that returns the required domain data. A
separate domain function should perform stat calculations from those values.
The calculation should not depend on a database query or a particular storage
vendor, so it can be reused and tested independently.

## 2. Keep source files small

Aim for fewer than 100 formatted lines per source file. This is a design goal,
not a hard limit or a reason to split cohesive code mechanically. A focused
file of roughly 150–200 lines may be reasonable as an exception. When a file
continues to grow, review its responsibilities and extract cohesive helpers,
models, or components into appropriately named files.

## 3. Make supported game content and settings dynamic

The game should let non-programmer operators administer content and tunable
settings through the backend and plugin configuration wherever the supported
schema allows it. Prefer manifest data for values such as action parameters,
event availability, rewards, scenario composition, and customization data
when those values are defined as configurable by the governing feature specs.

Keep client code generic: it should interpret approved plugin schemas and
enable capabilities according to backend-provided configuration and user
access. A plugin is a supported capability implemented by the client and
activated/configured through data. A new behavior that the client cannot
already interpret still requires a compatible implementation and documented
schema; runtime configuration must not silently become arbitrary code
execution. Follow the documented security and phase boundaries.

Do not hardcode a value that operators are expected to tune without a code
release. Hardcoded values are appropriate for true technical invariants,
protocol requirements, and safety limits; document their purpose and keep
them out of operator-configurable content where possible.

## Applying these principles

When an implementation appears to need a large abstraction, a growing source
file, or a client-side constant for configurable game behavior, explain the
tradeoff in the relevant implementation or domain documentation. Keep the
result consistent with the feature specifications and security constraints.
