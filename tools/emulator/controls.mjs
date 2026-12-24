import { randomUUID } from "node:crypto";
import { app } from "./adb.mjs";
import { screen } from "./screenshots.mjs";

function pixel(value, size) {
    if (typeof value === "string") {
        const percent = Number(value.slice(0, -1));
        if (percent <= 100) return Math.round(((size - 1) * percent) / 100);
    } else if (value < size) return value;
    throw new Error(
        "Coordinate " + value + " outside 0.." + (size - 1) + " or 0%..100%."
    );
}

export async function gesture(target, { x, y, x2, y2, ms }) {
    // The display PNG includes rotation and any resolution override.
    const { width, height } = await screen(target);
    const point = (a, b) => [pixel(a, width), pixel(b, height)];
    const from = point(x, y);
    const args = ms
        ? ["swipe", ...from, ...point(x2 ?? x, y2 ?? y), ms]
        : ["tap", ...from];
    await target(["shell", "input", ...args.map(String)]);
    return { input: args };
}

export async function type(target, { text }) {
    await target([
        "shell",
        "input",
        "text",
        "'" + text.replaceAll(" ", "%s") + "'",
    ]);
}

export async function key(target, { key }) {
    await target(["shell", "input", "keyevent", "KEYCODE_" + key]);
}

export async function launch(target) {
    const status = await target(
        ["shell", "am", "start", "-W", "-n", app + "/.MainActivity"],
        30000
    );
    if (/Error|Exception/i.test(status)) throw new Error(status);
    if (/Status: timeout/i.test(status)) {
        throw new Error(
            "Android timed out waiting for the first frame. Check a screenshot and app logs before retrying."
        );
    }
    return { status };
}

export async function logs(target) {
    const pid = await target(["shell", "pidof", app]).catch(() => "");
    if (!/^\d+$/.test(pid))
        throw new Error("No game process. Launch the app first.");
    return {
        logs: await target(["logcat", "-d", "--pid=" + pid, "-t", "100"]),
    };
}

export async function ui(target) {
    const path = "/data/local/tmp/emu-" + randomUUID() + ".xml";
    try {
        const status = await target(
            ["shell", "uiautomator", "dump", path],
            30000
        );
        if (/ERROR/i.test(status)) throw new Error(status);
        const xml = await target(["exec-out", "cat", path]);
        if (!xml.includes("<hierarchy"))
            throw new Error("No UI hierarchy. " + status);
        return { xml };
    } finally {
        await target(["shell", "rm", "-f", path]).catch(() => {});
    }
}
