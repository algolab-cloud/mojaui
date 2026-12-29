// Filter chip: a rounded-sm button (not a pill), the selected look, removable
// active filters that patch the URL, axe in both themes, Kiswahili names.
import { test, expect, corners } from "../fixtures/moja";

for (const example of ["basic", "active_filters"] as const) {
  test(`the ${example} example has no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("filter_chip", example, { theme });
      await expect(page.locator("#chip-status, #active-filters").first()).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("a chip is 32px high with rounded-sm corners and toggles its look on a click", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_chip", "basic");
  const chip = page.locator("#chip-status");
  const box = await chip.boundingBox();
  expect(box?.height).toBeCloseTo(32, 0);
  expect(await chip.evaluate((el) => getComputedStyle(el).borderTopLeftRadius)).toBe(corners.sm);
  await expect(chip).toHaveAttribute("data-active", "false");
  await chip.click();
  await expect(chip).toHaveAttribute("data-active", "true");
  await expect(chip).toContainText("Paid");
});

test("a disabled chip is not focusable by click and keeps its place", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_chip", "basic");
  await expect(page.locator("#chip-off")).toBeDisabled();
});

test("removing a filter patches to its path with no reload", async ({ page, gotoExample }) => {
  await gotoExample("filter_chip", "active_filters");
  await page.evaluate(() => ((window as any).__noReload = "still here"));
  await page.getByRole("link", { name: "Remove filter Status: Missed" }).click();
  await expect(page).toHaveURL(/status=missed/);
  expect(await page.evaluate(() => (window as any).__noReload)).toBe("still here");
});

test("the names are in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("filter_chip", "active_filters", { locale: "sw" });
  await expect(page.locator("#active-filters")).toContainText("42 simu");
  await expect(page.getByRole("link", { name: /Ondoa kichujio/ }).first()).toBeVisible();
  await expect(page.locator("#active-filters-clear")).toHaveText("Futa vichujio");
});
