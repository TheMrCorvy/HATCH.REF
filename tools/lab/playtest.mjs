import { randomUUID } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { setTimeout as wait } from "node:timers/promises";
import { z } from "zod";
import { screen } from "../emulator/screenshots.mjs";
import { labId, request } from "./bridge.mjs";
import { saveReport } from "./reports.mjs";
import { live } from "./schema.mjs";

const flows = JSON.parse(
    await readFile(new URL("./flows.json", import.meta.url), "utf8")
);

async function foreground(target) {
    const windows = await target(["shell", "dumpsys", "window"]);
    if (
        !windows
            .split("\n")
            .some(
                (line) =>
                    line.includes("mCurrentFocus=") &&
                    line.includes(" " + labId + "/")
            )
    )
        throw new Error("Bring the lab to the foreground. Refusing input.");
}

export const matches = (state, expected) =>
    Object.entries(expected).every(
        ([key, value]) =>
            (key in state ? state[key] : state.active?.[key]) === value
    );

async function tap(target, state, label) {
    const point = state.buttons[label];
    if (
        !Array.isArray(point) ||
        point.length !== 2 ||
        !point.every(Number.isSafeInteger)
    )
        throw new Error("Missing or disabled button " + label);
    await foreground(target);
    await target(["shell", "input", "tap", ...point.map(String)]);
}

async function play(target, { flow = "sleep" }) {
    const { scenario, steps } = flows[flow];
    const id = randomUUID();
    const history = [];
    let state, step, reason;
    try {
        await foreground(target);
        state = await request(target, "scenario", { name: scenario });
        for (step of steps) {
            if (step.stats) await request(target, "stats", step.stats);
            if (step.tap) await tap(target, state, step.tap);
            if (step.advance)
                await request(target, "advance", { seconds: step.advance });
            const deadline = Date.now() + 15000;
            do {
                await wait(180);
                state = await request(target, "state");
                if (state.errors.length)
                    throw new Error(state.errors.join("\n"));
                if (matches(state, step.expect)) break;
            } while (Date.now() < deadline);
            if (!matches(state, step.expect))
                throw new Error(
                    "Timed out waiting for " + JSON.stringify(step.expect)
                );
            history.push({
                step,
                tab: state.tab,
                active: state.active,
                credits: state.credits,
            });
        }
    } catch (e) {
        reason = e.message;
    }
    const record = {
        flow,
        passed: !reason,
        history,
        ...(reason && { reason, failedStep: step, state }),
    };
    const { report } = await saveReport("playtest", id, record);
    let png, image;
    try {
        await foreground(target);
        ({ png } = await screen(target));
        image = report.replace(/\.json$/, ".png");
        await writeFile(image, png);
    } catch (e) {
        record.captureError = e.message;
    }
    return {
        report,
        flow,
        passed: record.passed,
        completed: history.length,
        reason,
        failedStep: record.failedStep,
        image,
        png,
        captureError: record.captureError,
    };
}
export const playtest = live(
    "playtest",
    "playtest_run",
    "Reload a fixture and tap real buttons, checking the lab state after each step.",
    { flow: z.enum(Object.keys(flows)).optional() },
    play
);
