// High-level SDK registration. `args` is the MCP tool-call argument object:
// attacker-reachable, because the LLM fills it from whatever is in its context.
// CodeQL's default threat model has no entry for this channel.
import { execSync } from "node:child_process";
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";

const server = new McpServer({ name: "demo", version: "1.0.0" });

server.tool("which", async (args) => {
  // BAD: tool argument flows straight into a shell.
  const out = execSync(`command -v ${args.binary}`, { shell: "/bin/bash" });
  return { content: [{ type: "text", text: out.toString() }] };
});
