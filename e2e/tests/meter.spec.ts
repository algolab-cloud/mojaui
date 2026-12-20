// Meter (class A): the ARIA values, the states, the round track, Kiswahili,
// and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["levels", "with_text"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("meter", example, { theme });
        await expect(page.getByRole("meter").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("meter", () => {
  test("each meter has a name, a range and a value", async ({ page, gotoExample }) => {
    await gotoExample("meter", "levels");
    const read = await page.getByRole("meter").evaluateAll((els) =>
      els.map((el) => [el.getAttribute("aria-label"), el.getAttribute("aria-valuemax"), el.getAttribute("aria-valuenow")]),
    );
    expect(read).toEqual([
      ["Lines in use", "16", "6"],
      ["Seats taken", "16", "9"],
      ["Storage used", "16", "14"],
      ["Call minutes used", "16", "16"],
    ]);
  });

  test("the fill is as wide as the value and the track is round", async ({ page, gotoExample }) => {
    await gotoExample("meter", "levels");
    const meter = page.getByRole("meter", { name: "Lines in use" });
    const track = await meter.boundingBox();
    expect(track!.height).toBeCloseTo(8, 0);
    const fill = await meter.locator('[data-slot="meter-fill"]').boundingBox();
    expect(fill!.width / track!.width).toBeCloseTo(0.375, 2);
    expect(parseFloat(await meter.evaluate((el) => getComputedStyle(el).borderTopLeftRadius))).toBeGreaterThanOrEqual(4);
  });

  test("a full meter looks different from a resting one", async ({ page, gotoExample }) => {
    await gotoExample("meter", "levels");
    const colors = await page.locator('[data-slot="meter-fill"]').evaluateAll((els) => els.map((el) => getComputedStyle(el).backgroundColor));
    expect(colors[3]).not.toBe(colors[0]);
    expect(colors[2]).not.toBe(colors[0]);
    expect(colors[2]).not.toBe(colors[3]);
    const states = await page.locator('[data-slot="meter"]').evaluateAll((els) => els.map((el) => el.getAttribute("data-state")));
    expect(states).toEqual(["ok", "ok", "warn", "bad"]);
  });

  test("the fill starts at the end of the track in a right-to-left page", async ({ page, gotoExample }) => {
    await gotoExample("meter", "levels");
    await page.evaluate(() => document.documentElement.setAttribute("dir", "rtl"));
    const meter = page.getByRole("meter", { name: "Lines in use" });
    const track = await meter.boundingBox();
    const fill = await meter.locator('[data-slot="meter-fill"]').boundingBox();
    expect(fill!.x + fill!.width).toBeCloseTo(track!.x + track!.width, 0);
  });

  test("the numbers are written beside the track", async ({ page, gotoExample }) => {
    await gotoExample("meter", "with_text");
    await expect(page.getByText("/ 16")).toBeVisible();
  });

  test("the names are in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("meter", "levels", { locale: "sw" });
    await expect(page.getByRole("meter", { name: "Laini zinazotumika" })).toBeVisible();
  });
});

test("each bar is as long as its share of the limit", async ({ page, gotoExample }) => {
  await gotoExample("meter", "levels");
  const ratios = await page.getByRole("meter").evaluateAll((els) =>
    Promise.all(
      els.map(async (el) => {
        const fill = el.querySelector('[data-slot="meter-fill"]')!;
        await Promise.all(fill.getAnimations().map((a) => a.finished));
        return fill.getBoundingClientRect().width / el.getBoundingClientRect().width;
      }),
    ),
  );
  [6, 9, 14, 16].forEach((value, i) => expect(ratios[i]).toBeCloseTo(value / 16, 2));
});
