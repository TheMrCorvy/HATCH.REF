import { spawn } from "node:child_process";
import { createInterface } from "node:readline";
import test from "node:test";
import assert from "node:assert/strict";
import { labTools } from "../commands.mjs";
import { commands } from "../../emulator/commands.mjs";

test(
    "a generic stdio client can discover both toolsets and run a host check",
    { timeout: 15000 },
    async (t) => {
        const server = spawn(process.execPath, ["tools/emulator/server.mjs"], {
            windowsHide: true,
            stdio: ["pipe", "pipe", "inherit"],
        });
        t.after(() => server.kill());
        const lines = createInterface({ input: server.stdout })[
            Symbol.asyncIterator
        ]();
        const send = (method, params, id) =>
            server.stdin.write(
                JSON.stringify({ jsonrpc: "2.0", method, params, id }) + "\n"
            );
        const receive = async () =>
            JSON.parse((await lines.next()).value).result;
        send(
            "initialize",
            {
                protocolVersion: "2025-11-25",
                capabilities: {},
                clientInfo: { name: "test", version: "1" },
            },
            1
        );
        assert.equal((await receive()).serverInfo.name, "emulator");
        send("notifications/initialized", {});
        send("tools/list", {}, 2);
        const names = (await receive()).tools.map((t) => t.name);
        const expected = [...Object.values(commands), ...labTools].map(
            (t) => t.name
        );
        assert.deepEqual(names.sort(), expected.sort());
        assert.equal(new Set(names).size, names.length);
        assert.ok(!names.includes("visual_approve"));
        send("tools/call", { name: "docs_check", arguments: {} }, 3);
        const result = await receive();
        assert.ok(JSON.parse(result.content[0].text).passed);
    }
);
