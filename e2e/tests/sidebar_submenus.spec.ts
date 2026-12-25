// sidebar_submenus (block): submenus that open and close, and the search,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading", "open", "search"] as const;

for (const example of EXAMPLES)
  test(`sidebar_submenus/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_submenus", example, {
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

test("a submenu opens and closes from the keyboard, and its pages are links", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_submenus", "basic");
  const sales = page.locator("#example-app-sub-sales");
  const returns = page.locator("#example-app-nav-returns");
  await expect(page.locator("#example-app-sub-start")).toHaveAttribute(
    "open",
    "",
  );
  await expect(page.locator("#example-app-nav-first")).toHaveAttribute(
    "aria-current",
    "page",
  );
  await expect(returns).toBeHidden();
  await sales.locator("summary").focus();
  await page.keyboard.press("Enter");
  await expect(returns).toBeVisible();
  await returns.click();
  await expect(returns).toHaveAttribute("aria-current", "page");
  await expect(page.locator("[data-slot=breadcrumb]")).toContainText("Returns");
  await sales.locator("summary").click();
  await expect(returns).toBeHidden();
});

test("always open, and nothing to press", async ({ page, gotoExample }) => {
  await gotoExample("sidebar_submenus", "open");
  await expect(page.locator("#example-app-sidebar summary")).toHaveCount(0);
  await expect(page.locator("#example-app-nav-returns")).toBeVisible();
});

test("the search keeps the pages that fit, or says there are none", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_submenus", "search");
  const box = page.locator("#example-app-search-q");
  await box.fill("ret");
  await expect(page.locator("#example-app-nav-install")).toHaveCount(0);
  await expect(page.locator("#example-app-nav-returns")).toBeVisible();
  await box.fill("zzz");
  await expect(page.locator("#example-app-sidebar")).toContainText(
    'No page fits "zzz".',
  );
  await box.fill("");
  await expect(page.locator("#example-app-nav-install")).toBeVisible();
});

test("on a phone the menu is a sheet, from the right in Arabic", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_submenus", "basic");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await page.locator("button[data-sidebar=trigger]").first().click();
  const link = page.locator("#example-app-nav-install-mobile");
  await expect(link).toBeVisible();
  await expect
    .poll(async () => {
      const box = (await link.boundingBox())!;
      return box.x > 100 && box.x + box.width <= 390;
    })
    .toBe(true);
});
