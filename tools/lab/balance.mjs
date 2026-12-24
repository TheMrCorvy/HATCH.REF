import { randomUUID } from "node:crypto";
import { z } from "zod";
import { readFile, rm } from "node:fs/promises";
import { join } from "node:path";
import { flutter, root } from "../emulator/adb.mjs";
import { credits, duration, scenario, seconds, tool } from "./schema.mjs";
import { saveReport } from "./reports.mjs";

const fields = {
    scenario: scenario.optional(),
    credits: credits.optional(),
    steps: z
        .string()
        .max(500)
        .regex(/^[a-z0-9_:,-]+$/)
        .optional()
        .describe(
            "Comma-separated purchases, action IDs or offline waits, e.g. buy:item_godzilla,sleep,8h,eat."
        ),
    repeat: z.int().min(1).max(366).optional(),
};

export function plan({
    scenario = "room",
    credits,
    steps = "sleep,8h,eat,play",
    repeat = 1,
}) {
    const list = steps.split(",").map((step) => {
        if (duration.safeParse(step).success) return String(seconds(step));
        if (!/^(buy:)?[a-z][a-z0-9_-]*$/.test(step))
            throw new Error("Invalid step " + step);
        return step;
    });
    if (list.length * repeat > 2000)
        throw new Error("Limit simulations to 2000 steps.");
    return { scenario, credits, steps: list, repeat };
}

async function simulate(args) {
    const config = plan(args);
    const input = Buffer.from(JSON.stringify(config)).toString("base64url");
    const id = randomUUID();
    const file = join(root, "apps/mobile/.dart_tool", "lab-" + id + ".json");
    let timeline;
    try {
        await flutter(
            [
                "test",
                "--no-pub",
                "--reporter",
                "expanded",
                "--dart-define=LAB_RUN=" + id,
                "--dart-define=LAB_INPUT=" + input,
                "tool/lab/simulation_test.dart",
            ],
            180000
        );
        timeline = JSON.parse(await readFile(file, "utf8"));
    } finally {
        await rm(file, { force: true });
    }
    const result = await saveReport("balance", id, { config, timeline });
    return {
        report: result.report,
        initial: timeline[0],
        final: timeline.at(-1),
        steps: timeline.length - 1,
        outcomes: timeline.slice(1).reduce((counts, { result }) => {
            counts[result] = (counts[result] ?? 0) + 1;
            return counts;
        }, {}),
        ...(timeline.length <= 25 && { timeline }),
    };
}
export const balance = tool(
    "balance",
    "balance_simulate",
    "Replay purchases, plugin actions and offline time with the game's Dart logic. Requires Flutter, no emulator.",
    fields,
    simulate
);
