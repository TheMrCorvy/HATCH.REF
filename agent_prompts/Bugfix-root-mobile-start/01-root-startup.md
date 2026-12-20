# Technical Implementation: Root Mobile Startup

> **Parent Guide**: [`README.md`](README.md)

## Step 1: Automate Android Startup

Update the root `start` script to run `scripts/start-mobile.ps1`. The script must reuse a connected Android target or start a configured Android emulator, wait for Flutter to detect it, then run the Flutter app from `apps/mobile`. If emulator startup or detection fails, recursively retry once for a maximum of two attempts, then throw the last error. Support `ANDROID_AVD` for selecting a configured emulator. Document that pnpm must be run from the repository root because it needs `package.json` before invoking the launcher.

> **NEXT STEP**: Once the launcher works with an emulator initially stopped, proceed to **[Step 2: Documentation Sync & Verification](#step-2-documentation-sync--verification)**.

## Step 2: Documentation Sync & Verification

Update `apps/mobile/README.md` and `Documentation/Architecture/03-monorepo-structure.md` to explain root startup, emulator selection, and the Windows PowerShell launcher. Verify the PoC remains Android-only per `Documentation/Features/04-poc-scope-and-future-roadmap.md`.

Run `pnpm start` from the repository root with no connected Android device and confirm that it launches the configured emulator, builds the APK, installs it, and connects Flutter to the app. Run `git diff --check` on the changed files.

> **FINAL STEP — DOCUMENTATION SYNC & VERIFICATION**: Confirm the implementation matches both governing specifications and update them if startup behavior changes.
