// The docs site's JavaScript: the LiveView socket and the MojaUI widgets.
//
// The docs app imports the widget entries from js/src directly (not the built
// tree in priv/static/moja_ui), so component cards working in parallel never
// need a fresh `pnpm build`. Each entry registers its UI SDK loader with the
// runtime, which defines the elements once the LiveView has joined
// (docs/decisions/M0-01-container-strategy.md) and pushes changes to the
// server through window.liveSocket.execJS (docs/decisions/M1-02-push.md).

import "phoenix_html"
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/moja_ui_docs"
import topbar from "../vendor/topbar"

import "../../../js/src/select.js"
import "../../../js/src/menu.js"
import "../../../js/src/menu_extras.js"
import "../../../js/src/context_menu.js"
import "../../../js/src/menubar.js"
import "../../../js/src/dialog.js"
import "../../../js/src/tooltip.js"
import "../../../js/src/popover.js"
import "../../../js/src/hover_card.js"
import "../../../js/src/alert_dialog.js"
import "../../../js/src/drawer.js"
import "../../../js/src/tabs.js"
import "../../../js/src/toggle_group.js"
import "../../../js/src/combobox.js"
import "../../../js/src/calendar.js"
import "../../../js/src/date_picker.js"
import "../../../js/src/navigation_menu.js"
import "../../../js/src/command.js"
import "../../../js/src/tree.js"

// Optional: the chart component draws with ECharts, fetched by the first chart.
import "./load_echarts.js"

// A block in the gallery's frame may focus its own field or dialog as it loads.
// In the frame that would scroll the whole page to it and take the reader along,
// so nothing there takes the focus before the reader has used the frame.
if (window.top !== window.self) {
  const focus = HTMLElement.prototype.focus
  HTMLElement.prototype.focus = function () {}
  for (const type of ["pointerdown", "keydown", "click", "focusin"])
    window.addEventListener(type, () => { HTMLElement.prototype.focus = focus }, {capture: true, once: true})
}

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks},
})

// Progress bar on live navigation and form submits, in the theme's colour.
const ring = getComputedStyle(document.documentElement).getPropertyValue("--primary").trim()
topbar.config({barColors: {0: ring || "currentColor"}, shadowColor: "transparent"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

liveSocket.connect()

// The MojaUI runtime reads window.liveSocket to push widget events.
window.liveSocket = liveSocket

if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    reloader.enableServerLogs()
    window.liveReloader = reloader
  })
}
