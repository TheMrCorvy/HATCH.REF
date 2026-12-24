import { setTimeout as wait } from "node:timers/promises";
import { z } from "zod";
import { device, install } from "./adb.mjs";
import { devices, doctor, ready, start, stop } from "./devices.mjs";
import { gesture, key, launch, logs, type, ui } from "./controls.mjs";
import { screen } from "./screenshots.mjs";

const serial = z
    .string()
    .regex(/^emulator-\d+$/)
    .optional();
const capture = z
    .boolean()
    .optional()
    .describe("Include a screenshot after the action.");
const coord = z
    .union([z.int().nonnegative(), z.string().regex(/^\d{1,3}(\.\d+)?%$/)])
    .describe("Pixel from top left or percentage such as 50%.");
const point = { x: coord, y: coord };
const ms = z.int().min(1).max(10000);

function command(name, description, fields, run) {
    return { name, description, inputSchema: z.strictObject(fields), run };
}

function onDevice(name, description, run, fields, canCapture = true) {
    const schema = { ...fields, serial, ...(canCapture && { capture }) };
    return command(name, description, schema, async (args) => {
        const id = await ready(args.serial);
        const target = device(id);
        const result = await run(target, args);
        const response = { serial: id, ...result };
        if (args.capture) {
            await wait(500);
            try {
                Object.assign(response, await screen(target));
            } catch (error) {
                response.captureError = error.message;
            }
        }
        return response;
    });
}

export const commands = {
    doctor: command(
        "emulator_doctor",
        "Check Android and Flutter tooling.",
        {},
        doctor
    ),
    devices: command(
        "emulator_devices",
        "List configured and connected emulators.",
        {},
        devices
    ),
    start: command(
        "emulator_start",
        "Start or reuse an emulator. If started is true, keep session and call emulator_stop when work ends.",
        {
            serial,
            avd: z.string().min(1).optional(),
            headless: z
                .boolean()
                .optional()
                .describe("Boot without a window or audio."),
        },
        start
    ),
    stop: command(
        "emulator_stop",
        "Shut down only the emulator you started, using its original session from emulator_start.",
        { session: z.string().regex(/^emulator-\d+:\d+$/) },
        stop
    ),
    install: onDevice(
        "app_install",
        "Build and install the game debug APK, retaining saves.",
        install,
        {},
        false
    ),
    launch: onDevice("app_launch", "Open the installed game.", launch),
    screenshot: onDevice(
        "emulator_screenshot",
        "Capture the display as PNG with pixel dimensions.",
        screen,
        {},
        false
    ),
    tap: onDevice("emulator_tap", "Tap a point.", gesture, point),
    swipe: onDevice(
        "emulator_swipe",
        "Swipe from x,y to x2,y2 over ms milliseconds.",
        gesture,
        {
            ...point,
            x2: coord,
            y2: coord,
            ms,
        }
    ),
    hold: onDevice(
        "emulator_long_press",
        "Hold a point for ms milliseconds.",
        gesture,
        { ...point, ms }
    ),
    type: onDevice(
        "emulator_type",
        "Type basic ASCII in the focused field.",
        type,
        {
            text: z
                .string()
                .min(1)
                .max(256)
                .regex(/^[A-Za-z0-9 .,!?@_+-]+$/),
        }
    ),
    key: onDevice("emulator_key", "Send an Android key.", key, {
        key: z.enum([
            "BACK",
            "HOME",
            "ENTER",
            "DEL",
            "TAB",
            "DPAD_UP",
            "DPAD_DOWN",
            "DPAD_LEFT",
            "DPAD_RIGHT",
            "DPAD_CENTER",
        ]),
    }),
    ui: onDevice(
        "emulator_ui",
        "Read visible accessibility nodes as XML.",
        ui,
        {},
        false
    ),
    logs: onDevice(
        "app_logs",
        "Read recent game process logs.",
        logs,
        {},
        false
    ),
};
