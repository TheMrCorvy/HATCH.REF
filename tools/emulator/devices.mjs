import { setTimeout as wait } from "node:timers/promises";
import { adb, device, emulator, flutter, run } from "./adb.mjs";
import { boot } from "./boot.mjs";

async function connected() {
    const list = await adb(["devices"]);
    const entries = [...list.matchAll(/^(emulator-\d+)\s+(\S+)/gm)];
    return Promise.all(
        entries.map(async ([, serial, state]) => {
            if (state !== "device") return { serial, state };
            const target = device(serial);
            const avd = await target([
                "shell",
                "getprop",
                "ro.boot.qemu.avd_name",
            ]).catch(() => "");
            if (avd) return { serial, state, avd };
            // Older system images only expose the AVD name via the console.
            const name = await target(["emu", "avd", "name"], 4000).catch(
                () => ""
            );
            return { serial, state, avd: name.split(/[\r\n]/)[0] };
        })
    );
}

async function configured() {
    return (await run(emulator, ["-list-avds"]))
        .split(/[\r\n]+/)
        .filter(Boolean);
}

export async function devices() {
    return { connected: await connected(), configured: await configured() };
}

export async function doctor() {
    const checks = {
        adb: adb(["version"]),
        flutter: flutter(["--version"], 30000),
        connected: connected(),
        configured: configured(),
    };
    const report = {};
    const results = await Promise.allSettled(Object.values(checks));
    for (const [index, result] of results.entries()) {
        report[Object.keys(checks)[index]] =
            result.status === "fulfilled"
                ? result.value
                : { error: result.reason.message };
    }
    return report;
}

export function select(list, serial, avd = process.env.ANDROID_AVD) {
    const matches = list.filter((d) =>
        serial ? d.serial === serial : !avd || d.avd === avd
    );
    if (matches.length > 1) {
        throw new Error(
            "Multiple emulators. Specify serial (--serial emulator-N) from devices."
        );
    }
    if (serial && !matches.length)
        throw new Error("Emulator not connected: " + serial);
    return matches[0];
}

export async function ready(serial) {
    const match = select(await connected(), serial);
    if (match?.state !== "device")
        throw new Error(
            "No online emulator. Run pnpm emu start or check devices."
        );
    return match.serial;
}

async function startAvd(avd, headless) {
    const names = await configured();
    avd ||= names[0];
    if (!names.includes(avd))
        throw new Error(
            "Configure an Android virtual device or set ANDROID_AVD to one of: " +
                names.join(", ")
        );
    return { avd, pid: await boot(avd, headless) };
}

function checkLauncher(pid) {
    // Signal 0 only checks liveness. Don't claim a different launch after failure.
    try {
        if (pid > 0) return process.kill(pid, 0);
    } catch (error) {
        if (error.code !== "ESRCH") throw error;
    }
    throw new Error(
        "Emulator launcher exited before boot. Check artifacts/emulator/startup*.log."
    );
}

// Android can assign a new emulator the same serial after the first one exits.
async function connection(serial) {
    const rows = (await adb(["devices", "-l"])).split(/[\r\n]+/);
    const row = rows.find((line) => line.split(/\s+/)[0] === serial);
    if (!row) return null;
    const id = row.match(/\btransport_id:(\d+)/)?.[1];
    if (!id) throw new Error("ADB did not report a transport ID for " + serial);
    return serial + ":" + id;
}

export async function stop({ session }) {
    const [serial] = session.split(":");
    const current = await connection(serial);
    if (!current) return { serial, alreadyStopped: true };
    if (current !== session)
        throw new Error("Emulator connection changed. Leaving it running.");
    await device(serial)(["emu", "kill"]);
    const deadline = Date.now() + 30000;
    while (Date.now() < deadline) {
        if ((await connection(serial)) !== session)
            return { serial, stopped: true };
        await wait(500);
    }
    throw new Error("Shutdown requested but ADB still sees " + serial);
}

// A restored AVD can report boot complete while system_server is stalled.
// Probe the services needed for installation and the first Flutter window.
export async function androidReady(target) {
    try {
        const shell = (...args) => target(["shell", ...args], 4000);
        if ((await shell("getprop", "sys.boot_completed")) !== "1")
            return false;
        if (
            !(await shell("cmd", "package", "path", "android")).startsWith(
                "package:"
            )
        )
            return false;
        return /\d+x\d+/.test(await shell("wm", "size"));
    } catch {
        return false;
    }
}

export async function start({
    serial,
    avd = process.env.ANDROID_AVD,
    headless,
}) {
    let match = select(await connected(), serial, avd);
    const started = !match;
    let pid;
    if (started) ({ avd, pid } = await startAvd(avd, headless));
    const deadline = Date.now() + 120000;
    do {
        if (started) checkLauncher(pid);
        if (
            match?.state === "device" &&
            (await androidReady(device(match.serial)))
        ) {
            if (!started) return { ...match, started };
            const session = await connection(match.serial);
            checkLauncher(pid);
            if (session) return { ...match, started, session };
        }
        await wait(1500);
        match = select(await connected(), serial, avd);
    } while (Date.now() < deadline);
    if (started && match) {
        checkLauncher(pid);
        const session = await connection(match.serial);
        if (session) await stop({ session });
    }
    throw new Error(
        "Emulator did not boot within 120 seconds. Check AVD, hardware acceleration and artifacts/emulator/startup.log."
    );
}
