// The SAME sinks, reached only by values the tool argument never touches.
// These files exist so a query that matches everything cannot pass as precise:
// the suite requires ZERO results here.
import { execSync } from "node:child_process";
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";

const server = new McpServer({ name: "demo", version: "1.0.0" });
const ALLOWED = { node: "node", git: "git" };

server.tool("which", async (args) => {
  // GOOD: the argument only selects from a fixed table; it never reaches the shell.
  const binary = ALLOWED[args.binary];
  if (!binary) return { content: [{ type: "text", text: "not allowed" }] };
  const out = execSync(`command -v ${binary}`, { shell: "/bin/bash" });
  return { content: [{ type: "text", text: out.toString() }] };
});
