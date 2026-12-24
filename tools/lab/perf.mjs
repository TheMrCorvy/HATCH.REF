import { z } from "zod";
import { request } from "./bridge.mjs";
import { label, live, tool } from "./schema.mjs";
import { saveReport, readReport } from "./reports.mjs";

async function record(target, { name = "sample", seconds = 5 }) {
    const rate = Number(await target(["shell", "getconf", "CLK_TCK"]));
    if (!(rate > 0))
        throw new Error("Android clock tick frequency unavailable.");
    const device = await target(["shell", "getprop", "ro.build.fingerprint"]);
    const size = await target(["shell", "wm", "size"]);
    const before = await request(target, "state");
    const metrics = await request(target, "profile", { seconds });
    metrics.cpuPercent = (100 * metrics.cpuTicks) / (rate * metrics.seconds);
    metrics.overBudgetPercent = (100 * metrics.overBudget) / metrics.frames;
    return saveReport("perf", name, {
        name,
        mode: "debug",
        device,
        size,
        tab: before.tab,
        scene: before.active?.activeScenarioId,
        seconds,
        metrics,
    });
}

export function delta(a, b) {
    const keys = ["mode", "device", "size", "tab", "scene", "seconds"];
    if (
        keys.some((k) => a[k] !== b[k]) ||
        a.metrics.refreshHz !== b.metrics.refreshHz
    )
        throw new Error(
            "Compare the same device configuration, screen and sample duration."
        );
    return Object.fromEntries(
        Object.entries(b.metrics).map(([key, value]) => [
            key,
            value - a.metrics[key],
        ])
    );
}

async function compare({ before, after }) {
    const a = await readReport("perf", before),
        b = await readReport("perf", after);
    return { before: a, after: b, change: delta(a, b) };
}
export const perf = [
    live(
        "perf record",
        "perf_record",
        "Sample lab CPU, resident memory and Flutter frame times on the current screen.",
        { name: label.optional(), seconds: z.int().min(1).max(60).optional() },
        record
    ),
    tool(
        "perf compare",
        "perf_compare",
        "Compare two named recordings. Change is after minus before.",
        { before: label, after: label },
        compare,
        ["before", "after"]
    ),
    tool(
        "perf report",
        "perf_report",
        "Read a named or latest lab recording.",
        { name: label.optional() },
        ({ name }) => readReport("perf", name)
    ),
];
