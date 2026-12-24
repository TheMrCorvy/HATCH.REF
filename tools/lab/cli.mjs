import { parseArgs } from "node:util";
import { labTools } from "./commands.mjs";
import { approve } from "./visual.mjs";

function help(group) {
    for (const { cli, description, inputSchema, positional } of labTools) {
        if (cli.split(" ")[0] !== group) continue;
        const options = Object.keys(inputSchema.shape).filter(
            (k) => !positional.includes(k)
        );
        const usage = [
            "pnpm",
            cli,
            ...positional.map((k) => "<" + k + ">"),
            ...options.map(
                (k) => " [--" + k + (k === "resume" ? "" : " VALUE") + "]"
            ),
        ];
        console.log(usage.join(" ") + "\n  " + description);
    }
    if (group === "visual")
        console.log(
            "pnpm visual approve <id>\n  Interactive human review only."
        );
}

async function main([group, ...rest]) {
    if (group === "docs") group = "docs:check";
    if (rest.includes("--help") || rest[0] === "help") return help(group);
    if (group === "visual" && rest[0] === "approve" && rest.length === 2)
        return approve(rest[1]);
    const args = [group, ...rest];
    const command = labTools.find(({ cli }) =>
        cli.split(" ").every((word, i) => args[i] === word)
    );
    if (!command) {
        if (!rest.length) return help(group);
        throw new Error("Unknown command. Run pnpm " + group + " --help.");
    }
    const { cli, positional, inputSchema } = command;
    const options = Object.fromEntries(
        Object.keys(inputSchema.shape)
            .filter((k) => !positional.includes(k))
            .map((k) => [k, { type: k === "resume" ? "boolean" : "string" }])
    );
    const { values, positionals } = parseArgs({
        args: args.slice(cli.split(" ").length),
        options,
        allowPositionals: true,
    });
    if (positionals.length !== positional.length)
        throw new Error("Usage: pnpm " + [cli, ...positional].join(" "));
    positional.forEach((key, i) => (values[key] = positionals[i]));
    for (const key of [
        "amount",
        "hunger",
        "energy",
        "happiness",
        "seconds",
        "repeat",
        "credits",
    ]) {
        if (/^\d+$/.test(values[key])) values[key] = Number(values[key]);
    }
    return command.run(inputSchema.parse(values));
}

try {
    const response = await main(process.argv.slice(2));
    if (response) {
        const { png, ...result } = response;
        console.log(JSON.stringify(result, null, 2));
        if (result.passed === false) process.exitCode = 1;
    }
} catch (error) {
    console.error(JSON.stringify({ error: error.message }));
    process.exitCode = 1;
}
