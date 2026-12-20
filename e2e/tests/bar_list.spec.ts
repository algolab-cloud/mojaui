// Bar list (class A): bars as wide as their value, round tracks, the empty
// state, Kiswahili, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "framed", "empty"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("bar_list", example, { theme });
        await expect(page.locator('[data-slot="bar-list"]')).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("bars", () => {
  test("the widest bar fills its track and the others scale to it", async ({ page, gotoExample }) => {
    await gotoExample("bar_list", "basic");
    const tracks = page.locator('[data-slot="bar-list-track"]');
    const fills = page.locator('[data-slot="bar-list-fill"]');
    await expect(fills).toHaveCount(4);
    const t = await tracks.first().boundingBox();
    const first = await fills.first().boundingBox();
    const last = await fills.last().boundingBox();
    expect(first!.width).toBeCloseTo(t!.width, 0);
    expect(last!.width / t!.width).toBeCloseTo(9 / 42, 1);
  });

  test("the track is round and 8px tall", async ({ page, gotoExample }) => {
    await gotoExample("bar_list", "basic");
    const track = page.locator('[data-slot="bar-list-track"]').first();
    expect((await track.boundingBox())!.height).toBeCloseTo(8, 0);
    expect(parseFloat(await track.evaluate((el) => getComputedStyle(el).borderTopLeftRadius))).toBeGreaterThanOrEqual(4);
  });

  test("the list is named and the shares are shown", async ({ page, gotoExample }) => {
    await gotoExample("bar_list", "basic");
    await expect(page.getByRole("list", { name: "Who answered today" })).toBeVisible();
    await expect(page.getByText("42%")).toBeVisible();
  });

  test("every bar starts and ends at the same place", async ({ page, gotoExample }) => {
    for (const example of ["basic", "framed"] as const) {
      await gotoExample("bar_list", example);
      const boxes = await page.locator('[data-slot="bar-list-track"]').evaluateAll((all) =>
        all.map((el) => {
          const box = el.getBoundingClientRect();
          return `${Math.round(box.left)} ${Math.round(box.right)}`;
        }),
      );
      expect(new Set(boxes).size, boxes.join(", ")).toBe(1);
    }
  });

  test("a narrow screen puts the bar under its label", async ({ page, gotoExample }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    await gotoExample("bar_list", "basic");
    const row = page.locator('[data-slot="bar-list-item"]').first();
    const label = await row.locator("span").first().boundingBox();
    const track = await row.locator('[data-slot="bar-list-track"]').boundingBox();
    expect(track!.y).toBeGreaterThan(label!.y + label!.height - 1);
  });

  test("the empty state shows a line, in both languages", async ({ page, gotoExample }) => {
    await gotoExample("bar_list", "empty");
    await expect(page.getByText("No data")).toBeVisible();
    await gotoExample("bar_list", "empty", { locale: "sw" });
    await expect(page.getByText("Hakuna data")).toBeVisible();
  });
});
