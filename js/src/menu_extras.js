// Checkbox items, radio items and sub-menus for UI SDK's menu: the `menu`
// module (the same one the dropdown menu loads), defined by the runtime once
// the LiveView has joined (docs/decisions/M0-01-container-strategy.md), and
// the glue in shared/menu_glue.js (a choice reaches the server; the server
// sets a choice).
import { register } from "./runtime.js";
import "./shared/menu_glue.js";

register("menu", () => import("@ui-sdk/web/menu"), "ui-menu");
