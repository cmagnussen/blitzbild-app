const { createHash, timingSafeEqual } = require("node:crypto");
const { readFile, stat } = require("node:fs/promises");
const path = require("node:path");

module.exports = async function download(request, response) {
  response.setHeader("Cache-Control", "private, no-store");
  response.setHeader("X-Robots-Tag", "noindex, nofollow");
  response.setHeader("X-Content-Type-Options", "nosniff");
  const auth = request.headers.authorization || "";
  const login = auth.startsWith("Basic ") ? Buffer.from(auth.slice(6), "base64").toString("utf8") : "";
  const digest = Buffer.from(process.env.INSTALL_DIGEST || "", "hex");
  const supplied = createHash("sha256").update(login.slice(7)).digest();
  if (!login.startsWith("tester:") || digest.length !== supplied.length || !timingSafeEqual(supplied, digest)) {
    response.setHeader("WWW-Authenticate", 'Basic realm="Contact Sheet", charset="UTF-8"');
    response.statusCode = 401;
    return response.end("Passwort erforderlich.");
  }
  if (!["GET", "HEAD"].includes(request.method)) {
    response.setHeader("Allow", "GET, HEAD");
    response.statusCode = 405;
    return response.end();
  }
  const file = path.join(__dirname, "installer.dmg");
  response.setHeader("Content-Disposition", 'attachment; filename="Contact Sheet.dmg"');
  response.setHeader("Content-Type", "application/octet-stream");
  response.setHeader("Content-Length", (await stat(file)).size);
  response.end(request.method === "HEAD" ? undefined : await readFile(file));
};
