// mojaui beside htmx: one module script, loaded after htmx.
//
//   <body hx-ext="moja">
//   <script src="/moja/vendor/htmx.min.js" defer></script>
//   <script type="module" src="/moja/htmx.js"></script>
//
// The components carry the attributes that LiveView reads (phx-click, phx-hook,
// phx-update ...), so their own scripts and styles are the LiveView edition's,
// unchanged. Here those attributes do the same over htmx:
//
//   bindings.js  a click, a change or a key runs the commands of its attribute
//   commands.js  the commands: a request, focus, an attribute, an event ...
//   patch.js     hx-swap="patch": an answer changes the page in place
//   hooks.js     the scripts of the components: mounted, updated, destroyed
//   uploads.js   files: chosen, sent in pieces, drawn by the server
//   widgets.js   the dialogs, menus, lists and calendars, each loaded when needed
import { encode, runAnswer } from "./commands.js";
import { bind } from "./bindings.js";
import { patch } from "./patch.js";
import { connection, destroy, hookOf, mount, settled } from "./hooks.js";

const { htmx } = window;

// An answer draws a field with the text that was sent. What the person typed
// since then is newer, so it stays, as it does in LiveView. Only text: a choice
// in a select is the server's. (A patch leaves the field in use alone anyway.)
const TEXT =
  "textarea[id], input[id]:not([type=hidden], [type=checkbox], [type=radio], [type=file])";

document.addEventListener("htmx:beforeSwap", (e) => {
  const { target, requestConfig, shouldSwap } = e.detail;
  const sent = requestConfig?.formData;
  if (!shouldSwap || !sent) return;
  const typed = [...target.querySelectorAll(TEXT)]
    .filter(
      (el) => sent.has(el.name) && !sent.getAll(el.name).includes(el.value),
    )
    .map((el) => {
      const { id, value, selectionStart, selectionEnd } = el;
      return { el, id, value, selectionStart, selectionEnd };
    });
  if (!typed.length) return;
  document.addEventListener(
    "htmx:afterSwap",
    () => {
      for (const { el: old, id, value, selectionStart, selectionEnd } of typed) {
        const el = document.getElementById(id);
        // Patched, not replaced: the patch has decided already.
        if (el === old || !el?.matches(TEXT)) continue;
        el.value = value;
        // An email field has no readable caret: it goes to the end.
        if (selectionStart !== null && el === document.activeElement)
          el.setSelectionRange(selectionStart, selectionEnd);
      }
    },
    { once: true },
  );
});

// htmx connects new content 20 ms after it is on the page, for CSS transitions.
// A form sent in that time would go the browser's own way and load a new page.
htmx.config.defaultSettleDelay = 0;

// For the Back button htmx keeps the page's HTML as it was left. The parts that
// UI SDK wrote are in it, but not the values: a select would show a choice that
// it no longer has. Without that copy htmx asks the server for the page. A page
// without widgets may set historyCacheSize in its htmx-config.
htmx.config.historyCacheSize = 0;

// `patch` changes what is inside the target, `patch-outer` the target as well.
htmx.defineExtension("moja", {
  encodeParameters: (_xhr, data) => encode(data),
  isInlineSwap: (style) => style === "patch-outer",
  handleSwap(style, target, fragment) {
    if (style !== "patch" && style !== "patch-outer") return false;
    // New elements go back to htmx, which connects them.
    return patch(target, fragment, { outer: style === "patch-outer" });
  },
});

// The other swaps replace elements: what goes is taken down, what comes is set up.
document.addEventListener("htmx:beforeCleanupElement", (e) => destroy(e.target));
document.addEventListener("htmx:load", (e) => mount(e.detail.elt));

document.addEventListener("htmx:afterOnLoad", (e) => {
  connection(true);
  runAnswer(e.detail.xhr);
});
document.addEventListener("htmx:sendError", () => connection(false));

// The text editor and the names of the emoji are large, so their hooks ask for
// them. Each file puts its own function in the place of this one.
window.mojaRichText ??= (...args) =>
  import("./widgets/rich_text.js").then(() => window.mojaRichText(...args));
window.mojaEmoji ??= (...args) =>
  import("./widgets/emoji.js").then(() => window.mojaEmoji(...args));

bind();
// The components start when the page's other scripts have run, as htmx does: what
// an app sets for them (`window.loadEcharts`) is there, wherever its script stands.
const start = () => mount(document.body);
if (document.readyState === "complete") start();
else document.addEventListener("DOMContentLoaded", start, { once: true });
import("./widgets.js"); // the page does not wait for it

// For tests.
window.mojaHTMX = { ready: settled, hookOf };
