// The tooltip widget: UI SDK's tooltip elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("tooltip", () => import("@ui-sdk/web/tooltip"), "ui-tooltip");
