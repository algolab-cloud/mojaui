// sidebar_icons (block): the icon rail with its tooltips, the server's state,
// and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "rail", "server"] as const;

for (const example of EXAMPLES) {
  test(`sidebar_icons/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sidebar_icons", example, { theme });
      await expect(page.locator("#example-app-sidebar")).toBeAttached();
      await axeCheck(page);
    });
  });
}

test("the rail names each icon in a tooltip and keeps the links", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_icons", "rail");
  await expect(page.locator("#example-app-sidebar-container")).toHaveCSS(
    "width",
    "48px",
  );
  const link = page.locator("#example-app-nav-orders");
  await expect(link).toHaveAccessibleName("Orders");
  await link.hover();
  await expect(
    page.locator("#example-app-nav-orders-tooltip").getByText("Orders"),
  ).toBeVisible();
  await link.click();
  await expect(link).toHaveAttribute("aria-current", "page");
});

test("the server collapses it, and the trigger tells the server", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_icons", "server");
  const sidebar = page.locator("#example-app-sidebar");
  await page.locator("#example-server").click();
  await expect(sidebar).toHaveAttribute("data-collapsible", "icon");
  await page.locator("button[data-sidebar=trigger]").click();
  await expect(sidebar).toHaveAttribute("data-state", "expanded");
  await expect(page.locator("#example-server")).toHaveText("Collapse");
});
