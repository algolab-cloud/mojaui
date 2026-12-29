// Panel: boxed and open, the frame, axe in both themes, the narrow screen.
import { test, expect, corners } from "../fixtures/moja";

for (const example of ["basic", "open", "frame"] as const) {
  test(`the ${example} example has no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("panel", example, { theme });
      await expect(page.locator("[data-slot=panel], [data-slot=frame]").first()).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("a boxed panel has rounded-xl corners and a border; an open one has neither", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("panel", "basic");
  const boxed = page.locator("#panel-boxed");
  expect(await boxed.evaluate((el) => getComputedStyle(el).borderTopLeftRadius)).toBe(corners.xl);
  expect(await boxed.evaluate((el) => getComputedStyle(el).borderTopWidth)).toBe("1px");

  await gotoExample("panel", "open");
  const open = page.locator("#panel-open");
  expect(await open.evaluate((el) => getComputedStyle(el).borderTopWidth)).toBe("0px");
  expect(await open.evaluate((el) => getComputedStyle(el).borderTopLeftRadius)).toBe("0px");
  // the header still has its rule
  const rule = page.locator("#panel-open [data-slot=panel-header]");
  expect(await rule.evaluate((el) => getComputedStyle(el).borderBottomWidth)).toBe("1px");
});

test("the title is a heading and the text is in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("panel", "basic", { locale: "sw" });
  await expect(page.getByRole("heading", { name: "Makadirio ya Desemba" })).toBeVisible();
});

test("nothing overflows at 390px", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("panel", "basic");
  expect(
    await page.evaluate(
      () => document.documentElement.scrollWidth > document.documentElement.clientWidth,
    ),
  ).toBe(false);
});
