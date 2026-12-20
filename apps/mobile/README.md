# Unix Tamagotchi Mobile

## Run from the monorepo root

With Flutter and the Android SDK installed, run this from the repository root:

```sh
pnpm start
```

The root script reuses a connected Android device or starts the first configured Android emulator, waits for it to connect, then runs Flutter from `apps/mobile`. It retries emulator startup once (two attempts total) before returning an error. Run the command from the `HATCH_REF` repository root so pnpm can find `package.json`. Set `ANDROID_AVD` to choose a particular emulator when more than one is configured.

To run Flutter commands directly, first change to `apps/mobile`. `pnpm start` uses PowerShell on Windows.
