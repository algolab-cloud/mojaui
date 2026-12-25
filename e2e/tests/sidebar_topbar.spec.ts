// sidebar_topbar (block): one bar over the sidebar and the page,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading"] as const;

for (const example of EXAMPLES)
  test(`sidebar_topbar/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_topbar", example, {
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

test("the bar runs over the sidebar, and its button folds it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_topbar", "basic");
  const bar = (await page.locator("[data-slot=topbar]").boundingBox())!;
  const side = page.locator("#example-app-sidebar-container");
  expect((await side.boundingBox())!.y).toBeGreaterThanOrEqual(
    bar.y + bar.height - 1,
  );
  expect(bar.width).toBeGreaterThan(1200);
  await page.locator("button[data-sidebar=trigger]").first().click();
  await expect(page.locator("#example-app-nav-orders")).not.toBeInViewport();
  expect((await page.locator("[data-slot=topbar]").boundingBox())!.width).toBe(
    bar.width,
  );
});

test("a page from the menu is named in the bar", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_topbar", "basic");
  await page.locator("#example-app-nav-orders").click();
  await expect(page.locator("[data-slot=topbar]")).toContainText("Orders");
  await page.setViewportSize({ width: 390, height: 844 });
  await page.locator("button[data-sidebar=trigger]").first().click();
  await expect(page.locator("#example-app-nav-orders-mobile")).toBeInViewport();
});
