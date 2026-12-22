# DevOps: 01 Continuous Integration & GitHub Actions (Flutter + Flame)

This document proposes the CI pipeline for the **Unix Tamagotchi** Flutter and Flame application using **GitHub Actions**.

---

## 1. CI Pipeline Architecture

The repository uses Flutter's `dart format` for Dart files and Prettier for
Markdown, JSON, and YAML files. The formatter settings live in
`apps/mobile/analysis_options.yaml` and the root `.prettierrc.json`,
respectively. Run `pnpm install` once to install the pinned Prettier version,
then run `pnpm run format` to format the repository or `pnpm run format:check`
to check formatting without writing changes.

The Dart formatter is configured with an 80-character page width. That
configuration requires Dart 3.7 or later, so the mobile package declares Dart
3.7 as its minimum language version. The checked-in
`apps/mobile/pubspec.lock` currently requires Flutter 3.41 and Dart 3.13, so CI
uses Flutter 3.41. Dart's formatter uses two-space indentation; it does not
support configurable indentation width or tabs. Dart's formatter also does not
expose Prettier's quote, semicolon, or trailing-comma options; those follow
Dart's own syntax and formatter behavior. Prettier-only options such as
`arrowParens` do not apply to Dart.

```mermaid
flowchart LR
    Push([Git Push / PR]) --> Setup["Setup Java & Flutter SDK"]
    Setup --> Install["flutter pub get (Resolves Flame & Dependencies)"]
    Install --> Analyze["flutter analyze"]
    Install --> Format["pnpm run format:check"]
    Install --> Test["flutter test --coverage"]

    Analyze --> StatusCheck{"All checks pass?"}
    Format --> StatusCheck
    Test --> StatusCheck

    StatusCheck -->|Yes| Approved["PR Approved for Merge"]
    StatusCheck -->|No| Fail["Block PR & Alert Developer"]
```

---

## 2. GitHub Actions Workflow Configuration (`.github/workflows/ci.yml`)

```yaml
name: Flutter + Flame CI Pipeline

on:
    push:
        branches: [main, develop]
    pull_request:
        branches: [main, develop]

concurrency:
    group: ${{ github.workflow }}-${{ github.ref }}
    cancel-in-progress: true

jobs:
    validate:
        name: Lint, Analyze & Test
        runs-on: ubuntu-latest
        defaults:
            run:
                working-directory: apps/mobile
        steps:
            - name: Checkout Code
              uses: actions/checkout@v4

            - name: Setup Java (Required for Android Toolchain)
              uses: actions/setup-java@v4
              with:
                  distribution: "zulu"
                  java-version: "17"

            - name: Setup Flutter SDK
              uses: subosito/flutter-action@v2
              with:
                  flutter-version: "3.41.0"
                  channel: "stable"
                  cache: true

            - name: Setup Node.js
              uses: actions/setup-node@v4
              with:
                  node-version: "22"
                  cache: "pnpm"
                  cache-dependency-path: pnpm-lock.yaml

            - name: Setup pnpm
              uses: pnpm/action-setup@v6
              with:
                  version: 11.1.1
                  run_install: false

            - name: Install Formatter Dependencies
              run: pnpm install --frozen-lockfile
              working-directory: ${{ github.workspace }}

            - name: Install Dependencies
              run: flutter pub get

            - name: Check Code Formatting
              run: pnpm run format:check
              working-directory: ${{ github.workspace }}

            - name: Run Static Analysis (Lints)
              run: flutter analyze

            - name: Run Unit & Widget Tests
              run: flutter test --coverage
```

## 3. iOS Platform Note

> [!NOTE]
> **iOS CI/CD is scheduled for Phase 3.** The initial PoC targets Android only. iOS build pipeline (Xcode, code signing, TestFlight, App Store Connect) will be documented in a future `03-ios-build-and-release-pipeline.md`.

## 4. Proposed mobile contract checks

The workflow above is illustrative. No workflow is checked in at revision
`3a0ef16`. Before enabling it, target the actual integration branch
(`master` at review), pin a Flutter and Dart pair that satisfies **both**
constraints in `apps/mobile/pubspec.lock` and verify the lockfile stays
unchanged. The [mobile plan](../../agent_prompts/Phase-1/mobile-type-contracts/README.md)
was checked against Flutter 3.47.9 with Dart 3.13.7. Use the same SDK and
commands locally and in CI. Resolve dependencies once before offline checks.

For every change to a [mobile contract](../Architecture/08-mobile-type-contracts.md),
record the governing rule, fixed input, expected output, permitted side
effects and fields that must stay unchanged. Derive expectations from the
specification independently of the implementation. Add the failing example
before the fix. For a refactor, run the same examples before and after.

1. Run strict analysis and check valid and deliberately invalid calls against
   the production declarations. A negative case passes only for the intended
   diagnostic at the intended line. An import or tool failure fails the check.
2. Feed real assets and small malformed variants through the production
   decoders. Replay fixed commands with controlled time, generated identities
   and an isolated store. Compare snapshots, typed outcomes, logs and timer
   behavior. Run the full suite in normal order and with a fixed second seed.
3. Verify test sensitivity on an isolated copy when introducing a critical
   rule. Changing the Play check from `>=` to `>` must fail the 15 Energy case.
   Redirecting completion to the active ID must fail the standby test.
   Discard the temporary edits.
4. Have a reviewer inspect changes to expected values, disabled checks,
   analyzer exclusions and the verification script alongside the feature
   diff. Attach test names, commands, versions, seeds and results to the
   review. Coverage helps locate untested paths. Correctness depends on
   explicit assertions.
