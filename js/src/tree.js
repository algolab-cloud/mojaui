// The tree widget: UI SDK's tree elements, defined by the runtime once the
// LiveView has joined (docs/decisions/M0-01-container-strategy.md).
import { register } from "./runtime.js";

register("tree", () => import("@ui-sdk/web/tree"), "ui-tree");
