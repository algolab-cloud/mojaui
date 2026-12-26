// The calendar widget: UI SDK's calendar elements, defined by the runtime once
// the LiveView has joined (docs/decisions/M0-01-container-strategy.md). The
// month and weekday names come from the server (shared/calendar_names.js).
import "./shared/calendar_names.js";
import "./shared/calendar_bounds.js";
import "./shared/calendar_focus.js";
import { register } from "./runtime.js";

register("calendar", () => import("@ui-sdk/web/calendar"), "ui-calendar");
