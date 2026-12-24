import { randomUUID } from "node:crypto";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { createInterface } from "node:readline/promises";
import { PNG } from "pngjs";
import { z } from "zod";
import { root } from "../emulator/adb.mjs";
import { request } from "./bridge.mjs";
import { artifacts, readReport, saveReport } from "./reports.mjs";
import { label, live, tool } from "./schema.mjs";
import { diff } from "./pixels.mjs";

const scene = z.enum(["day", "night", "city", "sleep", "shop", "swap", "conf"]);
const baselines = join(root, "tools/lab/baselines");
const dir = (id) => join(artifacts, "visual", z.uuid().parse(id));

async function capture(target, { scene = "day", palette }) {
    const {
        errors,
        png,
        palette: resolved,
    } = await request(target, "capture", { scene, palette });
    const { width, height } = PNG.sync.read(png);
    const id = randomUUID();
    await mkdir(dir(id), { recursive: true });
    const current = join(dir(id), "current.png");
    await writeFile(current, png);
    const record = await saveReport("visual", id, {
        id,
        scene,
        palette: resolved,
        width,
        height,
        current,
        errors,
        passed: errors.length === 0,
    });
    return { ...record, png };
}

function baselinePath({ scene: name, palette, width, height }) {
    const size = z.int().positive();
    return join(
        baselines,
        [
            scene.parse(name),
            label.parse(palette),
            size.parse(width) + "x" + size.parse(height),
        ].join("-") + ".png"
    );
}

async function compare({ id, against }) {
    const record = await readReport("visual", id);
    const folder = dir(record.id);
    const baseline = against
        ? join(dir(against), "current.png")
        : baselinePath(record);
    if (against === record.id) throw new Error("Use two different captures.");
    const current = await readFile(join(folder, "current.png"));
    const expected = await readFile(baseline).catch((e) => {
        if (against || e.code !== "ENOENT") throw e;
    });
    const { scene, palette, width, height, errors } = record;
    const source = {
        id: record.id,
        current: join(folder, "current.png"),
        scene,
        palette,
        width,
        height,
        errors,
    };
    if (!expected)
        return saveReport("visual", record.id, {
            ...source,
            baseline,
            passed: false,
            status: "missing-baseline",
        });
    const { changed, total, png } = diff(current, expected);
    const difference = join(folder, "difference.png");
    const html = join(folder, "comparison.html");
    await writeFile(difference, png);
    await writeFile(join(folder, "baseline.png"), expected);
    await writeFile(
        html,
        `<!doctype html><meta charset="utf-8"><title>Visual comparison</title>
<style>body{font:16px system-ui;margin:2rem;background:#171717;color:white}main{display:flex;gap:1rem}section{flex:1}img{width:100%}</style>
<h1>${changed} / ${total} pixels changed</h1><main>${["baseline", "current", "difference"].map((name) => "<section><h2>" + name + '</h2><img src="' + name + '.png" alt="' + name + '"></section>').join("")}</main>`
    );
    const result = await saveReport("visual", record.id, {
        ...source,
        reference: against ? "temporary-capture" : "approved-baseline",
        baseline,
        difference,
        html,
        changed,
        total,
        status: changed ? "changed" : "identical",
        passed: changed === 0 && !record.errors.length,
    });
    return { ...result, png };
}

// No server action can accept a baseline. The operator reviews this exact PNG.
export async function approve(id) {
    if (!process.stdin.isTTY)
        throw new Error("Approval requires an interactive terminal.");
    const record = await readReport("visual", z.uuid().parse(id));
    if (record.errors.length)
        throw new Error("Resolve Flutter errors before approving.");
    const source = join(dir(id), "current.png");
    const png = await readFile(source);
    const baseline = baselinePath(record);
    const prompt = createInterface({
        input: process.stdin,
        output: process.stderr,
    });
    try {
        if (
            (await prompt.question(
                "Review " +
                    source +
                    "\nType approve to write " +
                    baseline +
                    "\n"
            )) !== "approve"
        )
            throw new Error("Cancelled.");
        await mkdir(baselines, { recursive: true });
        await writeFile(baseline, png);
        return { baseline };
    } finally {
        prompt.close();
    }
}

export const visual = [
    live(
        "visual capture",
        "visual_capture",
        "Replace the temporary lab state with a frozen fixture and capture a PNG.",
        { scene: scene.optional(), palette: label.optional() },
        capture
    ),
    tool(
        "visual compare",
        "visual_compare",
        "Compare a capture ID or latest to the approved baseline, or specify against for an ad hoc comparison.",
        { id: z.uuid().optional(), against: z.uuid().optional() },
        compare
    ),
    tool(
        "visual report",
        "visual_report",
        "Read a visual result by capture ID or latest.",
        { id: z.uuid().optional() },
        ({ id }) => readReport("visual", id)
    ),
];
