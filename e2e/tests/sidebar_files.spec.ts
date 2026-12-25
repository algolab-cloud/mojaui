// sidebar_files (block): the changes and the tree of files,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import AxeBuilder from "@axe-core/playwright";
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "empty", "loading"] as const;

for (const example of EXAMPLES)
  test(`sidebar_files/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_files", example, {
        theme,
        locale: theme === "dark" ? "sw" : "en",
      });
      await expect(
        page.locator("#example-root, [id^=example]").first(),
      ).toBeAttached();
      // The colours fade from one theme to the other.
      await page.waitForTimeout(250);
      // All but axe's experimental name rule, as in tree.spec.ts: it reads an
      // open folder's whole subtree as its visible label.
      const { violations } = await new AxeBuilder({ page })
        .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"])
        .disableRules(["label-content-name-mismatch"])
        .analyze();
      expect(
        violations.filter(
          (v) => v.impact === "serious" || v.impact === "critical",
        ),
      ).toEqual([]);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    });
  });

test("a file opens from the tree and from the changes", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_files", "basic");
  const crumbs = page.locator("[data-slot=breadcrumb]");
  await page
    .locator("#example-app-sidebar")
    .getByRole("link", { name: "cart.ex" })
    .click();
  await expect(crumbs).toContainText("cart.ex");
  await page
    .locator("#example-app-sidebar a[id*=change]")
    .filter({ hasText: "price.ex" })
    .click();
  await expect(crumbs).toContainText("price.ex");
});

test("the tree works with the arrow keys", async ({ page, gotoExample }) => {
  await gotoExample("sidebar_files", "basic");
  const tree = page.locator("#example-app-sidebar").getByRole("tree");
  const folder = tree.getByRole("treeitem", { name: "test", exact: true });
  await expect(folder).toHaveAttribute("aria-expanded", "false");
  await folder.focus();
  await page.keyboard.press("ArrowRight");
  await expect(folder).toHaveAttribute("aria-expanded", "true");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(page.locator("[data-slot=breadcrumb]")).toContainText(
    "order_test.exs",
  );
});
