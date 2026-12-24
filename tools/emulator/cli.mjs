import { parseArgs } from "node:util";
import { commands } from "./commands.mjs";
import { save } from "./screenshots.mjs";

function positional(command) {
    return Object.keys(command.inputSchema.shape).filter(
        (name) => !["serial", "avd", "capture", "headless"].includes(name)
    );
}

function help() {
    console.log("pnpm emu <command> [args] [--serial emulator-N] [--capture]");
    for (const [name, command] of Object.entries(commands)) {
        console.log(
            [name, ...positional(command)].join(" ").padEnd(24),
            command.description
        );
    }
    console.log(
        "start accepts --avd NAME and --headless. Use pixel coordinates or percentages like 50%."
    );
}

async function main() {
    const {
        values,
        positionals: [name, ...args],
    } = parseArgs({
        allowPositionals: true,
        options: {
            serial: { type: "string" },
            avd: { type: "string" },
            headless: { type: "boolean" },
            capture: { type: "boolean" },
            help: { type: "boolean" },
        },
    });
    if (!name || name === "help" || values.help) return help();
    if (!Object.hasOwn(commands, name))
        throw new Error("Unknown command. Run pnpm emu help.");
    const command = commands[name];
    const fields = positional(command);
    if (fields.length !== args.length) {
        throw new Error("Usage: pnpm emu " + [name, ...fields].join(" "));
    }
    fields.forEach((key, index) => {
        const value = args[index];
        values[key] =
            !["text", "key"].includes(key) && /^\d+$/.test(value)
                ? Number(value)
                : value;
    });
    const { png, ...result } = await command.run(
        command.inputSchema.parse(values)
    );
    if (png) result.path = await save(png, result.serial);
    console.log(JSON.stringify(result, null, 2));
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
