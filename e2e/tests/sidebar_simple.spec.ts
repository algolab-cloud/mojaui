// sidebar_simple (block): the frame, the current page, the account menu, the
// sheet on a phone, and axe on every example in both themes at both widths.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "header", "plain"] as const;

for (const example of EXAMPLES) {
  test(`sidebar_simple/${example} passes axe in both themes and widths`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    for (const width of [1280, 390]) {
      await page.setViewportSize({ width, height: 800 });
      await forEachTheme(async (theme) => {
        await gotoExample("sidebar_simple", example, { theme });
        await expect(page.locator("#example-app-sidebar")).toBeAttached();
        await axeCheck(page);
      });
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    }
  });
}

test("a link moves the current page, the path follows, and a reconnect keeps it", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("sidebar_simple", "basic");
  const orders = page.locator("#example-app-nav-orders");
  await orders.click();
  await expect(orders).toHaveAttribute("aria-current", "page");
  await expect(page.locator("[data-slot=breadcrumb-page]")).toHaveText(
    "Orders",
  );
  await reconnect(page);
  await expect(orders).toHaveAttribute("aria-current", "page");
});

test("the trigger moves the sidebar off the page", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_simple", "basic");
  const sidebar = page.locator("#example-app-sidebar");
  await page.locator("button[data-sidebar=trigger]").click();
  await expect(sidebar).toHaveAttribute("data-collapsible", "offcanvas");
  await page.locator("button[data-sidebar=trigger]").click();
  await expect(sidebar).toHaveAttribute("data-state", "expanded");
});

test("the account menu opens and closes from the keyboard", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("sidebar_simple", "basic");
  const button = page.locator("#example-app-account-button");
  await button.focus();
  await page.keyboard.press("Enter");
  const out = page.getByRole("menuitem", { name: "Sign out" });
  await expect(out).toBeVisible();
  // not in the middle of the menu's fade
  await page.waitForFunction(() => document.getAnimations().length === 0);
  await axeCheck(page);
  await page.keyboard.press("Escape");
  await expect(out).toBeHidden();
  await expect(button).toBeFocused();
});

test("on a phone it is a sheet with 40 px rows, and a link closes it", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_simple", "basic", { locale: "sw" });
  await page.locator("button[data-sidebar=trigger]").click();
  const link = page.locator("#example-app-nav-orders-mobile");
  await expect(link).toBeVisible();
  expect((await link.boundingBox())!.height).toBeGreaterThanOrEqual(40);
  await axeCheck(page);
  await link.click();
  await expect(link).toBeHidden();
  await expect(page.locator("[data-slot=breadcrumb-page]")).toHaveText("Oda");
});
