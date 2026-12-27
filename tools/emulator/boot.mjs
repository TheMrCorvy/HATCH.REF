import { spawn } from "node:child_process";
import { once } from "node:events";
import { mkdir, open } from "node:fs/promises";
import { join } from "node:path";
import { emulator, root, run } from "./adb.mjs";

async function windowsBoot(avd, headless, dir) {
    // The SDK can create a visible console for QEMU even when the
    // launcher itself uses windowsHide. Give both a hidden console.
    const pid = await run("powershell.exe", [
        "-NoProfile",
        "-NonInteractive",
        "-WindowStyle",
        "Hidden",
        "-ExecutionPolicy",
        "Bypass",
        "-File",
        join(import.meta.dirname, "start-hidden.ps1"),
        emulator,
        avd,
        dir,
        ...(headless ? ["-Headless"] : []),
    ]);
    return Number(pid);
}

export async function boot(avd, headless) {
    const dir = join(root, "artifacts/emulator");
    await mkdir(dir, { recursive: true });
    if (process.platform === "win32") return windowsBoot(avd, headless, dir);

    const args = ["-avd", avd, "-no-snapshot-load"];
    if (
        headless ||
        (process.platform === "linux" &&
            !process.env.DISPLAY &&
            !process.env.WAYLAND_DISPLAY)
    ) {
        args.push("-no-window", "-no-audio");
    }
    const log = await open(join(dir, "startup.log"), "w");
    try {
        const child = spawn(emulator, args, {
            detached: true,
            stdio: ["ignore", log.fd, log.fd],
        });
        await once(child, "spawn");
        child.unref();
        return child.pid;
    } finally {
        await log.close();
    }
}
