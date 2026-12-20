// The select widget: UI SDK's select elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md). This entry
// adds one thing: an error the server reports reaches the button without
// mounting the select again (shared/trigger_aria.js).
import { register } from "./runtime.js";
import { ARIA_WATCHED, syncTriggerAria } from "./shared/trigger_aria.js";

const ROOT = "[data-moja-select]";

function install(win) {
  if (win.__mojaSelect) return;
  win.__mojaSelect = true;
  new win.MutationObserver((records) => {
    for (const root of new Set(records.map((r) => r.target)))
      if (root.matches(ROOT))
        syncTriggerAria(root, root.querySelector("ui-select-trigger > button"));
  }).observe(win.document.documentElement, {
    subtree: true,
    attributes: true,
    attributeFilter: ARIA_WATCHED,
  });
}

if (typeof window !== "undefined") install(window);

register("select", () => import("@ui-sdk/web/select"), "ui-select");
