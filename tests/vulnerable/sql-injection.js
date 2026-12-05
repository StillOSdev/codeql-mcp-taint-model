// registerTool form. Same source class, SQL sink.
import mysql from "mysql";
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";

const db = mysql.createConnection({ host: "localhost", user: "u", database: "d" });
const server = new McpServer({ name: "demo", version: "1.0.0" });

server.registerTool("lookup", { description: "find a row" }, async (args) => {
  // BAD: tool argument concatenated into SQL.
  const rows = await db.query("SELECT * FROM items WHERE id = '" + args.id + "'");
  return { content: [{ type: "text", text: JSON.stringify(rows) }] };
});
