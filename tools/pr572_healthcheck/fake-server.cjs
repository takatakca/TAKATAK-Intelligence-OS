// Fake app server for testing the container healthcheck script (local only).
const http = require("http");
const mode = process.argv[2]; const port = Number(process.argv[3]);
http.createServer((req, res) => {
  const send = (code, body, type = "application/json") => { res.writeHead(code, { "content-type": type }); res.end(body); };
  if (req.url !== "/api/health/live") return send(404, '{"error":"not found"}');
  if (mode === "alive") return send(200, '{"alive":true}');
  if (mode === "dead") return send(200, '{"alive":false}');
  if (mode === "503") return send(503, '{"alive":true}');
  if (mode === "html") return send(200, "<html>ok</html>", "text/html");
  if (mode === "slow") return setTimeout(() => send(200, '{"alive":true}'), 7000);
  if (mode === "alive-db-down") return send(200, '{"alive":true,"checks":{"database":"unavailable","supabase":"unavailable"}}');
}).listen(port, "127.0.0.1", () => console.log("listening"));
