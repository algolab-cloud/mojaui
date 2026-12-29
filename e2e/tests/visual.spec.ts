/**
 * Screenshot baselines (plan 8.6) for every example of the Phase 1 slice
 * (button, input with field and label, select, dropdown-menu, dialog, tooltip)
 * and of batch 1 (M2-01, M2-03, M3-01, M3-02, M3-07). A component lands here
 * when its baselines are made, at the merge of its batch.
 *
 * Runs only in the visual projects (light and dark, 1440 and 390 px), and only
 * in the Playwright container: elsewhere the fixture skips it. Baselines are
 * made with `bash scripts/e2e-docker.sh --project='visual-*' --update-snapshots`
 * and land in e2e/__screenshots__/<project>/tests/visual.spec.ts/.
 *
 * Each example is shot at rest, as the page loads. Open states (lists, menus,
 * dialogs, tooltips) belong to the component's own spec.
 */
import { test, expect } from "../fixtures/moja";

const examples: Record<string, string[]> = {
  button: ["variants", "sizes", "icon", "loading", "link"],
  input: ["basic", "disabled", "types"],
  field: ["form", "description", "errors"],
  label: ["basic"],
  select: ["basic", "form", "groups", "many_options", "server_value"],
  dropdown_menu: ["basic", "destructive", "links", "remount", "with_shortcuts"],
  dialog: ["basic", "form", "scroll", "server_open", "stream"],
  tooltip: ["basic", "icon_button", "sides"],
  // Batch 1.
  alert: ["basic", "destructive", "notice"],
  badge: ["icon", "link", "variants"],
  card: ["action", "basic", "plain"],
  separator: ["horizontal", "semantic", "vertical"],
  skeleton: ["card", "list"],
  spinner: ["inline", "sizes"],
  checkbox: ["basic", "disabled", "indeterminate", "with_field"],
  radio_group: ["basic", "disabled", "horizontal", "with_field"],
  switch: ["basic", "disabled", "with_field", "with_label"],
  slider: ["basic", "disabled", "range", "with_field"],
  textarea: ["basic", "counter", "disabled", "with_field"],
  native_select: ["basic", "disabled", "groups", "with_field"],
  input_group: ["addons", "basic", "disabled", "with_field"],
  popover: ["basic", "form", "live_content", "placement", "server_open"],
  hover_card: ["basic", "delays"],
  alert_dialog: ["basic", "live_action", "server_open"],
  sheet: ["basic", "form", "scroll", "server_open", "sides"],
  drawer: ["basic", "form", "server_open"],
  tabs: ["basic", "live_panel", "nav", "server_value", "vertical"],
  toggle_group: ["disabled", "icons", "multiple", "outline", "single"],
  // Batch 2.
  sonner: ["action", "flash", "promise_like", "push_event", "variants"],
  breadcrumb: ["basic", "ellipsis", "separator"],
  pagination: ["basic", "disabled", "ellipsis", "patch"],
  table: ["basic", "caption", "checkbox", "footer"],
  combobox: ["form", "multiple", "server_search", "static"],
  calendar: ["basic", "min_max", "server_value"],
  date_picker: ["basic", "form", "presets", "server_value"],
  avatar: ["fallback", "group", "image", "sizes"],
  aspect_ratio: ["image", "square"],
  empty: ["inbox", "no_results"],
  item: ["links", "list", "outline"],
  kbd: ["combination", "hint", "keys"],
  progress: ["indeterminate", "values", "with_label"],
  typography: ["article", "text_styles"],
  // Batch 3.
  accordion: ["basic", "multiple", "server_value", "tick"],
  collapsible: ["basic", "tick", "server_owned"],
  scroll_area: ["tags", "images"],
  button_group: ["basic", "with_input", "with_dropdown", "vertical", "nested"],
  toggle: ["icon", "with_text", "outline", "sizes", "disabled", "server_set"],
  input_otp: ["basic", "separator", "alphanumeric", "form", "server_value"],
  number_input: ["basic", "min_max", "decimal", "form", "server_value"],
  carousel: ["basic", "sizes", "server_index", "vertical", "rtl"],
  resizable: [
    "horizontal",
    "vertical",
    "with_handle",
    "server_sizes",
    "nested",
    "rtl",
  ],
  context_menu: ["basic", "with_options", "with_shortcuts"],
  menubar: ["basic", "with_options"],
  navigation_menu: ["basic", "no_viewport", "server_state", "viewport"],
  sidebar: ["app"],
  // Batch 4.
  form: ["settings", "signup"],
  command: ["dialog", "inline"],
  bubble: ["link", "reactions", "variants"],
  marker: ["separator", "status"],
  message: ["chat", "transcript"],
  message_scroller: ["chat", "streaming"],
  // Batch 5.
  list_state: ["empty", "error", "loading"],
  data_table: ["basic", "open", "patch", "states", "stream", "workspace"],
  toolbar: ["basic", "more"],
  filter_chip: ["active_filters", "basic"],
  date_range_filter: ["basic"],
  panel: ["basic", "frame", "open"],
  data_list: ["basic", "open"],
  segmented: ["basic", "range"],
  stat: ["framed", "open", "sparkline"],
  bar_list: ["basic", "empty", "framed"],
  meter: ["levels", "with_text"],
  funnel_chart: ["basic", "colors"],
  time_chart: ["calls_by_hour", "single_series"],
  chart: [
    "area_basic",
    "area_gradient",
    "area_stacked",
    "bar",
    "bar_horizontal",
    "bar_labels",
    "bar_stacked",
    "bar_vertical",
    "donut",
    "line_basic",
    "line_dots",
    "line_multiple",
    "line_step",
    "pie_basic",
    "pie_rose",
    "radar_basic",
    "radar_multiple",
    "radial_bar",
    "radial_gauge",
    "tooltip_crosshair",
    "tooltip_formatted",
    "tooltip_percent",
  ],
  attachment: ["states", "upload"],
  code_block: ["basic", "highlighted", "line_numbers"],
  questionnaire: ["basic"],
  trace: ["basic"],
};

// An example that grows by itself is shot once its last words are there.
const settledText: Record<string, string> = {
  "message_scroller-streaming": "I'll post the result in this thread.",
};

for (const [component, names] of Object.entries(examples)) {
  test.describe(`${component} @visual`, () => {
    for (const name of names) {
      test(`${component} ${name} @visual`, async ({
        page,
        gotoExample,
        theme,
      }) => {
        await gotoExample(component, name);
        await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
        await page.evaluate(() => document.fonts.ready);
        const last = settledText[`${component}-${name}`];
        if (last)
          await expect(page.getByText(last)).toBeInViewport({
            timeout: 20_000,
          });
        await expect(page).toHaveScreenshot(`${component}-${name}.png`, {
          fullPage: true,
        });
      });
    }
  });
}
