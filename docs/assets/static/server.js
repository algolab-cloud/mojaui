// The server's side of LiveView's socket, in the page. LiveView's own client talks to it as to
// any other, and `Phoenix.LiveView.Channel`, compiled, answers. No connection leaves the page.

import { A, atomName, NIL, T, arr, EMap, mnew, mget, entries, err, utf8, unbytes, show } from "./term.js"
import { $, native } from "./runtime.js"
import { toJS, fromJS } from "./natives.js"
import { Process, Server, Wait, send } from "./process.js"

const OK = A("ok"), ERROR = A("error"), nil = A("nil")
const CHANNEL = A("Elixir.Phoenix.LiveView.Channel"), UPLOAD = A("Elixir.Phoenix.LiveView.UploadChannel")
const ENDPOINT = A("Elixir.MojaUIDocsWeb.Endpoint"), WIRE = A("moja_wire")

// The page: its address, its views and the data that came with it. Set by `start`.
export const site = { page: null, html: null, title: null, base: "", session: null, files: {}, flash: null }

// --- terms that travel -----------------------------------------------------------------------

// The form in which the export writes a term into a page (MojaUIDocs.Static.Export.pack/1).
// `true`, `false` and whole numbers are themselves.
export const unpack = (x) => {
  if (typeof x === "string") return utf8.from(x)
  if (x === null) return nil
  if (!Array.isArray(x)) return x
  const [kind, ...rest] = x
  switch (kind) {
    case "a": return A(rest[0])
    case "f": return $.flt(rest[0])
    case "l": return T(rest.map(unpack))
    case "t": return rest.map(unpack)
    case "m": return mnew(rest.map(unpack))
  }
  throw new Error("not a term: " + kind)
}

// Files that the page's code reads. The first call asks for the file and the handler waits.
const files = new Map()
const read = (path, parse) => {
  const known = files.get(path)
  if (known && "value" in known) return known.value
  if (known?.error) throw err([A("enoent"), utf8.from(path)])
  const entry = known ?? {}
  if (!known) {
    files.set(path, entry)
    entry.promise = fetch(site.base + "/" + (site.files[path] ?? path)).then(async (r) => {
      if (r.ok) entry.value = parse(await r.text())
      else entry.error = true
    }, () => files.delete(path))
  }
  throw new Wait(entry.promise, true)
}
native("Elixir.MojaUIDocs.Static.Browser", {
  "page/0": () => site.page,
  "file/1": (path) => read(utf8.to(path), utf8.from),
  "data/1": (path) => read(utf8.to(path), (text) => unpack(JSON.parse(text))),
})

// --- the app's endpoint ---------------------------------------------------------------------

const asset = (path) => utf8.from(site.base) + path
native("Elixir.MojaUIDocsWeb.Endpoint", {
  "config/1": () => nil,
  "config/2": (_key, other) => other,
  "script_name/0": () => NIL,
  "path/1": (path) => path,
  "static_path/1": (path) => asset(path),
  "static_integrity/1": () => nil,
  "static_lookup/1": (path) => [asset(path), nil],
  "url/0": () => utf8.from(location.origin),
  "host/0": () => utf8.from(location.host),
})
// What went wrong is told on the console, as a log would, and not as a status.
native("Elixir.Plug.Exception", {
  "status/1": () => 500,
})
// The forms go nowhere, so nobody asks for their token.
native("Elixir.Plug.CSRFProtection", {
  "get_csrf_token/0": () => "page",
  "get_csrf_token_for/1": () => "page",
})
const tokens = new Map()
const sign = (term) => { const key = "t" + tokens.size; tokens.set(key, term); return key }
const verify = (token) => (tokens.has(token) ? [OK, tokens.get(token)] : [ERROR, A("invalid")])
native("Elixir.Phoenix.LiveView.Static", {
  "sign_token/2": (_, term) => sign(term),
  "sign_token/3": (_, term, _options) => sign(term),
  "verify_token/2": (_, token) => verify(token),
})
// A flash message goes to the next page as itself, in the cookie that LiveView's client makes.
native("Elixir.Phoenix.LiveView.Utils", {
  "sign_flash/2": (_, flash) => encodeURIComponent(JSON.stringify(toJS(flash))),
  "verify_flash/2": (_, token) => { try { return fromJS(JSON.parse(decodeURIComponent(token))) } catch (_) { return mnew([]) } },
})

// What is uploaded goes nowhere: its size is counted, as the page shows how far it is.
native("Elixir.Phoenix.LiveView.UploadTmpFileWriter", {
  "init/1": () => [OK, 0],
  "meta/1": () => mnew([A("path"), utf8.from("/tmp/upload")]),
  "write_chunk/2": (data, size) => [OK, size + data.length],
  "close/2": (size) => [OK, size],
})

// --- the socket -----------------------------------------------------------------------------

const struct = (name, fields) => mnew([A("__struct__"), A(name), ...Object.entries(fields).flatMap(([k, v]) => [A(k), v])])
const field = (map, name) => mget(map, A(name))
const text = (x) => (x === nil ? null : utf8.to(x))

native("moja_wire", {
  "encode!/1": (message) => message,
})
native("Elixir.Phoenix.Channel", {
  "reply/2": ([to, _wire, topic, ref, joinRef], [status, response]) => { send(to, { reply: true, topic, ref, joinRef, status, response }); return OK },
  "reply/3": ([to, _wire, topic, ref, joinRef], status, response) => { send(to, { reply: true, topic, ref, joinRef, status, response }); return OK },
})

// An upload is a Phoenix.Channel: the same callbacks as a GenServer, and `handle_in`.
class Channel extends Server {
  answer(result, ref) {
    const [kind, ...rest] = result
    const reply = (r) => {
      const [status, response] = Array.isArray(r) ? r : [r, mnew([])]
      send(this.wire, { reply: true, topic: this.topic, ref, joinRef: this.joinRef, status, response })
    }
    if (kind === A("reply")) { reply(rest[0]); this.state = rest[1] }
    else if (kind === A("stop") && rest.length === 3) { reply(rest[1]); this.state = rest[2]; this.stop(rest[0]) }
    else this.result(result)
  }
  receive(message) {
    if (message?.chunk === undefined) return super.receive(message)
    this.answer($.dyn(this.module, "handle_in/3")("chunk", [A("binary"), message.chunk], this.state), message.ref)
  }
}

// The transport of the page's one connection: `new Transport()` as `new WebSocket(url)`.
export class Transport {
  static CHUNK = 60
  constructor() {
    this.readyState = 0
    this.channels = new Map()
    const me = this
    this.wire = new (class extends Process { receive(message) { me.outgoing(message) } })()
    queueMicrotask(() => { this.readyState = 1; this.onopen?.() })
  }
  close(code = 1000, reason = "") {
    this.readyState = 3
    for (const view of this.channels.values()) view.stop(A("shutdown"))
    this.onclose?.({ code, reason, wasClean: true })
  }
  // To the client, in the order it was said, after the code that is running.
  emit(topic, event, payload, ref = null, joinRef = null) {
    queueMicrotask(() => this.onmessage?.({ data: { topic, event, payload, ref, join_ref: joinRef } }))
  }
  outgoing(message) {
    if (message.reply)
      return this.emit(utf8.to(message.topic), "phx_reply", { status: atomName(message.status), response: site.reply(toJS(message.response)) }, text(message.ref), text(message.joinRef))
    if (message instanceof EMap) {
      const [event, payload] = site.event(utf8.to(field(message, "event")), toJS(field(message, "payload")))
      return this.emit(utf8.to(field(message, "topic")), event, payload, null, text(field(message, "join_ref")))
    }
  }
  // No server answers before the browser is done with the click that asked: what the browser
  // does itself with it (a `details` that folds, a box that is ticked) comes first here too.
  send(message) {
    if (message.event === "event") globalThis.__mojaPushes = (globalThis.__mojaPushes ?? 0) + 1
    setTimeout(() => this.incoming(message))
  }
  incoming({ topic, event, payload, ref, join_ref }) {
    const reply = (response = {}, status = "ok") => this.emit(topic, "phx_reply", { status, response }, ref, join_ref)
    if (topic === "phoenix") return reply()
    if (event === "phx_join") return topic.startsWith("lvu:") ? this.upload(topic, payload, ref) : this.join(topic, payload, ref, reply)
    const channel = this.channels.get(topic)
    if (event === "phx_leave") {
      channel?.stop(A("shutdown"))
      this.channels.delete(topic)
      reply()
      return this.emit(topic, "phx_close", {}, join_ref, join_ref)
    }
    if (!channel?.alive && site.html === null) return reply({ reason: "unmatched topic" }, "error")
    if (payload instanceof ArrayBuffer) {
      // Time enough to see how far it is.
      return setTimeout(() => channel.deliver({ chunk: unbytes(new Uint8Array(payload)), ref }), Transport.CHUNK)
    }
    if (event === "live_patch" && site.elsewhere(payload.url)) return site.leave(payload.url)
    if (event === "live_patch" && site.html !== null) return reply()
    if (payload.url) payload = { ...payload, url: site.local(payload.url) }
    channel.deliver(struct("Elixir.Phoenix.Socket.Message", {
      topic: utf8.from(topic), event: utf8.from(event), payload: fromJS(payload), ref: utf8.from(ref), join_ref: utf8.from(join_ref),
    }))
  }
  socket(topic, ref, fields = {}) {
    return struct("Elixir.Phoenix.Socket", {
      topic: utf8.from(topic), endpoint: ENDPOINT, transport_pid: this.wire.pid, join_ref: utf8.from(ref), serializer: WIRE,
      assigns: mnew([]), channel: nil, channel_pid: nil, handler: nil, id: nil, joined: false, pubsub_server: nil, ref: nil, transport: A("websocket"),
      private: mnew([A("connect_info"), mnew([A("session"), site.session])]), ...fields,
    })
  }
  join(topic, payload, ref, reply) {
    // Another page is another file: the reader goes there.
    if (payload.redirect && site.elsewhere(payload.redirect)) return site.leave(payload.redirect)
    // A page with nothing alive in it answers with itself: hooks and commands need no more.
    if (site.html !== null) {
      const rendered = site.title == null ? { s: [site.html] } : { s: [site.html], t: site.title }
      return reply({ rendered, liveview_version: $.vsn })
    }
    const channel = new Server(CHANNEL, nil)
    this.channels.set(topic, channel)
    channel.stopped = (reason) => { if (reason === A("killed")) this.emit(topic, "phx_error", {}, null, ref) }
    const from = [channel.pid, nil]
    from.answer = ([status, response]) => reply(site.reply(toJS(response)), atomName(status))
    const local = (url) => url && site.local(url)
    payload = { ...payload, url: local(payload.url), redirect: local(payload.redirect) }
    if (site.flash && payload.url) { payload.flash = site.flash; site.flash = null }
    channel.deliver([A("Elixir.Phoenix.Channel"), fromJS(payload), from, this.socket(topic, ref)])
  }
  upload(topic, payload, ref) {
    const channel = new Channel(UPLOAD)
    Object.assign(channel, { topic: utf8.from(topic), joinRef: utf8.from(ref), wire: this.wire.pid })
    this.channels.set(topic, channel)
    const socket = this.socket(topic, ref, { channel: UPLOAD, channel_pid: channel.pid, joined: true })
    channel.receive = (first) => {
      delete channel.receive
      const [status, value] = $.dyn(UPLOAD, "join/3")(utf8.from(topic), fromJS(payload), first.socket)
      if (status === OK) channel.state = value
      else channel.stop(A("shutdown"))
      this.emit(topic, "phx_reply", { status: atomName(status), response: status === OK ? {} : toJS(value) }, ref, ref)
    }
    channel.deliver({ socket })
  }
}

export { arr, entries, show }
