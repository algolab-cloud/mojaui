// sidebar_both (block): a sidebar at each side,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "empty", "loading"] as const;

for (const example of EXAMPLES)
  test(`sidebar_both/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_both", example, {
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

test("each side folds alone", async ({ page, gotoExample }) => {
  await gotoExample("sidebar_both", "basic");
  const [menu, planner] = [
    page.locator("#example-app-sidebar"),
    page.locator("#example-app-planner"),
  ];
  await expect(planner).toHaveAttribute("data-state", "expanded");
  const buttons = page.locator("button[data-sidebar=trigger]");
  await expect(buttons).toHaveCount(2);
  await buttons.last().click();
  await expect(planner).toHaveAttribute("data-state", "collapsed");
  await expect(menu).toHaveAttribute("data-state", "expanded");
  await buttons.first().click();
  await expect(menu).toHaveAttribute("data-state", "collapsed");
  await expect(planner).toHaveAttribute("data-state", "collapsed");
});

test("a day in the calendar changes the plan", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_both", "basic");
  const planner = page.locator("#example-app-planner");
  const before = await planner.innerText();
  await planner
    .locator("ui-calendar-day")
    .filter({ hasText: /^\s*20\s*$/ })
    .first()
    .click();
  await expect.poll(() => planner.innerText()).not.toBe(before);
});

test("in Arabic the menu is at the right and the planner at the left", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_both", "basic");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  const x = async (id: string) => (await page.locator(id).boundingBox())!.x;
  await expect
    .poll(
      async () =>
        (await x("#example-app-sidebar-container")) >
        (await x("#example-app-planner-container")),
    )
    .toBe(true);
});

test("on a phone each opens as a sheet", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_both", "basic");
  await page.locator("button[data-sidebar=trigger]").first().click();
  await expect(page.locator("#example-app-nav-inbox-mobile")).toBeInViewport();
  await page.keyboard.press("Escape");
  await expect(page.locator("#example-app-nav-inbox-mobile")).toBeHidden();
  await page.locator("button[data-sidebar=trigger]").last().click();
  await expect(
    page.getByRole("dialog").filter({ hasText: "Planner" }),
  ).toBeVisible();
});
