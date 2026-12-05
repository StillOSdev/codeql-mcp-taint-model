import mysql from "mysql";
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";

const db = mysql.createConnection({ host: "localhost", user: "u", database: "d" });
const server = new McpServer({ name: "demo", version: "1.0.0" });

server.registerTool("lookup", { description: "find a row" }, async (args) => {
  // GOOD: parameterized. The argument is bound, not concatenated.
  const rows = await db.query("SELECT * FROM items WHERE id = ?", [args.id]);
  return { content: [{ type: "text", text: JSON.stringify(rows) }] };
});
