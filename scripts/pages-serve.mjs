// Serves an exported site as GitHub Pages does: plain files under a base path, gzip, a part
// of a file for whoever asks for one (Safari plays no sound without), and 404.html for every
// other address.
//
//   node scripts/pages-serve.mjs DIR [--base /mojaui] [--port 4182]

import { createServer } from "node:http"
import { readFile, stat } from "node:fs/promises"
import { extname, join, normalize, resolve } from "node:path"
import { gzipSync } from "node:zlib"

const [dir, ...rest] = process.argv.slice(2)
const option = (name, other) => { const i = rest.indexOf(name); return i < 0 ? other : rest[i + 1] }
const root = resolve(dir), base = option("--base", "/mojaui").replace(/\/$/, ""), port = Number(option("--port", 4182))

const types = {
  ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8", ".xml": "application/xml", ".txt": "text/plain; charset=utf-8",
  ".md": "text/markdown; charset=utf-8", ".ex": "text/plain; charset=utf-8", ".webp": "image/webp", ".png": "image/png",
  ".svg": "image/svg+xml", ".ico": "image/x-icon", ".woff2": "font/woff2", ".wav": "audio/wav",
}
const packed = new Map()

const find = async (path) => {
  const file = normalize(join(root, path))
  if (!file.startsWith(root)) return null
  const there = await stat(file).catch(() => null)
  if (there?.isDirectory()) return path.endsWith("/") ? find(path + "index.html") : { to: path + "/" }
  return there ? { file, stamp: there.mtimeMs } : null
}

createServer(async (request, response) => {
  const url = new URL(request.url, "http://localhost")
  const path = decodeURIComponent(url.pathname)
  const inside = path === base || path.startsWith(base + "/")
  let found = inside ? await find(path.slice(base.length) || "") : null
  if (path === base && base) found = { to: "/" }
  if (found?.to) return response.writeHead(301, { location: base + found.to + url.search }).end()
  const status = found ? 200 : 404
  found ??= { file: join(root, "404.html"), stamp: 0 }

  const type = types[extname(found.file)] ?? "application/octet-stream"
  const headers = { "content-type": type, "cache-control": "max-age=600" }
  let body = await readFile(found.file).catch(() => Buffer.from("Not found"))
  if (/text|json|xml|svg/.test(type) && /gzip/.test(request.headers["accept-encoding"] ?? "")) {
    const key = found.file + found.stamp
    if (!packed.has(key)) packed.set(key, gzipSync(body))
    body = packed.get(key)
    headers["content-encoding"] = "gzip"
  }
  const part = found && !headers["content-encoding"] && /^bytes=(\d+)-(\d*)$/.exec(request.headers.range ?? "")
  headers["accept-ranges"] = "bytes"
  if (status === 200 && part && Number(part[1]) < body.length) {
    const from = Number(part[1]), to = Math.min(part[2] ? Number(part[2]) : Infinity, body.length - 1)
    headers["content-range"] = `bytes ${from}-${to}/${body.length}`
    return response.writeHead(206, headers).end(body.subarray(from, to + 1))
  }
  response.writeHead(status, headers).end(request.method === "HEAD" ? undefined : body)
}).listen(port, () => console.log(`${root} on http://localhost:${port}${base}/`))
