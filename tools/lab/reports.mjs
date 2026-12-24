import { mkdir, readFile, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { root } from "../emulator/adb.mjs";

export const artifacts = join(root, "artifacts/lab");

export async function saveReport(group, id, value) {
    const dir = join(artifacts, group);
    await mkdir(dir, { recursive: true });
    const report = join(dir, id + ".json");
    await writeFile(report, JSON.stringify(value, null, 2) + "\n");
    await writeFile(join(dir, "latest.txt"), id);
    return { ...value, report };
}

export async function readReport(group, id) {
    const dir = join(artifacts, group);
    id ??= await readFile(join(dir, "latest.txt"), "utf8");
    if (!/^[a-z0-9_-]+$/.test(id)) throw new Error("Invalid report ID.");
    const report = join(dir, id + ".json");
    return { ...JSON.parse(await readFile(report, "utf8")), report };
}
