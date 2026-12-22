# Deterministic verification

## Step 1. Check real signatures

In `test/unit/kaiju_state_notifier_test.dart` assign the production method
tear-offs to explicit function types. For example, given a notifier `game`,
these assignments must analyze. Also call the functions with fixtures and
match the exact result variants. A function accepting a broader input can
still pass an assignment, so check forbidden arguments separately.

```dart
final Future<CareOutcome> Function(ActionKey) care = game.executePluginAction;
final PurchaseOutcome Function(CatalogItemId) buy = game.buyKaiju;
final SwitchResult Function(KaijuId) select = game.switchActiveKaiju;
```

Use `tool/check_contracts.dart` to generate one valid caller and a second
file with distinct invalid calls in a temporary directory under `tool/`.
Run `dart analyze --format machine --fatal-infos <directory>` and clean up
both files in `finally`. Require the
expected diagnostic code and line, no unexpected diagnostics and a nonzero
exit for the batch. Never count an unresolved import as success.

| Negative sample                                             | Expected analyzer code             |
| ----------------------------------------------------------- | ---------------------------------- |
| `game.executePluginAction(const ScenarioKey('city'))`       | `ARGUMENT_TYPE_NOT_ASSIGNABLE`     |
| `game.switchActiveKaiju(const CatalogItemId('item_1'))`     | `ARGUMENT_TYPE_NOT_ASSIGNABLE`     |
| `game.buyKaiju(const KaijuId('A'))`                         | `ARGUMENT_TYPE_NOT_ASSIGNABLE`     |
| `game.buyKaiju(const CatalogItemId('x'), price: 0)`         | `UNDEFINED_NAMED_PARAMETER`        |
| `SwitchResult broken() => false;`                           | `RETURN_OF_INVALID_TYPE`           |
| Switch expression over `CareOutcome` omitting `NoCompanion` | `NON_EXHAUSTIVE_SWITCH_EXPRESSION` |

The wrong return example checks the analyzer setup. To check the app itself,
also require a function declared to return `bool` that directly returns
`game.buyKaiju(item)` to fail with `RETURN_OF_INVALID_TYPE`.

Roll out `always_declare_return_types`, `avoid_dynamic_calls`,
`discarded_futures` and `unawaited_futures` after reviewing the diagnostics.
The isolated 1.1 baseline produced one missing return type and ten discarded
futures with these extra rules. Decide which operations require ordering
and error handling, particularly settings writes. Avoid blanket ignores.

> **NEXT STEP** — [Step 2](#step-2-replay-fixed-examples).

## Step 2. Replay fixed examples

Extend the matching test files in `test/unit/` and `test/integration/`.
Use a fresh provider scope, in-memory storage, explicit snapshot, fixed
clock, deterministic name and ID suppliers and fake timer advancement.
Compare against hand-calculated values. Check the same command sequence
twice from fresh state. Stat triples are Hunger, Energy, Happiness.

| Test                             | Input                                                                           | Required result                                                                                                                                  |
| -------------------------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `care_actions_test.dart`         | Eat in city at (80, 2, 100)                                                     | (100, 0, 100), actual (+20, −2, 0) and the matching capped log.                                                                                  |
| `care_actions_test.dart`         | Play at (80, 14, 80), then independently at (80, 15, 80)                        | Reject for low energy with no pose or timer change. Accept at 15 and produce (65, 0, 100). No 1.2 lock in this suite.                            |
| `care_actions_test.dart`         | Joy 0, Energy 14 or 15, Hunger 80                                               | Sleep is the recovery path at 14. Play qualifies at 15. Change the configured minimum to 25 and repeat at 24 and 25.                             |
| `sleep_recovery_test.dart`       | Sleep in the room at (80, 0, 80)                                                | (70, 1, 80) through 8199 ms. Energy 6 at 8200 ms. Replaying that instant gives 6. Waking clears the checkpoint.                                  |
| `stat_decay_test.dart`           | Two awake hours from (80, 80, 80)                                               | Active (70, 72, 68), standby (79, 79, 79). A clock rollback causes no decay.                                                                     |
| `kaiju_state_notifier_test.dart` | Empty roster, two 120-credit purchases, third attempt, unknown switch ID        | No-companion result before buying. Balance 240 → 120 → 0 → 0. Two owned, first selected. Insufficient funds and not-owned outcomes are distinct. |
| `room_action_switch_test.dart`   | [Travel with a switch](01-offline-commands.md#step-2-pin-care-to-one-companion) | Only A eats and resets. Verify each intermediate pose and the final persisted state.                                                             |

Add a deterministic loop over `[0, 1, 14, 15, 19, 20, 99, 100]` for each
of the three meters. Run all three actions from each fresh awake Child state.
This yields 1,536 pure cases. Use the published 1.1 rules to calculate the
expected eligible set and clamped results independently. Compare the full
specimen on rejection and check credits in every case. Report the failing
triple and action key. Cover travel and timer ordering separately.

For the separate **1.2 rollout** add history-dependent examples. At (20, 19, 80)
a previously locked companion remains locked and a previously unlocked one
stays unlocked. At (20, 20, 80) both are unlocked. Test both zero triggers,
Joy alone, restart, recovery in standby and access to Eat and Sleep.

> **NEXT STEP** — [Step 3](#step-3-automate-quality-checks).

## Step 3. Automate quality checks

In `package.json` and `.github/workflows/ci.yml` run the [same locked checks](../../../Documentation/DevOps/01-github-actions-ci-cd.md) locally and in CI. Record the command in `AGENTS.md`. From `apps/mobile` verify declared packages, registered assets, static reachability and unused declarations. Review each retained finding in `tool/reviewed_usage.json`. Keep complexity and duplicates visible for review. Profile performance separately on Android.

> **NEXT STEP** — [Step 4](#step-4-documentation-sync-and-verification).

## Step 4. Documentation sync and verification

> **FINAL STEP — DOCUMENTATION SYNC & VERIFICATION**

From the repository root run the following after implementation.

```sh
pnpm install --frozen-lockfile
pnpm quality
git diff --check
```

Review [unused code and resources](../../../Documentation/DevOps/01-github-actions-ci-cd.md#5-finding-unused-code-and-resources)
against the previous revision. Separate test helpers, deferred features and
indirect plugin references from confirmed leftovers.
Review existing formatter differences separately. Follow the
[review checks](../../../Documentation/DevOps/01-github-actions-ci-cd.md#4-mobile-contract-checks)
and record the exact results. Reconcile the changed signatures, asset
validation, switching behavior and save policy with every governing spec
in the [entrypoint](README.md). Update outdated examples, mark only delivered
contracts implemented and verify that no Phase 2 behavior shipped.
