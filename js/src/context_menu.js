// The context menu widget: UI SDK's menu elements (the context trigger is part
// of the `menu` module), defined by the runtime once the LiveView has joined
// (docs/decisions/M0-01-container-strategy.md), and the shared menu glue.
import { register } from "./runtime.js";
import "./shared/menu_glue.js";

register("menu", () => import("@ui-sdk/web/menu"), "ui-menu");
