import { setTimeout as wait } from "node:timers/promises";
import { adb, device } from "../tools/emulator/adb.mjs";
import { androidReady, start } from "../tools/emulator/devices.mjs";

async function androidTarget() {
    const list = await adb(["devices"]);
    const serial = list.match(/^(\S+)\s+device$/m)?.[1];
    if (!serial) {
        console.error(
            "Cold booting the Android emulator. Waiting for Android services..."
        );
        return start({});
    }

    const target = device(serial);
    if (!(await androidReady(target))) {
        console.error(
            "Waiting for Android package and window services on " + serial
        );
        const deadline = Date.now() + 30000;
        do {
            await wait(1500);
            if (await androidReady(target)) return { serial };
        } while (Date.now() < deadline);
        const hint = serial.startsWith("emulator-")
            ? "Close the emulator and run pnpm start again for a cold boot."
            : "Check the connected Android device and try again.";
        throw new Error(
            "Android services unavailable on " + serial + ". " + hint
        );
    }
    return { serial };
}

try {
    console.log(JSON.stringify(await androidTarget()));
} catch (error) {
    console.error(error.message);
    process.exitCode = 1;
}
