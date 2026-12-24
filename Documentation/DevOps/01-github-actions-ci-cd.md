# Mobile quality checks and GitHub Actions

## 1. Run locally

From the repository root, use Flutter 3.47.9 with Dart 3.13.7, Node 22.22.2 and pnpm 11.1.1. The app lockfile requires at least Dart 3.13 and Flutter 3.41. Use the CI versions to reproduce formatting and analyzer diagnostics.

```sh
pnpm install --frozen-lockfile
pnpm quality
```

The [root scripts](../../package.json) stop at the first failure. Fix it and rerun the full command. The following commands can also run separately after preparation.

| Command                | What it checks                                                                                                                                   |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `pnpm quality:prepare` | Resolves mobile dependencies with `flutter pub get --enforce-lockfile`.                                                                          |
| `pnpm format:check`    | Dart formatting in `apps/mobile` and Prettier for repository Markdown, JSON and YAML. Use `pnpm format` to apply formatting and review the diff. |
| `pnpm quality:tools`   | Run Node tests including a generic MCP client, then the [lab documentation checks](04-game-lab.md). No emulator required.                        |
| `pnpm quality:analyze` | Strict Dart analysis including infos, production signature probes, dependency declarations and asset references.                                 |
| `pnpm quality:test`    | Runs all Flutter tests twice without resolving dependencies, first in default order and then with seed 17.                                       |
| `pnpm quality:usage`   | Checks reachability and reviewed unused declarations. Reports large repeated function bodies and branching for review.                           |

### Shared game design skills

The [game design skills](../../AGENTS.md#game-design-skills) live in
`.agents/skills/` and work from a checkout without a global install.
Claude Code uses short entries in `.claude/skills/` that link to the same files.
Other harnesses can follow the links in `AGENTS.md`.

[skills-lock.json](../../skills-lock.json) pins the source commits and content
hashes. To restore the shared copies, run
`pnpm dlx skills@1.12.2 install --agent universal --frozen-lockfile`.
Prettier skips these upstream files and the generated lockfile. Review the
[third-party notices](../../.agents/skills/THIRD_PARTY_NOTICES.txt) when updating skills.

## 2. Continuous integration

[Mobile quality](../../.github/workflows/ci.yml) runs on pull requests and pushes to `master`. It uses read-only repository permissions, a frozen pnpm install, the same `pnpm quality` command and a final diff on both lockfiles. Configure branch protection separately if a passing job must be required to merge. The workflow performs no deployment or signing.

## 3. Platform scope

The offline client targets Android. Device profiling and release-size analysis are separate from the host checks. iOS builds, signing and TestFlight remain scheduled for Phase 3.

## 4. Mobile contract checks

For every [mobile contract](../Architecture/08-mobile-type-contracts.md) change, state the governing rule, fixed inputs, expected result, allowed side effects and fields that must stay unchanged. Derive expected values independently of the implementation.

- [Analyzer settings](../../apps/mobile/analysis_options.yaml) enforce strict casts, inference, raw types, return annotations and checks on dynamic calls and discarded futures. [Signature probes](../../apps/mobile/tool/check_contracts.dart) analyze a valid caller and invalid examples against real declarations. Each failure must match its diagnostic and source line. Unexpected errors, missing diagnostics and tool failures fail the job. The temporary source files are removed after analysis.
- Exercise the bundled JSON and malformed variants. Replay commands with fixed time, deterministic identities, independent stores and simulated timers. Assert values and order, including persistence. The [execution plan](../../agent_prompts/Phase-1/mobile-type-contracts/03-verification.md) records the acceptance examples.
- Verify sensitivity on an isolated copy for critical logic. Making Play require more than 15 Energy must break the threshold test. Applying an arriving meal to the new selection must break the standby regression.
- Review changes to expected values, disabled checks, analyzer exclusions, usage exceptions, lockfiles and the checks themselves alongside the feature diff. Report commands and results. A passing suite covers the asserted scenarios.

## 5. Finding unused code and resources

[Usage checks](../../apps/mobile/tool/check_usage.dart) run [Dart Code Linter 4.4.5](https://pub.dev/packages/dart_code_linter/versions/4.4.5) on production files and compare public declarations with and without tests. The wrapper requires DCL's JSON report when the scanner exits with findings. With `--fatal-unused` a clean scan exits zero and emits no JSON. Reproduce individual reports from `apps/mobile`.

```sh
dart run dart_code_linter:metrics check-unused-files lib
dart run dart_code_linter:metrics check-unused-code lib --analyze-public-members
dart run dart_code_linter:metrics check-unused-code lib test --analyze-public-members
dart run dependency_validator
dart run tool/check_assets.dart
```

[Source inspection](../../apps/mobile/tool/check_structure.dart) uses [analyzer 13.3.0](https://pub.dev/packages/analyzer/versions/13.3.0) to follow imports, exports, conditional alternatives and parts from `lib/main.dart`. This catches disconnected files even when they reference one another. It also reports identical bodies of at least 50 tokens and functions with at least 15 branch tokens. These are review heuristics. Nullable types, generated patterns and similar implementations can inflate counts. Inspect the code before refactoring.

New, stale or unexplained entries fail the usage check. Inspect indirect calls, callbacks, plugin keys and test-only contracts. Remove confirmed leftovers or record the specific reason and review point in [reviewed_usage.json](../../apps/mobile/tool/reviewed_usage.json). Never auto-delete from a scan. The initial review retained the compatibility sky wrapper, deferred scenario builder and autonomous evaluator. It removed the uncalled mute toggle. Gain controls remain the settings UI.

[dependency_validator 5.1.1](https://pub.dev/packages/dependency_validator/versions/5.1.1) checks declared packages. The [asset check](../../apps/mobile/tool/check_assets.dart) reads the Flutter registrations with [yaml 3.1.4](https://pub.dev/packages/yaml/versions/3.1.4), checks Dart string literals in the syntax tree, follows relative catalog sprite paths and checks local JSON sprite references. Comments do not count as asset references. Empty `.gitkeep` files are ignored in the asset count. The PoC permits procedural fallback for missing sprites. Review dynamically loaded sprites manually. Register the two public plugin JSON files individually to keep the directory README out of the bundle. All four analysis packages are development dependencies.

## 6. Measuring actual use

Run `pnpm quality:size` with the Android toolchain. Inspect the release arm64 size report in [App Size](https://docs.flutter.dev/tools/devtools/app-size). Compare the same ABI and build mode before and after a change.

Run `pnpm quality:profile` on a connected physical Android device. After warm-up, repeat Room → City → Room, switch during travel and return to the original companion. Compare frame times, [CPU samples](https://docs.flutter.dev/tools/devtools/cpu-profiler) and [memory snapshots](https://docs.flutter.dev/tools/devtools/memory) before and after repeated cycles. Record the device, build, repetitions and observations. Static references alone cannot establish runtime cost or prove that a resource is never used.
