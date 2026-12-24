import { existsSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join, relative, resolve } from "node:path";
import { root } from "../emulator/adb.mjs";

const read = (file) => readFileSync(file, "utf8");

export function actionDrift(markdown, manifest) {
    const errors = [];
    const seen = new Set();
    for (const section of markdown.split(/^### Action \d+:/m).slice(1)) {
        const id = section.match(/Plugin ID\*\*: .*?'(\w+)'/)?.[1];
        const action = manifest.actions.find(
            (a) => a.id === id && a.is_enabled
        );
        if (!action) {
            errors.push("Unknown or disabled action " + id);
            continue;
        }
        seen.add(id);
        function check(key, expected, actual) {
            if (expected !== actual)
                errors.push(
                    id +
                        "." +
                        key +
                        " documented " +
                        expected +
                        ", manifest " +
                        actual
                );
        }
        check(
            "destination",
            section.match(/Target Scenario\*\*: .(\w+)/)?.[1],
            action.target_scenario_id
        );
        for (const stat of ["hunger", "energy", "happiness"]) {
            if (id === "sleep" && stat === "energy") continue;
            const delta = section.match(
                new RegExp(stat + "\\*\\*: \\$([+-]?\\d+)", "i")
            )?.[1];
            check(stat, Number(delta), action.parameters[stat + "_delta"]);
        }
        if (id === "play")
            check(
                "min_energy",
                Number(section.match(/Energy < (\d+)/)?.[1]),
                action.parameters.min_energy
            );
        if (id !== "sleep")
            check(
                "duration_ms",
                1000 * Number(section.match(/Duration\*\*: \$([\d.]+)/)?.[1]),
                action.parameters.duration_ms
            );
    }
    for (const action of manifest.actions) {
        if (
            action.is_enabled &&
            action.action_type === "USER_TRIGGERED" &&
            !seen.has(action.id)
        )
            errors.push("Undocumented action " + action.id);
    }
    return errors;
}

export function checkDocs(commands) {
    const docs = join(root, "Documentation");
    const files = readdirSync(docs, { recursive: true }).filter((f) =>
        f.endsWith(".md")
    );
    let links = 0;
    const errors = [];
    for (const file of files) {
        const source = read(join(docs, file)).replace(/```[\s\S]*?```/g, "");
        for (const [, ref] of source.matchAll(
            /\]\(([^) #:\n]+)(?:#[^)]*)?\)/g
        )) {
            const path = resolve(docs, dirname(file), ref);
            links++;
            if (relative(root, path).startsWith("..") || !existsSync(path))
                errors.push(file + " missing " + ref);
        }
    }
    const manifest = JSON.parse(
        read(join(root, "apps/mobile/assets/manifests/default_manifest.json"))
    );
    errors.push(
        ...actionDrift(
            read(join(docs, "Features/01-core-kaiju-actions.md")),
            manifest
        )
    );
    const guide = read(join(docs, "DevOps/04-game-lab.md"));
    const { scripts } = JSON.parse(read(join(root, "package.json")));
    for (const { cli, name } of commands) {
        if (!scripts[cli.split(" ")[0]])
            errors.push("Missing script for " + cli);
        if (
            !guide.includes("`" + name + "`") ||
            !guide.includes("`pnpm " + cli + "`")
        )
            errors.push("Update lab reference for " + name);
    }
    return {
        passed: errors.length === 0,
        errors,
        files: files.length,
        links,
        commands: commands.length,
    };
}
