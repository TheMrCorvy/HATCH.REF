import { McpServer } from "@modelcontextprotocol/server";
import { serveStdio } from "@modelcontextprotocol/server/stdio";
import { commands } from "./commands.mjs";
import { labTools } from "../lab/commands.mjs";

serveStdio(() => {
    const server = new McpServer({ name: "emulator", version: "1.0.0" });
    for (const { name, description, inputSchema, run } of [
        ...Object.values(commands),
        ...labTools,
    ]) {
        server.registerTool(
            name,
            { description, inputSchema },
            async (args) => {
                try {
                    const { png, ...result } = await run(args);
                    const content = [
                        { type: "text", text: JSON.stringify(result) },
                    ];
                    if (png)
                        content.push({
                            type: "image",
                            mimeType: "image/png",
                            data: png.toString("base64"),
                        });
                    return { content, isError: result.passed === false };
                } catch (error) {
                    return {
                        isError: true,
                        content: [{ type: "text", text: error.message }],
                    };
                }
            }
        );
    }
    return server;
});
