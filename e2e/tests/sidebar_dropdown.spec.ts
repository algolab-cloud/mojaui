// sidebar_dropdown (block): a menu beside the sidebar for each section,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading"] as const;

for (const example of EXAMPLES)
  test(`sidebar_dropdown/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_dropdown", example, {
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

test("a section opens a menu, by pointer and by keyboard", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_dropdown", "basic");
  const sales = page.locator("#example-app-nav-sales");
  await sales.click();
  const returns = page.getByRole("menuitem", { name: "Returns" });
  await expect(returns).toBeVisible();
  const [a, b] = [(await sales.boundingBox())!, (await returns.boundingBox())!];
  expect(b.x).toBeGreaterThanOrEqual(a.x + a.width - 8);
  await page.keyboard.press("Escape");
  await expect(returns).toBeHidden();
  await expect(sales).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page.getByRole("menuitem", { name: "New order" })).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(sales).toHaveAttribute("data-active", "true");
  await expect(page.locator("[data-slot=breadcrumb]")).toContainText("Returns");
});

test("on a phone the menu stays on the screen", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_dropdown", "basic");
  await page.locator("button[data-sidebar=trigger]").first().click();
  await page.locator("#example-app-nav-money-mobile").click();
  const item = page.getByRole("menuitem", { name: "Refunds" });
  await expect(item).toBeVisible();
  const box = (await item.boundingBox())!;
  expect(box.x).toBeGreaterThanOrEqual(0);
  expect(box.x + box.width).toBeLessThanOrEqual(390);
});
