// The navigation-menu widget: UI SDK's navigation menu elements, defined by the
// runtime once the LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("navigation_menu", () => import("@ui-sdk/web/navigation-menu"), "ui-navigation-menu");
