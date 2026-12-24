import { z } from "zod";
import { build, launch, labId, request } from "./bridge.mjs";
import {
    credits,
    duration,
    label,
    live,
    scenario,
    seconds,
    stat,
} from "./schema.mjs";

export const game = [
    live(
        "game install",
        "game_install",
        "Build and launch the isolated debug lab. Replaces only the lab APK.",
        {},
        build
    ),
    live(
        "game launch",
        "game_launch",
        "Bring the installed lab to the foreground.",
        {},
        launch
    ),
    live(
        "game close",
        "game_close",
        "Stop only the debug lab, discarding temporary state.",
        {},
        async (target) => {
            await target(["shell", "am", "force-stop", labId]);
            return { closed: true };
        }
    ),
    live(
        "game state",
        "game_get_state",
        "Inspect lab game, settings, clock and enabled buttons.",
        {},
        (t) => request(t, "state")
    ),
    live(
        "game errors",
        "game_get_errors",
        "Last 20 lab runtime errors since scenario load.",
        {},
        (t) => request(t, "errors")
    ),
    live(
        "game logs",
        "game_logs",
        "Recent lab process logs.",
        {},
        async (t) => {
            const pid = await t(["shell", "pidof", labId]);
            if (!/^\d+$/.test(pid)) throw new Error("No running lab process.");
            return {
                logs: await t(["logcat", "-d", "--pid=" + pid, "-t", "100"]),
            };
        }
    ),
    live(
        "game plugins",
        "game_inspect_plugins",
        "List resolved plugins, actions, palettes and catalog.",
        {},
        (t) => request(t, "plugins")
    ),
    live(
        "game scenario",
        "game_load_scenario",
        "Load an isolated fixture, optionally with a palette ID.",
        { name: scenario, palette: label.optional() },
        (t, a) => request(t, "scenario", a),
        ["name"]
    ),
    live(
        "game reset",
        "game_reset",
        "Reset only the in-memory lab save to initial shop.",
        {},
        (t) => request(t, "reset")
    ),
    live(
        "game stats",
        "game_set_stats",
        "Replace active lab companion meters and reload.",
        { energy: stat, happiness: stat, hunger: stat },
        (t, a) => {
            if (!Object.keys(a).length)
                throw new Error("Specify --energy, --hunger or --happiness.");
            return request(t, "stats", a);
        }
    ),
    live(
        "game credits",
        "game_set_credits",
        "Set the lab balance and reload.",
        { amount: credits },
        (t, a) => request(t, "credits", a),
        ["amount"]
    ),
    live(
        "game time advance",
        "game_advance_time",
        "Simulate offline time then reload, e.g. 8h or 30s. Use resume to preserve live state and settle sleep on resume.",
        { duration, resume: z.boolean().optional() },
        (t, a) =>
            request(t, "advance", {
                seconds: seconds(a.duration),
                resume: a.resume,
            }),
        ["duration"]
    ),
    live(
        "game time set",
        "game_set_time",
        "Change displayed room time only, HH:MM.",
        { time: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/) },
        (t, { time }) => {
            const [h, m] = time.split(":").map(Number);
            return request(t, "set", { minute: h * 60 + m });
        },
        ["time"]
    ),
];
