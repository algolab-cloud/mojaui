// The menubar widget: UI SDK's menubar, whose menus are `ui-menu` elements, so
// it loads both. Defined by the runtime once the LiveView has joined
// (docs/decisions/M0-01-container-strategy.md); the shared menu glue comes
// with it.
import { register } from "./runtime.js";
import "./shared/menu_glue.js";

register("menu", () => import("@ui-sdk/web/menu"), "ui-menu");
register("menubar", () => import("@ui-sdk/web/menubar"), "ui-menubar");
