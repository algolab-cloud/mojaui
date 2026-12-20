// The toggle group widget: UI SDK's toggle elements, defined by the runtime
// once the LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("toggle_group", () => import("@ui-sdk/web/toggle"), "ui-toggle, ui-toggle-group");
