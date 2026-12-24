import { mkdir, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { randomUUID } from "node:crypto";
import { root } from "./adb.mjs";

export async function screen(target) {
    const png = await target(["exec-out", "screencap", "-p"], 15000, "buffer");
    if (
        png.length < 24 ||
        png.toString("hex", 0, 8) !== "89504e470d0a1a0a" ||
        png.subarray(-8).toString("hex") !== "49454e44ae426082"
    ) {
        throw new Error(
            "Android did not return a PNG. Check emulator readiness."
        );
    }
    return { png, width: png.readUInt32BE(16), height: png.readUInt32BE(20) };
}

export async function save(png, serial) {
    const dir = join(root, "artifacts/emulator");
    await mkdir(dir, { recursive: true });
    const path = join(
        dir,
        serial + "-" + Date.now() + "-" + randomUUID() + ".png"
    );
    await writeFile(path, png, { flag: "wx" });
    return path;
}
