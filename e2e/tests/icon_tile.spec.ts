// Icon tile (class A): what the browser decides. The sizes of the tile and of the
// icon in it, the inner square that is painted under the icon, and axe.
import { test, expect } from "../fixtures/moja";

test("no example has a serious or critical finding", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    for (const example of ["variants", "tones", "sizes", "rows", "rtl"]) {
      await gotoExample("icon_tile", example, { theme });
      await axeCheck(page);
    }
  });
});

test("the icon grows with the tile", async ({ page, gotoExample }) => {
  await gotoExample("icon_tile", "sizes");
  const sizes = await page
    .locator('[data-slot="icon-tile"]')
    .evaluateAll((tiles) =>
      tiles.map((tile) => [
        tile.getBoundingClientRect().width,
        tile.querySelector("svg")!.getBoundingClientRect().width,
      ]),
    );
  expect(sizes).toEqual([
    [24, 14],
    [32, 16],
    [40, 20],
    [48, 24],
    [56, 28],
  ]);
});

test("a tone colours the icon with its token", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("icon_tile", "tones");
  const colors = await page
    .locator('[data-slot="icon-tile"][data-variant="soft"] svg')
    .evaluateAll((icons) => icons.map((icon) => getComputedStyle(icon).color));
  expect(new Set(colors).size).toBe(5);
});
