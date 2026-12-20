// Funnel chart (class A): one segment per stage, the hidden table, Kiswahili,
// and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "colors"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("funnel_chart", example, { theme });
        await expect(page.locator('[data-slot="funnel-chart"]')).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("funnel", () => {
  test("every stage is drawn side by side and has a visible shape", async ({ page, gotoExample }) => {
    await gotoExample("funnel_chart", "basic");
    const stages = page.locator("[data-funnel-stage]");
    await expect(stages).toHaveCount(4);
    const boxes = await stages.evaluateAll((els) => els.map((el) => el.getBoundingClientRect().x));
    expect([...boxes].sort((a, b) => a - b)).toEqual(boxes);
    const path = await page.locator("[data-funnel-stage] svg path").last().boundingBox();
    expect(path!.height).toBeGreaterThan(5);
  });

  test("the chart is one named image and a table carries the numbers", async ({ page, gotoExample }) => {
    await gotoExample("funnel_chart", "basic");
    await expect(page.getByRole("img", { name: "Bills from issued to paid" })).toBeVisible();
    const table = page.getByRole("table", { name: "Bills from issued to paid" });
    await expect(table.getByRole("row")).toHaveCount(5);
    await expect(table.getByRole("row", { name: /Paid 540 45%/ })).toBeAttached();
  });

  test("the table is in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("funnel_chart", "basic", { locale: "sw" });
    await expect(page.getByRole("columnheader", { name: "Sehemu ya hatua ya kwanza" })).toBeAttached();
  });
});
