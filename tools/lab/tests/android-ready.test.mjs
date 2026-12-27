import test from "node:test";
import assert from "node:assert/strict";
import { androidReady } from "../../emulator/devices.mjs";

test("boot complete alone cannot authorize an install into a frozen Android guest", async () => {
    const boot = "1";
    const pkg = "package:/system/framework/framework-res.apk";
    const window = "Physical size: 1080x2400";
    const probe = (...answers) =>
        androidReady(async (args, timeout) => {
            assert.deepEqual(
                args,
                [
                    ["shell", "getprop", "sys.boot_completed"],
                    ["shell", "cmd", "package", "path", "android"],
                    ["shell", "wm", "size"],
                ][3 - answers.length]
            );
            assert.equal(timeout, 4000);
            const result = answers.shift();
            if (result === null) throw new Error("ADB timed out");
            return result;
        });
    assert.equal(await probe(boot, pkg, window), true);
    assert.equal(await probe("0", pkg, window), false);
    assert.equal(await probe(boot, null, window), false);
    assert.equal(
        await probe(boot, "Can't find service: package", window),
        false
    );
    assert.equal(await probe(boot, pkg, ""), false);
    assert.equal(await probe(boot, pkg, null), false);
});
