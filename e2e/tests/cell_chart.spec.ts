// Cell charts (class A): the shapes on the page, both themes and directions, and axe.
import { test, expect } from "../fixtures/moja";

test("axe on every example, wide and narrow", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  test.slow();
  await forEachTheme(async (theme) => {
    for (const width of [1280, 390]) {
      await page.setViewportSize({ width, height: 900 });
      for (const example of ["basic", "bars", "heat", "table"]) {
        await gotoExample("cell_chart", example, { theme });
        await axeCheck(page);
        const over = await page.evaluate(
          () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
        );
        expect(over, example).toBe(0);
      }
    }
  });
});

test("the mark of the target stands at its place, in both directions", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("cell_chart", "bars");
  const place = () =>
    page
      .locator("[data-slot=cell-bar-track]")
      .first()
      .evaluate((track) => {
        const box = track.getBoundingClientRect();
        const mark = track.querySelector("[data-slot=cell-bar-target]")!.getBoundingClientRect();
        return Math.round(((mark.left + mark.width / 2 - box.left) / box.width) * 100);
      });
  expect(await place()).toBe(75);
  await page.evaluate(() => document.documentElement.setAttribute("dir", "rtl"));
  expect(await place()).toBe(25);
});

test("a larger number has a stronger ground", async ({ page, gotoExample }) => {
  await gotoExample("cell_chart", "heat");
  const grounds = await page
    .locator("[data-slot=cell-heat]")
    .evaluateAll((cells) => cells.map((cell) => getComputedStyle(cell).backgroundColor));
  expect(new Set(grounds).size).toBeGreaterThan(8);
});
