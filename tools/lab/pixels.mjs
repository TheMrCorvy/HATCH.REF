import { PNG } from "pngjs";

export function diff(current, baseline) {
    const a = PNG.sync.read(current);
    const b = PNG.sync.read(baseline);
    const { width, height } = a;
    if (width !== b.width || height !== b.height)
        throw new Error("Baseline dimensions differ.");
    const out = new PNG({ width, height });
    let changed = 0;
    for (let i = 0; i < a.data.length; i += 4) {
        if (a.data.readUInt32BE(i) !== b.data.readUInt32BE(i)) {
            changed++;
            out.data.writeUInt32BE(0xff0066ff, i);
        } else {
            const grey = 35 + Math.floor(a.data[i + 1] * 0.32);
            out.data.fill(grey, i, i + 3);
            out.data[i + 3] = 255;
        }
    }
    return { changed, total: width * height, png: PNG.sync.write(out) };
}
