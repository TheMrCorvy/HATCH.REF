import { z } from "zod";
import { device } from "../emulator/adb.mjs";
import { ready } from "../emulator/devices.mjs";

export const label = z.string().regex(/^[a-z][a-z0-9_-]{0,47}$/);
export const scenario = z.enum([
    "room",
    "fresh",
    "sleeping-kaiju",
    "insufficient-credits",
    "city",
    "roster",
]);
export const duration = z.string().regex(/^[1-9]\d{0,6}[smhd]$/);
export const stat = z.int().min(0).max(100).optional();
export const credits = z.int().min(0).max(1000000);

export function seconds(value) {
    const amount =
        Number(value.slice(0, -1)) *
        { s: 1, m: 60, h: 3600, d: 86400 }[value.at(-1)];
    if (amount > 366 * 86400)
        throw new Error("Advance at most 366 days per request.");
    return amount;
}

export function tool(cli, name, description, fields, run, positional = []) {
    return {
        cli,
        name,
        description,
        inputSchema: z.strictObject(fields),
        run,
        positional,
    };
}

export function live(cli, name, description, fields, run, positional) {
    const serial = z
        .string()
        .regex(/^emulator-\d+$/)
        .optional();
    return tool(
        cli,
        name,
        description,
        { ...fields, serial },
        async ({ serial, ...args }) => {
            const id = await ready(serial);
            return { serial: id, ...(await run(device(id), args)) };
        },
        positional
    );
}
