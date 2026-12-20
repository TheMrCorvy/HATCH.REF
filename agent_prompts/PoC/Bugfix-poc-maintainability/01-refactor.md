# PoC refactor

## Step 1

Inspect apps/mobile/lib and test for duplication, loose types and files over
200 lines. Read governing specs and preserve existing contracts. Continue to Step 2.

## Step 2

Work concurrently under apps/mobile/lib with separate ownership.

- features/settings and state/settings_notifier.dart separate controls from preferences.
- Remaining features share repeated screen elements and extract focused panels.
- Remaining state and models separate Hive access, calculations and transitions.
- core/dither_engine and core/sprite_engine separate rendering and resource handling.
- plugins isolate typed parsing and reusable execution logic.
- Lead reviews app.dart, main.dart and remaining core for shared logic.

Keep useful shorter files, target at most 200 formatted lines, document only
the code in comments, and add regression tests under apps/mobile/test for fixes.
Continue to Step 3.

## Step 3

Lead reviews patches and reports. Plan any corrections and assign fresh workers
before repeating review. Continue to [review Step 1](02-review.md#step-1).

## Step 4

Verify Documentation/ matches implementation and fixes. From apps/mobile run
dart format --output=none --set-exit-if-changed lib test, flutter analyze --no-pub
and flutter test --no-pub. Check file sizes and git diff --check. End.
