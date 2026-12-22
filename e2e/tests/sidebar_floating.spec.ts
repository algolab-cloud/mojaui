// sidebar_floating (block): the floating panel, off the page or as icons, and
// axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "rail", "plain"] as const;

for (const example of EXAMPLES) {
  test(`sidebar_floating/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sidebar_floating", example, { theme });
      await expect(page.locator("#example-app-sidebar")).toBeAttached();
      await axeCheck(page);
    });
  });
}

test("the trigger moves it off the page, or to icons", async ({
  page,
  gotoExample,
}) => {
  const sidebar = page.locator("#example-app-sidebar");
  const trigger = page.locator("button[data-sidebar=trigger]");

  await gotoExample("sidebar_floating", "basic");
  await expect(sidebar).toHaveAttribute("data-variant", "floating");
  await trigger.click();
  await expect(sidebar).toHaveAttribute("data-collapsible", "offcanvas");

  await gotoExample("sidebar_floating", "rail");
  await trigger.click();
  await expect(sidebar).toHaveAttribute("data-collapsible", "icon");
});
