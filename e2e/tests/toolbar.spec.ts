// Toolbar (class A over a dialog): axe on both examples in both themes, a search
// that filters and clears with no reload, the more-filters window that keeps its
// fields in the form, and the Kiswahili names.
import { test, expect } from "../fixtures/moja";

for (const example of ["basic", "more"] as const) {
  test(`the ${example} example has no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("toolbar", example, { theme });
      await expect(page.locator("form[data-slot=toolbar]")).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("typing shows the clear buttons, and Clear filters empties the search", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("toolbar", "basic");
  await expect(page.locator("#basic-toolbar-clear")).toHaveCount(0);
  await page.locator("#basic-q").fill("asha");
  await expect(page.locator("#basic-toolbar-clear")).toBeVisible();
  await expect(page.locator("[data-slot=toolbar-search-clear]")).toBeVisible();
  await page.locator("#basic-toolbar-clear").click();
  await expect(page.locator("#basic-q")).toHaveValue("");
  await expect(page.locator("#basic-toolbar-clear")).toHaveCount(0);
});

test("Enter in the search keeps the page and the filter", async ({ page, gotoExample }) => {
  await gotoExample("toolbar", "basic");
  await page.evaluate(() => ((window as any).__noReload = "still here"));
  await page.locator("#basic-q").fill("asha");
  await page.locator("#basic-q").press("Enter");
  await expect(page.locator("#basic-toolbar-clear")).toBeVisible();
  await expect(page.locator("#basic-q")).toHaveValue("asha");
  expect(await page.evaluate(() => (window as any).__noReload)).toBe("still here");
});

test("the more window opens, holds the fields in the form and closes with Escape", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("toolbar", "more");
  const trigger = page.locator("#more-toolbar-more-trigger-button");
  await trigger.click();
  const owner = page.locator("#more-owner");
  await expect(owner).toBeVisible();
  expect(await owner.evaluate((el) => (el as HTMLInputElement).form?.id)).toBe("more-toolbar");
  await owner.fill("Asha");
  await expect(page.locator("[data-more-count]")).toHaveText("1");
  await page.keyboard.press("Escape");
  await expect(owner).toBeHidden();
  await expect(trigger).toBeFocused();
});

test("the names are in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("toolbar", "more", { locale: "sw" });
  await expect(page.locator("#more-toolbar-more-trigger-button")).toContainText("Vichujio");
  await page.locator("#more-toolbar-more-trigger-button").click();
  await expect(page.getByText("Vichujio zaidi")).toBeVisible();
});

test("on a narrow screen the row does not overflow", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("toolbar", "more");
  const overflow = await page.evaluate(
    () => document.documentElement.scrollWidth > document.documentElement.clientWidth,
  );
  expect(overflow).toBe(false);
});

test("clearing the search returns focus to the field", async ({ page, gotoExample }) => {
  await gotoExample("toolbar", "basic");
  const field = page.locator("#basic-q");
  await field.fill("asha");
  await expect(page.locator("[data-slot=toolbar-search-clear]")).toBeVisible();
  await page.locator("[data-slot=toolbar-search-clear]").click();
  await expect(field).toHaveValue("");
  await expect(page.locator("[data-slot=toolbar-search-clear]")).toHaveCount(0);
  await expect(field).toBeFocused();
});

test("with more filters, Clear and an action the row wraps and nothing leaves the screen", async ({
  page,
  gotoExample,
}) => {
  for (const width of [390, 360]) {
    await page.setViewportSize({ width, height: 844 });
    await gotoExample("toolbar", "more");
    await page.locator("#more-q").fill("asha");
    await expect(page.locator("#more-toolbar-clear")).toBeVisible();
    const out = await page.evaluate(() => {
      const w = document.documentElement.clientWidth;
      const row = document.querySelector("#more-toolbar")!;
      const bad = [...row.children].filter((el) => {
        const r = el.getBoundingClientRect();
        return r.width > 0 && (r.right > w + 0.5 || r.left < -0.5);
      });
      return {
        overflow: document.documentElement.scrollWidth > w,
        bad: bad.map((el) => el.id || el.getAttribute("data-slot")),
      };
    });
    expect(out).toEqual({ overflow: false, bad: [] });
  }
});
