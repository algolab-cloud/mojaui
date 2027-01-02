// For the browser tests, which are those of the LiveView edition: the page says
// that it is ready as LiveView does, counts the requests that it sent, and an
// example that wants to hears from the server each second.
const ready = () => {
  const root = document.querySelector("[data-phx-main]:not(.phx-connected)");
  if (root && window.mojaHTMX?.ready()) root.classList.add("phx-connected");
};
setInterval(ready, 50);
window.__mojaPushes = 0;
const own = new Set(["tick"]); // events that the server asked for
document.addEventListener("htmx:beforeRequest", (e) => {
  if (!own.has(e.detail.pathInfo.requestPath.split("/").pop())) window.__mojaPushes += 1;
});
document.addEventListener("demo:after", ({ detail: { wait, event, value } }) => {
  const root = document.querySelector("#example-root");
  own.add(event);
  setTimeout(() => {
    if (root.isConnected) window.liveSocket.execJS(root, JSON.stringify([["push", { event, value }]]));
  }, wait);
});
setInterval(() => {
  const root = document.querySelector("#example-root[data-ticks]");
  if (root) window.liveSocket.execJS(root, '[["push",{"event":"tick"}]]');
}, 1000);

// What the tests ask LiveView's client for: slow answers, and the scripts of the
// components that run.
let latency = 0;
const { send } = XMLHttpRequest.prototype;
XMLHttpRequest.prototype.send = function (body) {
  if (latency) setTimeout(() => send.call(this, body), latency);
  else send.call(this, body);
};
Object.assign(window.liveSocket, {
  enableLatencySim: (ms) => (latency = ms),
  disableLatencySim: () => (latency = 0),
  main: {
    get viewHooks() {
      return [...document.querySelectorAll("[phx-hook]")].map(window.mojaHTMX.hookOf).filter(Boolean);
    },
  },
});
