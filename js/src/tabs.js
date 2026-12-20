// The tabs widget: UI SDK's tabs elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("tabs", () => import("@ui-sdk/web/tabs"), "ui-tabs");
