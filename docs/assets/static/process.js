// Processes, as far as a page needs them: one that waits for messages (a LiveView, an upload,
// a GenServer) is an object here, and its messages are handled one after the other.
//
// A handler of Elixir only computes a new state, so it can be run again. That is how a file is
// read: the first try asks for it and stops (`Wait`), and when it is there the handler starts
// once more. What the first try has sent is thrown away with it.

import { A, atomName, NIL, arr, T, Pid, Ref, EMap, eq, err, show, mnew, mget, utf8, Thrown } from "./term.js"
import { $, native, call } from "./runtime.js"
import { swapDict } from "./natives.js"

const OK = A("ok"), nil = A("nil"), NORMAL = A("normal"), NOREPLY = A("noreply"), REPLY = A("reply"), STOP = A("stop")
const pid = new Map()
const names = new Map()
const watchers = new Map()
let current = null
let outbox = null

export class Wait extends Error {
  constructor(promise, file = false) { super("wait"); this.promise = promise; this.file = file }
}

export class Process {
  constructor() {
    this.pid = new Pid()
    this.queue = []
    this.busy = false
    this.alive = true
    this.dict = new Map()
    pid.set(this.pid, this)
  }
  // Runs `work` as this process; what it sends goes out when it has succeeded.
  as(work) {
    const before = current, dict = swapDict(this.dict)
    current = this
    try { return work() } finally { current = before; swapDict(dict) }
  }
  deliver(message) {
    if (!this.alive) return
    this.queue.push(message)
    this.next()
  }
  async next() {
    if (this.busy) return
    this.busy = true
    while (this.alive && this.queue.length) {
      const message = this.queue.shift()
      try { await settle(() => this.as(() => this.receive(message))) } catch (e) { this.crash(e) }
    }
    this.busy = false
  }
  crash(e) {
    const first = err.first(e)
    console.error(`An example stopped: ${first.message}`, first)
    this.stop(A("killed"))
  }
  stop(reason) {
    if (!this.alive) return
    this.alive = false
    this.stopped?.(reason)
    for (const [ref, [target, watcher, tag]] of watchers)
      if (target === this.pid) { watchers.delete(ref); send(watcher, [tag ?? A("DOWN"), ref, A("process"), this.pid, reason]) }
  }
}

// How many pauses of the handler that runs now are over, and how many it has come to.
let paused = 0, pauses = 0

const settle = async (work) => {
  for (let over = 0; ; over++) {
    const mine = []
    paused = over
    pauses = 0
    const before = outbox
    outbox = mine
    try {
      const result = work()
      outbox = before
      for (const act of mine) act()
      return result
    } catch (e) {
      outbox = before
      const wait = [e, err.first(e)].find((e) => e instanceof Wait)
      if (!wait) throw e
      if (wait.file) over--
      await wait.promise
    }
  }
}
const later = (act) => (outbox ? outbox.push(act) : act())

export const send = (to, message) => {
  if (to instanceof Ref) return answer(to, message)
  const target = to instanceof Pid ? pid.get(to) : names.get(show(to))
  later(() => queueMicrotask(() => target?.deliver(message)))
  return message
}

// To a monitor that also stands for its watcher (`alias: :reply_demonitor`): the first answer
// ends it, and no news of the end follows.
const answer = (ref, message) => {
  const watch = watchers.get(ref)
  later(() => { if (watch && watchers.delete(ref)) pid.get(watch[1])?.deliver(message) })
  return message
}

// A module with init, handle_call, handle_cast and handle_info.
export class Server extends Process {
  constructor(module, state = null) { super(); this.module = module; this.state = state }
  receive(message) {
    if (message?.cast) this.result($.dyn(this.module, "handle_cast/2")(message.cast[0], this.state))
    else this.result($.dyn(this.module, "handle_info/2")(message, this.state))
  }
  // An answer at once, as the caller waits for it.
  call(message) {
    return this.as(() => {
      const from = [this.pid, new Ref()]
      const answer = { value: undefined }
      asked.set(from, answer)
      const result = $.dyn(this.module, "handle_call/3")(message, from, this.state)
      asked.delete(from)
      if (result[0] === REPLY) { this.state = result[2]; return result[1] }
      if (result[0] === STOP && result.length === 4) { this.state = result[3]; this.stop(result[1]); return result[2] }
      this.result(result)
      if (answer.value === undefined) throw err([A("unsupported"), utf8.from("an answer that comes later")])
      return answer.value
    })
  }
  result(result) {
    if (result[0] === NOREPLY) this.state = result[1]
    else if (result[0] === STOP) { this.state = result[2]; later(() => this.stop(result[1])) }
    else throw err([A("bad_return_value"), result])
  }
}
const asked = new Map()

const find = (to) => (to instanceof Pid ? pid.get(to) : names.get(show(to)))
const callTo = (to, message) => {
  const target = find(to)
  if (!target?.alive) throw err.of(A("exit"), [A("noproc"), [A("Elixir.GenServer"), A("call"), NIL]])
  return target.call(message)
}
const option = (opts, name) => arr(opts).find((o) => Array.isArray(o) && o[0] === A(name))?.[1]
const start = (module, arg, opts) => {
  const name = option(opts, "name")
  if (name !== undefined && names.get(show(name))?.alive) return [A("error"), [A("already_started"), names.get(show(name)).pid]]
  const server = new Server(module)
  const result = server.as(() => $.dyn(module, "init/1")(arg))
  if (result[0] !== OK) return [A("error"), result[1]]
  server.state = result[1]
  if (name !== undefined) names.set(show(name), server)
  return [OK, server.pid]
}
native("Elixir.GenServer", {
  "start_link/2": (m, arg) => start(m, arg, NIL),
  "start_link/3": start,
  "call/2": callTo,
  "call/3": callTo,
  "cast/2": (to, message) => (send(to, { cast: [message] }), OK),
  "reply/2": (from, value) => {
    if (asked.has(from)) asked.get(from).value = value
    else from.answer?.(value)
    return OK
  },
  "stop/1": (to) => (find(to)?.stop(NORMAL), OK),
  "stop/3": (to, reason) => (find(to)?.stop(reason), OK),
})
// A task runs its function when the first message is there: LiveView's `start_async` and
// `assign_async` begin by telling the task who waits for it. The function finds it with `receive`.
class Task extends Process {
  constructor(work) { super(); this.work = work }
  receive(message) {
    this.queue = [message, ...this.queue.filter((m) => m !== message)]
    looked = 0
    call(this.work)
    later(() => this.stop(NORMAL))
  }
}
native("Elixir.Task", {
  "start_link/1": (work) => [OK, new Task(work).pid],
})
native("Elixir.DynamicSupervisor", {
  "start_child/2": (_sup, [module, arg]) => $.dyn(module, "start_link/1")(arg),
})

// `receive … after 0`: a look at what has come already. Nobody can wait here for what has not.
let looked = 0
Object.assign($.primop, {
  recv_peek_message: () => (looked < current.queue.length ? [true, current.queue[looked]] : [false, nil]),
  recv_next: () => { looked++ },
  remove_message: () => { current.queue.splice(looked, 1); looked = 0 },
  recv_wait_timeout: (ms) => {
    if (ms !== 0) throw err([A("unsupported"), utf8.from("receive")])
    looked = 0
    return true
  },
})

const topics = new Map()
native("Elixir.Phoenix.PubSub", {
  "subscribe/2": (_, topic) => { const k = show(topic); if (!topics.has(k)) topics.set(k, new Set()); topics.get(k).add(current.pid); return OK },
  "subscribe/3": (_, topic) => { throw err([A("unsupported"), utf8.from("subscribe with options")]) },
  "unsubscribe/2": (_, topic) => { topics.get(show(topic))?.delete(current.pid); return OK },
  "broadcast/3": (_, topic, message) => { for (const to of topics.get(show(topic)) ?? []) send(to, message); return OK },
})

const timers = new Map()
const after = (ms, to, message) => {
  const ref = new Ref()
  ref.waits = true
  later(() => timers.set(ref, setTimeout(() => { timers.delete(ref); ref.waits = false; find(to)?.deliver(message) }, ms)))
  return ref
}
// It may have been set by the handler that takes it back.
const cancel = (ref) => {
  later(() => { clearTimeout(timers.get(ref)); timers.delete(ref); ref.waits = false })
  return ref.waits ? 0 : false
}
native("timer", {
  "send_interval/3": (ms, to, message) => {
    const target = find(to)
    later(() => { const id = setInterval(() => (target.alive ? target.deliver(message) : clearInterval(id)), ms) })
    return [OK, new Ref()]
  },
  "send_after/3": (ms, to, message) => [OK, after(ms, to, message)],
})
native("erlang", {
  "self/0": () => current.pid,
  "send/2": send,
  "send/3": send,
  "!/2": send,
  "send_after/3": after,
  "send_after/4": after,
  "cancel_timer/1": cancel,
  "cancel_timer/2": cancel,
  "monitor/2": (_, target) => { const ref = new Ref(); watchers.set(ref, [target, current.pid]); return ref },
  "monitor/3": (_, target, opts) => { const ref = new Ref(); watchers.set(ref, [target, current.pid, option(opts, "tag")]); return ref },
  "demonitor/1": (ref) => { watchers.delete(ref); return true },
  "demonitor/2": (ref) => { watchers.delete(ref); return true },
  "process_flag/2": () => false,
  "is_process_alive/1": (p) => !!pid.get(p)?.alive,
  "garbage_collect/1": () => true,
  "link/1": () => true,
  "unlink/1": () => true,
  "exit/2": (p, reason) => { later(() => pid.get(p)?.stop(reason)); return true },
})
// A pause: the handler starts again when it is over, and goes past it.
native("Elixir.Process", {
  "sleep/1": (ms) => {
    if (++pauses > paused) throw new Wait(new Promise((done) => setTimeout(done, ms)))
    return OK
  },
})
// Counters that several processes share.
native("atomics", {
  "new/2": (n) => { const ref = new Ref(); ref.counts = Array(n).fill(0); return ref },
  "get/2": (ref, i) => ref.counts[i - 1],
  "put/3": (ref, i, n) => { ref.counts[i - 1] = n; return OK },
  "add/3": (ref, i, n) => { ref.counts[i - 1] += n; return OK },
  "add_get/3": (ref, i, n) => (ref.counts[i - 1] += n),
})
