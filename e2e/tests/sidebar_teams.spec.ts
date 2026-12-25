// sidebar_teams (block): the team switcher, the projects, and the rail,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "empty", "rail"] as const;

for (const example of EXAMPLES)
  test(`sidebar_teams/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_teams", example, {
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

test("another team is chosen in the switcher", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_teams", "basic");
  const team = page.locator("#example-app-team");
  await expect(team).toHaveAccessibleName(/North shop/);
  await team.click();
  const menu = page.locator("[role=menu]:visible");
  await expect(menu).toBeVisible();
  await menu.locator("[role^=menuitem]").nth(1).click();
  await expect(team).not.toHaveAccessibleName(/North shop/);
  await expect(menu).toBeHidden();
});

test("a project is a link, with a menu of its own", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_teams", "basic");
  await page.locator("#example-app-project-site-menu-menu-trigger").click();
  await expect(
    page.locator("[role=menu]:visible [role=menuitem]").first(),
  ).toBeVisible();
  await page.keyboard.press("Escape");
  await page.locator("#example-app-project-site").click();
  await expect(page.locator("#example-app-project-site")).toHaveAttribute(
    "aria-current",
    "page",
  );
});

test("folded to a rail, a section opens a menu of its pages", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_teams", "rail");
  await expect(page.locator("#example-app-sidebar-container")).toHaveCSS(
    "width",
    "48px",
  );
  await expect(page.locator("#example-app-nav-orders")).toBeHidden();
  const work = page.locator("#example-app-rail-work-button");
  await expect(work).toHaveAccessibleName("Work");
  await work.click();
  const orders = page.getByRole("menuitem", { name: "Orders" });
  await expect(orders).toBeVisible();
  await orders.click();
  await page.locator("button[data-sidebar=trigger]").first().click();
  await expect(page.locator("#example-app-nav-orders")).toHaveAttribute(
    "aria-current",
    "page",
  );
});

test("the user menu opens on a phone", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_teams", "basic");
  await page.locator("button[data-sidebar=trigger]").first().click();
  await page.locator("#example-app-account-mobile-button").click();
  const item = page.getByRole("menuitem", { name: "Settings" });
  await expect(item).toBeVisible();
  const box = (await item.boundingBox())!;
  expect(box.y).toBeGreaterThanOrEqual(0);
  expect(box.y + box.height).toBeLessThanOrEqual(844);
});
