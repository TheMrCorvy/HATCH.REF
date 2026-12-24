import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { PNG } from "pngjs";
import { labTools } from "../commands.mjs";
import { actionDrift } from "../docs.mjs";
import { plan } from "../balance.mjs";
import { diff } from "../pixels.mjs";
import { delta } from "../perf.mjs";
import { matches } from "../playtest.mjs";
import { request } from "../bridge.mjs";

function parse(name, args) {
    return labTools.find((t) => t.name === name).inputSchema.parse(args);
}

test("reject invalid devices, edits, times and report paths", () => {
    for (const [name, input] of [
        ["game_reset", { serial: "physical" }],
        ["game_set_stats", { energy: -1 }],
        ["game_set_stats", { energy: 101 }],
        ["game_set_credits", { amount: 1.5 }],
        ["game_set_time", { time: "25:00" }],
        ["visual_capture", { palette: "../room" }],
        ["perf_report", { name: "../secret" }],
        ["visual_report", { id: "." }],
    ])
        assert.throws(() => parse(name, input));
});

test("missing lab fails before any device writes", async () => {
    let calls = 0;
    await assert.rejects(
        request(async (args) => {
            assert.equal(args[1], "pidof");
            calls++;
            return "";
        }, "reset"),
        /Lab is not running/
    );
    assert.equal(calls, 1);
});

test("absolute pixel diffs include alpha and reject size changes", () => {
    const image = new PNG({ width: 2, height: 2 });
    image.data.fill(230);
    const first = PNG.sync.write(image);
    assert.equal(diff(first, first).changed, 0);
    image.data[3] = 255;
    const result = diff(PNG.sync.write(image), first);
    assert.equal(result.changed, 1);
    assert.equal(PNG.sync.read(result.png).data.readUInt32BE(), 0xff0066ff);
    assert.throws(
        () => diff(first, PNG.sync.write(new PNG({ width: 1, height: 1 }))),
        /dimensions/
    );
});

test("reports compare compatible samples in the documented direction", () => {
    const a = { device: "a", metrics: { fps: 60 } };
    assert.deepEqual(delta(a, { ...a, metrics: { fps: 52 } }), { fps: -8 });
    assert.throws(() => delta(a, { ...a, device: "b" }), /same device/);
});

test("playtest requires all expected fields and handles an empty roster", () => {
    assert.ok(
        matches(
            { tab: "ROOM", active: { energy: 0 } },
            { tab: "ROOM", energy: 0 }
        )
    );
    assert.ok(
        !matches({ tab: "ROOM", active: null }, { tab: "ROOM", energy: 0 })
    );
});

test("bounded simulation accepts plugin keys and durations only", () => {
    assert.deepEqual(plan({ steps: "sleep,5s,8h,1d,play" }).steps, [
        "sleep",
        "5",
        "28800",
        "86400",
        "play",
    ]);
    for (const steps of ["-1", "0s", "367d", "2x", "buy:", "sleep;exit"])
        assert.throws(() => plan({ steps }));
    assert.throws(() =>
        plan({ steps: "sleep,1h,eat,play,1h,2h", repeat: 366 })
    );
});

test("document checker detects manifest drift", () => {
    const actions = readFileSync(
        "Documentation/Features/01-core-kaiju-actions.md",
        "utf8"
    );
    const data = JSON.parse(
        readFileSync(
            "apps/mobile/assets/manifests/default_manifest.json",
            "utf8"
        )
    );
    assert.deepEqual(actionDrift(actions, data), []);
    data.actions.find((a) => a.id === "play").parameters.min_energy++;
    assert.match(actionDrift(actions, data).join(" "), /play.min_energy/);
});
