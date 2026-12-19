// The select widget: UI SDK's select elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("select", () => import("@ui-sdk/web/select"));
