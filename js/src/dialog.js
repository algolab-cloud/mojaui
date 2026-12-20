// The dialog widget: UI SDK's dialog elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("dialog", () => import("@ui-sdk/web/dialog"), "ui-dialog");
