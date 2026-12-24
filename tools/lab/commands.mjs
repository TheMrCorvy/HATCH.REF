import { game } from "./game.mjs";
import { visual } from "./visual.mjs";
import { perf } from "./perf.mjs";
import { playtest } from "./playtest.mjs";
import { balance } from "./balance.mjs";
import { checkDocs } from "./docs.mjs";
import { tool } from "./schema.mjs";

export const labTools = [
    ...game,
    ...visual,
    ...perf,
    playtest,
    balance,
    tool(
        "docs:check",
        "docs_check",
        "Check local documentation links, action specifications and lab command coverage.",
        {},
        () => checkDocs(labTools)
    ),
];
