// The command widget: UI SDK's command elements, defined by the runtime once
// the LiveView has joined (docs/decisions/M0-01-container-strategy.md).
//
// A command runs an item with a press, with Enter on the highlight, or with
// the item's own `shortcut`; every way ends in UI SDK's `action` event on the
// ui-command element. The runtime only relays the change events, so this
// entry relays `action` itself, the same way: it re-sends it as `moja:select`
// on the nearest [data-moja-root] and pushes `data-moja-on-select` to the
// server with %{"id" => id, "value" => value} — the logical id from
// data-moja-id, so a command inside `command_dialog` reports the dialog's id.
import { register } from "./runtime.js";

function install(win) {
  if (win.__mojaCommand) return;
  win.__mojaCommand = true;

  const rootOf = (node) =>
    node && typeof node.closest === "function"
      ? node.closest("[data-moja-root]")
      : null;

  // Same as the runtime's: the ops on the attribute run on the root, with the
  // payload merged into each push's value.
  const push = (root, attr, payload) => {
    const encoded = root.getAttribute(attr);
    if (!encoded) return;
    const ls = win.liveSocket;
    if (!ls || typeof ls.execJS !== "function") return;
    let ops;
    try {
      ops = JSON.parse(encoded);
    } catch (_e) {
      return;
    }
    if (!Array.isArray(ops)) return;
    const merged = ops.map(([op, args]) =>
      op === "push"
        ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
        : [op, args],
    );
    ls.execJS(root, JSON.stringify(merged));
  };

  // `action` does not bubble, so one capture listener sees them all; the push
  // runs last at the target and skips a cancelled action (the runtime's own
  // relays work the same way).
  win.addEventListener(
    "action",
    (e) => {
      const target = e.target;
      if (!target || target.localName !== "ui-command") return;
      const root = rootOf(target);
      if (!root) return;
      const after = (ev) => {
        target.removeEventListener(e.type, after);
        if (ev !== e || e.defaultPrevented) return;
        const id = root.getAttribute("data-moja-id") || root.id;
        const detail = { id, value: e.detail?.value ?? null };
        root.dispatchEvent(
          new win.CustomEvent("moja:select", { bubbles: true, detail }),
        );
        push(root, "data-moja-on-select", detail);
      };
      target.addEventListener(e.type, after);
    },
    true,
  );
}

if (typeof window !== "undefined") install(window);

register("command", () => import("@ui-sdk/web/command"), "ui-command");
