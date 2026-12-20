// The drawer widget: UI SDK's drawer elements, used by both `drawer` (the
// bottom sheet) and `sheet` (a panel from any edge). Defined by the runtime
// once the LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("drawer", () => import("@ui-sdk/web/drawer"), "ui-drawer");
