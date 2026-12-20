// The popover widget: UI SDK's popover elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("popover", () => import("@ui-sdk/web/popover"), "ui-popover");
