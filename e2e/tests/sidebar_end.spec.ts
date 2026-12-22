// sidebar_end (block): two sidebars, each opened and closed on its own, also
// right-to-left, each a sheet on a phone, and axe.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "closed", "server"] as const;
const MENU = "button[aria-controls=example-app-sidebar]";
const DETAILS = "button[aria-controls=example-app-details]";

for (const example of EXAMPLES) {
  test(`sidebar_end/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sidebar_end", example, { theme });
      await expect(page.locator("#example-app-details")).toBeAttached();
      await axeCheck(page);
    });
  });
}

test("each sidebar opens and closes on its own, on the right side either way", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_end", "basic");
  const menu = page.locator("#example-app-sidebar");
  const details = page.locator("#example-app-details");
  const x = async (id: string) =>
    (await page.locator(`#${id}-container`).boundingBox())!.x;
  expect(await x("example-app-details")).toBeGreaterThan(
    await x("example-app-sidebar"),
  );

  await page.locator(DETAILS).click();
  await expect(details).toHaveAttribute("data-state", "collapsed");
  await expect(menu).toHaveAttribute("data-state", "expanded");
  await page.locator(MENU).click();
  await page.locator(DETAILS).click();
  await expect(menu).toHaveAttribute("data-state", "collapsed");
  await expect(details).toHaveAttribute("data-state", "expanded");
  await page.locator(MENU).click();

  await page.evaluate(() => document.documentElement.setAttribute("dir", "rtl"));
  await expect
    .poll(
      async () =>
        (await x("example-app-details")) < (await x("example-app-sidebar")),
    )
    .toBe(true);
});

test("the server opens the details", async ({ page, gotoExample }) => {
  await gotoExample("sidebar_end", "server");
  const details = page.locator("#example-app-details");
  await expect(details).toHaveAttribute("data-state", "collapsed");
  await page.locator("#example-server").click();
  await expect(details).toHaveAttribute("data-state", "expanded");
  await page.locator(DETAILS).click();
  await expect(page.locator("#example-server")).toHaveText("Show details");
});

test("on a phone each is a sheet of its own", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_end", "basic");
  await page.locator(DETAILS).click();
  const about = page.locator("#example-app-details-mobile-content");
  await expect(about).toBeVisible();
  await expect(about).toContainText("Asha K.");
  await expect(
    page.locator("#example-app-sidebar-mobile-content"),
  ).toBeHidden();
  await page.keyboard.press("Escape");
  await expect(about).toBeHidden();
  await page.locator(MENU).click();
  await expect(page.locator("#example-app-nav-orders-mobile")).toBeVisible();
  await expect(about).toBeHidden();
});
