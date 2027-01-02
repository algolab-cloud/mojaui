// The mojaui widgets and what every page of the site does with them. Both entries import it:
// app.js, with a server, and assets/static/static.js, for the static site.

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
// The editor of `rich_text`, fetched by the first one.
import "./load_rich_text.js"
// The emoji and their names, fetched by the first `emoji_picker` that shows.
import "./load_emoji.js"

// A block in the gallery's frame may focus its own field or dialog as it loads.
// In the frame that would scroll the whole page to it and take the reader along,
// so nothing there takes the focus before the reader has used the frame.
if (window.top !== window.self) {
  const focus = HTMLElement.prototype.focus
  HTMLElement.prototype.focus = function () {}
  for (const type of ["pointerdown", "keydown", "click", "focusin"])
    window.addEventListener(type, () => { HTMLElement.prototype.focus = focus }, {capture: true, once: true})
}
