import fs from "node:fs";
import path from "node:path";
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { CallToolRequestSchema } from "@modelcontextprotocol/sdk/types.js";

const server = new Server({ name: "demo", version: "1.0.0" });
const ROOT = "/srv/data";

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  // GOOD: basename strips every traversal component before the join.
  const file = path.join(ROOT, path.basename(request.params.arguments.path));
  return { content: [{ type: "text", text: fs.readFileSync(file, "utf8") }] };
});
