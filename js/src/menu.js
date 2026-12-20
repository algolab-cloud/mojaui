// The menu widget: UI SDK's menu elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("menu", () => import("@ui-sdk/web/menu"), "ui-menu");
