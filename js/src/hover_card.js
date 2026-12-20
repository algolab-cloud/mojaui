// The hover-card widget: UI SDK's hover-card elements, defined by the runtime
// once the LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("hover_card", () => import("@ui-sdk/web/hover-card"), "ui-hover-card");
