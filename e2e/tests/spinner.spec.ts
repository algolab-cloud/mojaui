// Spinner (class A): this proves what the browser decides: that it is a status
// with a name in English and in Kiswahili, the four sizes, the turning
// animation (and its stop under reduced motion), and axe on every example in
// both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["sizes", "inline", "variants"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("spinner", example, { theme });
        await expect(
          page.locator('#example-root [data-slot="spinner"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("role and name", () => {
  test("every spinner is a status named Loading in English", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("spinner", "sizes", { locale: "en" });
    const root = page.locator("#example-root");
    await expect(root.getByRole("status", { name: "Loading" })).toHaveCount(4);
    await expect(
      root.locator('[data-slot="spinner"]').first(),
    ).not.toHaveAttribute("aria-hidden", /.*/);
  });

  test("every spinner is a status named Inapakia in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("spinner", "sizes", { locale: "sw" });
    const root = page.locator("#example-root");
    await expect(root.getByRole("status", { name: "Inapakia" })).toHaveCount(4);
    await expect(root.getByRole("status", { name: "Loading" })).toHaveCount(0);
  });

  test("a label of the caller's own names it, in both languages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("spinner", "inline", { locale: "en" });
    const root = page.locator("#example-root");
    await expect(root.getByRole("status", { name: "Searching" })).toHaveCount(
      1,
    );
    await expect(root.getByRole("status", { name: "Saving" })).toHaveCount(1);
    await expect(root.getByRole("status", { name: "Syncing" })).toHaveCount(1);

    await gotoExample("spinner", "inline", { locale: "sw" });
    await expect(root.getByRole("status", { name: "Inatafuta" })).toHaveCount(
      1,
    );
    await expect(root.getByRole("status", { name: "Inahifadhi" })).toHaveCount(
      1,
    );
    await expect(
      root.getByRole("status", { name: "Inalandanisha" }),
    ).toHaveCount(1);
  });
});

test.describe("shapes", () => {
  test("the sizes are 12, 16, 24 and 32 px", async ({ page, gotoExample }) => {
    await gotoExample("spinner", "sizes");
    const spinners = page.locator('[data-slot="spinner"]');
    await expect(spinners).toHaveCount(4);
    // computed size, not boundingBox(): the bounding box of a turning square grows
    const widths: number[] = [];
    for (let i = 0; i < 4; i++) {
      const size = await spinners.nth(i).evaluate((el) => {
        const c = getComputedStyle(el);
        return [parseFloat(c.width), parseFloat(c.height)];
      });
      expect(size[0]).toBeCloseTo(size[1], 1);
      widths.push(Math.round(size[0]));
    }
    expect(widths).toEqual([12, 16, 24, 32]);
  });

  test("it takes the colour of the text around it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("spinner", "inline");
    const [stroke, color] = await page
      .locator('[data-slot="spinner"]')
      .first()
      .evaluate((el) => [
        getComputedStyle(el).stroke,
        getComputedStyle(el).color,
      ]);
    expect(stroke).toBe(color);
  });
});

test.describe("motion", () => {
  test("it turns, and stops under reduced motion", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("spinner", "sizes");
    const spinner = page.locator('[data-slot="spinner"]').first();
    const turning = await spinner.evaluate((el) => {
      const c = getComputedStyle(el);
      return { name: c.animationName, iterations: c.animationIterationCount };
    });
    expect(turning).toEqual({ name: "spin", iterations: "infinite" });

    await page.emulateMedia({ reducedMotion: "reduce" });
    expect(
      await spinner.evaluate((el) => getComputedStyle(el).animationName),
    ).toBe("none");
  });
});

test.describe("other signs", () => {
  test("the parts fade in turn, and stand still under reduced motion", async ({
    page,
    gotoExample,
  }) => {
    const read = () =>
      page.locator('[data-variant="dots"] rect').evaluateAll((els) =>
        els.slice(0, 3).map((el) => {
          const s = getComputedStyle(el);
          return [s.animationName, s.animationDelay];
        }),
      );
    await page.emulateMedia({ reducedMotion: "no-preference" });
    await gotoExample("spinner", "variants");
    const moving = await read();
    expect(moving.map(([name]) => name)).toEqual([
      "moja-beat",
      "moja-beat",
      "moja-beat",
    ]);
    expect(new Set(moving.map(([, delay]) => delay)).size).toBe(3);

    await page.emulateMedia({ reducedMotion: "reduce" });
    expect((await read()).map(([name]) => name)).toEqual([
      "none",
      "none",
      "none",
    ]);
  });
});
