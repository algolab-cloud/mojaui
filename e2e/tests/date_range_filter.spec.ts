// Date range filter: choosing Custom shows the two pickers, a picked preset
// reaches the server, axe in both themes, Kiswahili names.
import { test, expect } from "../fixtures/moja";

test("the example has no serious or critical finding", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("date_range_filter", "basic", { theme });
    await expect(page.locator("#range-filter")).toBeVisible();
    await axeCheck(page);
  });
});

test("a preset change reaches the server and Custom shows the pickers", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_range_filter", "basic");
  await expect(page.locator("#range-state")).toContainText("last_month");
  await expect(page.locator("#range-filter-from")).toHaveCount(0);
  await page.locator("#range-filter-preset-trigger").click();
  await page.getByRole("option", { name: "Custom" }).click();
  await expect(page.locator("#range-state")).toContainText("custom");
  await expect(page.locator("#range-filter-from")).toBeVisible();
  await expect(page.locator("#range-filter-to")).toBeVisible();
});

test("the names are in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("date_range_filter", "basic", { locale: "sw" });
  await expect(page.locator("#range-filter")).toContainText("Mwezi uliopita");
  await expect(page.locator("#range-filter-preset-trigger")).toBeVisible();
});
