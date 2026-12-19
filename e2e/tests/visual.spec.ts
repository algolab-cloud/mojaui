/**
 * Screenshot baselines (plan 8.6) for every example of the Phase 1 slice:
 * button, input with field and label, select, dropdown-menu, dialog, tooltip.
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
