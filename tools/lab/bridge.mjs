import { randomUUID } from "node:crypto";
import { readFile } from "node:fs/promises";
import { join } from "node:path";
import { setTimeout as wait } from "node:timers/promises";
import { app, flutter, root } from "../emulator/adb.mjs";

export const labId = app + ".lab";

export async function build(target) {
    await flutter(
        ["build", "apk", "--debug", "-t", "tool/lab/main.dart"],
        600000
    );
    const dir = join(root, "apps/mobile/build/app/outputs/apk/debug");
    const metadata = JSON.parse(
        await readFile(join(dir, "output-metadata.json"), "utf8")
    );
    if (metadata.applicationId !== labId)
        throw new Error("Expected the isolated lab APK. Refusing install.");
    const status = await target(
        ["install", "-r", join(dir, "app-debug.apk")],
        120000
    );
    if (!status.includes("Success")) throw new Error(status);
    return launch(target);
}

export async function launch(target) {
    const result = await target(
        [
            "shell",
            "am",
            "start",
            "-W",
            "-n",
            labId + "/" + app + ".MainActivity",
        ],
        30000
    );
    // A cold boot can outlive Android's activity wait. Require a real reply.
    if (/Error|Exception/i.test(result)) throw new Error(result);
    const deadline = Date.now() + 30000;
    do {
        const pid = await processId(target);
        if (/^\d+$/.test(pid)) {
            const state = await exchange(target, pid, "state", {});
            if (state.lifecycle === "resumed") return state;
        }
        await wait(300);
    } while (Date.now() < deadline);
    throw new Error("Lab did not resume. Check pnpm game logs.");
}

function processId(target) {
    return target(["shell", "pidof", labId]).catch(() => "");
}

export async function request(target, op, args = {}) {
    const pid = await processId(target);
    if (!/^\d+$/.test(pid))
        throw new Error(
            "Lab is not running. Run pnpm game install or pnpm game launch."
        );
    return exchange(target, pid, op, args);
}

async function exchange(target, pid, op, args) {
    const path = "cache/lab-" + pid + "-" + randomUUID();
    const encoded = Buffer.from(JSON.stringify({ ...args, op })).toString(
        "base64"
    );
    const run = (...cmd) => target(["shell", "run-as", labId, ...cmd]);
    try {
        // Only generated identifiers and base64 cross the Android shell.
        await run("sh", "-c", "'echo " + encoded + " > " + path + ".part'");
        await run("mv", path + ".part", path + ".in");
        const deadline =
            Date.now() +
            15000 +
            (args.seconds && op === "profile" ? args.seconds * 1000 : 0);
        if (op === "profile") await wait(args.seconds * 1000);
        while (Date.now() < deadline) {
            await wait(120);
            const response = await run("cat", path + ".out").catch(() => "");
            if (!response) continue;
            const result = JSON.parse(response);
            if (result.error) throw new Error(result.error);
            if (op === "capture")
                result.png = await target(
                    ["exec-out", "run-as", labId, "cat", path + ".png"],
                    15000,
                    "buffer"
                );
            return result;
        }
        throw new Error(
            "No response from the debug lab. Check pnpm game logs before repeating an action."
        );
    } finally {
        await run(
            "rm",
            "-f",
            ...["part", "in", "out", "png"].map((ext) => path + "." + ext)
        ).catch(() => {});
    }
}
