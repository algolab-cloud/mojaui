// The alert dialog widget: UI SDK's alert dialog elements, defined by the
// runtime once the LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("alert_dialog", () => import("@ui-sdk/web/alert-dialog"), "ui-alert-dialog");
