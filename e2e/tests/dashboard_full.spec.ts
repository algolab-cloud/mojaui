// dashboard_full (block): figures, a chart, a table and a row in a sheet,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import AxeBuilder from "@axe-core/playwright";
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "empty", "loading"] as const;

for (const example of EXAMPLES)
  test(`dashboard_full/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("dashboard_full", example, {
        theme,
        locale: theme === "dark" ? "sw" : "en",
      });
      await expect(
        page.locator("#example-root, [id^=example]").first(),
      ).toBeAttached();
      // The colours fade from one theme to the other.
      await page.waitForTimeout(250);
      await axeCheck(page);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    });
  });

test("sorts, searches, and hides a column", async ({ page, gotoExample }) => {
  await gotoExample("dashboard_full", "basic");
  const rows = page.locator("#example-app-rows");
  const head = rows.locator("th").filter({ hasText: "Amount" });
  await page.locator("#example-app-rows-sort-amount").click();
  await expect(head).toHaveAttribute("aria-sort", "ascending");
  await page
    .getByRole("searchbox", { name: "Search orders" })
    .or(page.getByLabel("Search orders"))
    .first()
    .fill("neema");
  await expect(rows.locator("tbody tr")).toHaveCount(1);
  await expect(rows).toContainText("Neema");
  await page.locator("#example-app-columns-button").click();
  await page.getByRole("menuitemcheckbox", { name: "Amount" }).click();
  await expect(head).toHaveCount(0);
});

test("a view, the pages, and what is marked", async ({ page, gotoExample }) => {
  await gotoExample("dashboard_full", "basic");
  const rows = page.locator("#example-app-rows");
  await page.locator("#example-app-rows-next").click();
  await expect(page.locator("#example-app-rows-range")).toContainText("7–12");
  await page.getByRole("button", { name: "Late 3" }).click();
  await expect(rows.locator("tbody tr")).toHaveCount(3);
  await page.locator("#example-app-rows-select-all").check();
  await page.getByRole("button", { name: "Mark as paid" }).click();
  await expect(page.getByRole("button", { name: /^Paid 11$/ })).toBeVisible();
});

test("a row opens in a sheet, is changed and saved", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("dashboard_full", "basic");
  await page.getByRole("button", { name: "A-1043", exact: true }).click();
  const sheet = page.getByRole("dialog").filter({ hasText: "A-1043" });
  await expect(sheet).toBeVisible();
  await sheet.getByLabel("Customer").fill("Changed Name");
  await sheet.getByRole("button", { name: "Save" }).click();
  await expect(sheet).toBeHidden();
  await expect(page.locator("#example-app-rows")).toContainText("Changed Name");
});

test("the menu of a row", async ({ page, gotoExample }) => {
  await gotoExample("dashboard_full", "basic");
  await page.locator("#example-app-row-1042-menu-menu-trigger").click();
  await page.getByRole("menuitem", { name: "Delete" }).click();
  await expect(
    page.getByRole("button", { name: "A-1042", exact: true }),
  ).toHaveCount(0);
  await expect(page.locator("#example-app-rows-range")).toContainText("13");
});

test("the chart takes another range, and keeps its height", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("dashboard_full", "basic");
  const chart = page.locator("#example-app-chart");
  await expect(chart.locator("canvas, svg").first()).toBeVisible();
  const height = (await chart.boundingBox())!.height;
  const week = page.getByRole("button", { name: "7 days" });
  await week.click();
  await expect(week).toHaveAttribute("aria-pressed", "true");
  expect((await chart.boundingBox())!.height).toBe(height);
});

test("on a phone a row opens, and nothing is wider than the screen", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("dashboard_full", "basic");
  await page.getByRole("button", { name: "A-1041", exact: true }).click();
  const sheet = page.getByRole("dialog").filter({ hasText: "A-1041" });
  await expect(sheet).toBeVisible();
  await expect
    .poll(async () => {
      const box = (await sheet.boundingBox())!;
      return box.x >= 0 && box.x + box.width <= 390;
    })
    .toBe(true);
  await page.keyboard.press("Escape");
  await expect(sheet).toBeHidden();
});

test("the open sheet passes axe in both themes", async ({
  page,
  gotoExample,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("dashboard_full", "basic", { theme });
    await page.getByRole("button", { name: "A-1041", exact: true }).click();
    await expect(
      page.getByRole("dialog").filter({ hasText: "A-1041" }),
    ).toBeVisible();
    await page.waitForTimeout(400);
    // The page behind a modal sheet is inert, so only the sheet is judged.
    const { violations } = await new AxeBuilder({ page })
      .include("[role=dialog]:not([hidden])")
      .analyze();
    expect(
      violations.filter(
        (v) => v.impact === "serious" || v.impact === "critical",
      ),
    ).toEqual([]);
  });
});
