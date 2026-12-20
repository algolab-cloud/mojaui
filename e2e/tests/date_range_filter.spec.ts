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

for (const [locale, from, to] of [
  ["en", "September 1, 2026", "September 30, 2026"],
  ["sw", "1 Septemba 2026", "30 Septemba 2026"],
] as const) {
  test(`the dates are whole and in the page's language (${locale})`, async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_range_filter", "basic", { locale });
    await expect(page.locator("#range-filter-summary")).toHaveText(`${from} - ${to}`);
    await page.locator("#range-filter-preset-trigger").click();
    await page.getByRole("option").nth(2).click();
    for (const [id, text] of [["from", from], ["to", to]] as const) {
      const shown = page.locator(`#range-filter-${id}-text`);
      await expect(shown).toHaveText(text);
      expect(await shown.evaluate((el) => el.scrollWidth <= el.clientWidth)).toBe(true);
    }
  });
}

test("the names are in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("date_range_filter", "basic", { locale: "sw" });
  await expect(page.locator("#range-filter")).toContainText("Mwezi uliopita");
  await expect(page.locator("#range-filter-preset-trigger")).toBeVisible();
});

test("a custom range can be changed again and again, From and To in turn", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_range_filter", "basic");
  await page.locator("#range-filter-preset-trigger").click();
  await page.getByRole("option").nth(2).click();
  const state = page.locator("#range-state");
  const pick = async (id: "from" | "to", iso: string) => {
    await page.locator(`button#range-filter-${id}`).click();
    const days = page.locator(`#range-filter-${id}-calendar ui-calendar-day`);
    await expect(days).toHaveCount(35, { timeout: 5000 });
    await page
      .locator(`#range-filter-${id}-calendar ui-calendar-day[value="${iso}"]`)
      .click();
    await expect(page.locator(`#range-filter-${id}-content`)).toBeHidden();
  };
  await pick("from", "2026-09-10");
  await expect(state).toContainText("2026-09-10 2026-09-30");
  await pick("to", "2026-09-20");
  await expect(state).toContainText("2026-09-10 2026-09-20");
  await pick("from", "2026-09-12");
  await expect(state).toContainText("2026-09-12 2026-09-20");
  await pick("to", "2026-09-25");
  await expect(state).toContainText("2026-09-12 2026-09-25");
});
