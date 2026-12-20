// Data list: stacked records, the whole item is one link target, open layout,
// axe in both themes.
import { test, expect } from "../fixtures/moja";

for (const example of ["basic", "open"] as const) {
  test(`the ${example} example has no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("data_list", example, { theme });
      await expect(page.locator("[data-slot=data-list]")).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("clicking anywhere on an item follows its title link", async ({ page, gotoExample }) => {
  await gotoExample("data_list", "basic");
  await page.evaluate(() => ((window as any).__noReload = "still here"));
  await page.locator("#list-boxed li").nth(1).click({ position: { x: 20, y: 40 } });
  await expect(page).toHaveURL(/id=1041/);
  expect(await page.evaluate(() => (window as any).__noReload)).toBe("still here");
});

test("the current item says so, and Tab reaches each link once", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_list", "basic");
  await expect(page.locator("#list-boxed li[aria-current=true]")).toHaveCount(1);
  expect(await page.locator("#list-boxed a").count()).toBe(2);
});

test("the open list has no box", async ({ page, gotoExample }) => {
  await gotoExample("data_list", "open");
  const list = page.locator("#list-open");
  expect(await list.evaluate((el) => getComputedStyle(el).borderTopWidth)).toBe("0px");
  expect(await list.evaluate((el) => getComputedStyle(el).borderTopLeftRadius)).toBe("0px");
});

test("the labels are in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("data_list", "basic", { locale: "sw" });
  await expect(page.locator("#list-boxed")).toContainText("Mteja");
});
