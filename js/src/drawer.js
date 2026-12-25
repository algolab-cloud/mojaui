// The drawer widget: UI SDK's drawer elements, used by both `drawer` and
// `sheet` (a panel from any edge). Defined by the runtime once the LiveView
// has joined (docs/decisions/M0-01-container-strategy.md).
//
// This file adds two things the runtime does not know:
//
// - the resting place a person moves the drawer to is sent to the server
//   (`on_snap_change`); a move by the server or a resize is not. After a lost
//   connection it is sent again, since the new process does not know it;
// - a drawer that is a dialog on a wide screen is not dragged there.
import { install as runtime, register } from "./runtime.js";

register("drawer", () => import("@ui-sdk/web/drawer"), "ui-drawer");

const KEY = "__mojaDrawer";
const BY_PERSON = ["swipe", "handle-press", "handle-key"];

export function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  const moved = new Map(); // open drawer -> where the person left it
  const wide = win.matchMedia("(min-width: 48rem)");

  win.addEventListener(
    "snappointchange",
    (e) => {
      const root = e.target.closest?.("[data-moja-root]");
      if (!root || !BY_PERSON.includes(e.detail?.reason)) return;
      // Another listener may still cancel the move.
      win.queueMicrotask(() => {
        if (e.defaultPrevented) return;
        moved.set(e.target, e.detail.value);
        runtime(win).emit(root, "change", String(e.detail.value));
      });
    },
    true,
  );
  win.addEventListener(
    "openchange",
    (e) => e.detail?.value === false && moved.delete(e.target),
    true,
  );
  win.addEventListener("phx:page-loading-stop", (e) => {
    if (e.detail?.kind !== "initial") return;
    for (const [el, point] of moved) {
      const root = el.isConnected && el.closest("[data-moja-root]");
      if (!root) moved.delete(el);
      else if (root.hasAttribute("data-moja-on-change")) {
        el.snapPoint = point;
        runtime(win).emit(root, "change", String(point));
      }
    }
  });

  // Before UI SDK sees the press, which leaves alone what is marked so.
  const press = (e) => {
    const content = e.target.closest?.("ui-drawer-content");
    if (content?.closest("ui-drawer")?.dataset.mojaDesktop !== "dialog") return;
    content.toggleAttribute("data-drawer-no-drag", wide.matches);
  };
  for (const type of ["touchstart", "pointerdown"])
    win.addEventListener(type, press, { capture: true, passive: true });
}

if (typeof window !== "undefined") install(window);
