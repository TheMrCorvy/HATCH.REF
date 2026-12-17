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
