// Low-level SDK registration. `request.params.arguments` is the tool-call payload.
import fs from "node:fs";
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { CallToolRequestSchema } from "@modelcontextprotocol/sdk/types.js";

const server = new Server({ name: "demo", version: "1.0.0" });

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  // BAD: tool argument used as a filesystem path with no containment check.
  const body = fs.readFileSync(request.params.arguments.path, "utf8");
  return { content: [{ type: "text", text: body }] };
});
