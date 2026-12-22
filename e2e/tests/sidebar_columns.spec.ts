// sidebar_columns (block): sections and the list of the chosen one, the search
// and the switch, the collapsed rail, one sheet on a phone, and axe.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "search", "rail"] as const;

for (const example of EXAMPLES) {
  test(`sidebar_columns/${example} passes axe in both themes and widths`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    for (const width of [1280, 390]) {
      await page.setViewportSize({ width, height: 800 });
      await forEachTheme(async (theme) => {
        await gotoExample("sidebar_columns", example, { theme });
        await expect(page.locator("#example-app-sidebar")).toBeAttached();
        await axeCheck(page);
      });
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    }
  });
}

test("a section, the search and the switch change the list, across a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("sidebar_columns", "basic");
  const list = page.locator("#example-app-list");
  await expect(list.getByRole("link")).toHaveCount(3);
  await page.locator("#example-app-unread").click();
  await expect(list.getByRole("link")).toHaveCount(2);
  await page.locator("#example-app-q").fill("receipt");
  await expect(list.getByRole("link")).toHaveCount(1);
  await reconnect(page);
  await expect(page.locator("#example-app-q")).toHaveValue("receipt");
  await page.locator("#example-app-section-sent").click();
  await expect(list.getByRole("heading", { name: "Sent" })).toBeVisible();
});

test("on the rail a section opens the sidebar again", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_columns", "basic");
  const sidebar = page.locator("#example-app-sidebar");
  await page.locator("button[data-sidebar=trigger]").click();
  await expect(sidebar).toHaveAttribute("data-collapsible", "icon");
  await expect(page.locator("#example-app-list")).toBeHidden();
  await page.locator("#example-app-section-team").click();
  await expect(sidebar).toHaveAttribute("data-state", "expanded");
  await expect(page.locator("#example-app-list")).toContainText("Nothing yet");
});

test("on a phone one sheet: a section keeps it open, a row closes it", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_columns", "basic");
  await page.locator("button[data-sidebar=trigger]").click();
  const sent = page.locator("#example-app-section-sent-mobile");
  await expect(sent).toBeVisible();
  expect((await sent.boundingBox())!.height).toBeGreaterThanOrEqual(40);
  await sent.click();
  const row = page.locator("#example-app-list-mobile").getByRole("link");
  await expect(row).toHaveCount(1);
  await expect(row).toHaveText("Baraka M.");
  await row.click();
  await expect(sent).toBeHidden();
});
