// sidebar_raised (block): a page raised on the ground of its sidebar,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading"] as const;

for (const example of EXAMPLES)
  test(`sidebar_raised/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_raised", example, {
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

test("the page is a card beside the menu, and fills the frame on a phone", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_raised", "basic");
  const main = page.locator("[data-slot=sidebar-inset]");
  const radius = () =>
    main.evaluate((el) => parseFloat(getComputedStyle(el).borderTopLeftRadius));
  expect(await radius()).toBeGreaterThan(0);
  await page.locator("#example-app-nav-support").click();
  await expect(page.locator("#example-app-nav-support")).toHaveAttribute(
    "aria-current",
    "page",
  );
  await page.setViewportSize({ width: 390, height: 844 });
  await expect.poll(radius).toBe(0);
});

test("it closes and opens again", async ({ page, gotoExample }) => {
  await gotoExample("sidebar_raised", "basic");
  const trigger = page.locator("button[data-sidebar=trigger]").first();
  await trigger.click();
  await expect(page.locator("#example-app-sidebar")).toHaveAttribute(
    "data-state",
    "collapsed",
  );
  await trigger.click();
  await expect(page.locator("#example-app-sidebar")).toHaveAttribute(
    "data-state",
    "expanded",
  );
  await expect(page.locator("#example-app-nav-orders")).toBeInViewport();
});
