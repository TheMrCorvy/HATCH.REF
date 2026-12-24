# Unix Tamagotchi Mobile

## Run from the monorepo root

With Flutter and the Android SDK installed, run this from the repository root:

```sh
pnpm start
```

The root script reuses a connected Android device or starts the first configured Android emulator, waits for it to connect, then runs Flutter from `apps/mobile`. It retries emulator startup once (two attempts total) before returning an error. Run the command from the `HATCH_REF` repository root so pnpm can find `package.json`. Set `ANDROID_AVD` to choose a particular emulator when more than one is configured.

To run Flutter commands directly, first change to `apps/mobile`. `pnpm start` uses PowerShell on Windows.

## Verify a change

For live screenshots and interaction, use the [Android emulator guide](../../Documentation/DevOps/03-emulator-control.md).
Run `pnpm emu doctor` from the repository root to check the local toolchain.
For isolated scenarios, automated playtests, visual comparisons, profiling
and host simulations, see the [game lab](../../Documentation/DevOps/04-game-lab.md).

Run `pnpm install --frozen-lockfile` and `pnpm quality` from the monorepo root.
The [quality guide](../../Documentation/DevOps/01-github-actions-ci-cd.md) lists the SDKs,
individual checks, unused-code review process and device profiling commands.
See [mobile contracts](../../Documentation/Architecture/08-mobile-type-contracts.md)
for the command inputs, outcomes and offline save rules.
