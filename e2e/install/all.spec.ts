// The fresh-install check with every component (scripts/install-check.sh --all).
// The page is scripts/install-fixture/all_live.ex: `mix moja_ui.add --all` in a
// fresh Phoenix app, then a toolbar with a "more filters" window above a data
// table whose rows open. Skipped unless the script sets INSTALL_ALL.
import { test, expect, waitConnected } from "../fixtures/moja";

test.skip(!process.env.INSTALL_ALL, "only with install-check.sh --all");

test("the page loads and every widget's elements are defined once", async ({
  page,
}) => {
  await page.goto("/all");
  await waitConnected(page);
  await expect(
    page.getByRole("heading", { level: 1, name: "MojaUI all components" }),
  ).toBeVisible();
  for (const tag of [
    "ui-select",
    "ui-menu",
    "ui-dialog",
    "ui-tooltip",
    "ui-calendar",
    "ui-popover",
    "ui-tabs",
    "ui-command",
  ]) {
    expect(
      await page.evaluate((t) => !!customElements.get(t), tag),
      `${tag} is defined`,
    ).toBe(true);
  }
});

test("the more-filters button opens its window, and its field narrows the table", async ({
  page,
}) => {
  await page.goto("/all");
  await waitConnected(page);
  const rows = page.locator("#people tbody tr");
  await expect(rows).toHaveCount(4);

  await page.locator("#all-toolbar-more-trigger-button").click();
  const city = page.locator("#all-city");
  await expect(city).toBeVisible();
  await city.fill("arusha");
  await expect(page.locator("[data-more-count]")).toHaveText("1");
  await page.getByRole("button", { name: "Show results" }).click();
  await expect(city).toBeHidden();
  await expect(rows).toHaveCount(2);

  await page.locator("#all-toolbar-clear").click();
  await expect(rows).toHaveCount(4);
});

test("a row opens", async ({ page }) => {
  await page.goto("/all");
  await waitConnected(page);
  await expect(page.locator("#opened-person")).toHaveText("No row opened");
  await page.getByRole("link", { name: "Chausiku" }).click();
  await expect(page).toHaveURL(/open=3/);
  await expect(page.locator("#opened-person")).toHaveText("Opened Chausiku");
});

test("the window and the table follow the page's language", async ({
  page,
}) => {
  await page.goto("/all?locale=sw");
  await waitConnected(page);
  await expect(page.locator("#all-toolbar-more-trigger-button")).toContainText(
    "Vichujio",
  );
  await page.locator("#all-toolbar-more-trigger-button").click();
  await expect(
    page.getByRole("button", { name: "Onyesha matokeo" }),
  ).toBeVisible();
});
