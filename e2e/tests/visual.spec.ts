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
        await expect(page).toHaveScreenshot(`${component}-${name}.png`, {
          fullPage: true,
        });
      });
    }
  });
}
