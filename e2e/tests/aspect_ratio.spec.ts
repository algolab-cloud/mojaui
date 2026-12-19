// Aspect ratio (class A): the browser decides the box, so this measures it: the
// height follows the width at 16/9, 1/1 and 4/3, at two viewport widths, and axe
// runs on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["image", "square"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("aspect_ratio", example, { theme });
        await expect(
          page.locator('[data-slot="aspect-ratio"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("ratio", () => {
  test("the 16/9 box is as wide as its parent and 9/16 as tall", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("aspect_ratio", "image");
    const box = page.locator('[data-slot="aspect-ratio"]');
    const size = await box.boundingBox();
    const parent = await box.evaluate(
      (el) => el.parentElement!.getBoundingClientRect().width,
    );
    const padding = await box.evaluate((el) => {
      const s = getComputedStyle(el.parentElement!);
      return parseFloat(s.paddingLeft) + parseFloat(s.paddingRight);
    });
    expect(size!.width).toBeCloseTo(parent - padding, 0);
    expect(size!.width / size!.height).toBeCloseTo(16 / 9, 1);
  });

  test("the height follows the width when the viewport narrows", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 1200, height: 800 });
    await gotoExample("aspect_ratio", "image");
    const box = page.locator('[data-slot="aspect-ratio"]');
    const wide = await box.boundingBox();

    await page.setViewportSize({ width: 320, height: 800 });
    const narrow = await box.boundingBox();
    expect(narrow!.width).toBeLessThan(wide!.width);
    expect(narrow!.width / narrow!.height).toBeCloseTo(16 / 9, 1);
  });

  test("the picture fills the box", async ({ page, gotoExample }) => {
    await gotoExample("aspect_ratio", "image");
    const box = await page.locator('[data-slot="aspect-ratio"]').boundingBox();
    const image = page.getByRole("img", { name: "Hills under a pale sun" });
    const imageBox = await image.boundingBox();
    expect(imageBox!.width).toBeCloseTo(box!.width, 0);
    expect(imageBox!.height).toBeCloseTo(box!.height, 0);
    expect(
      await image.evaluate(
        (el: HTMLImageElement) => el.complete && el.naturalWidth > 0,
      ),
    ).toBe(true);
  });

  test("1/1 is a square and 4/3 is wider than tall", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("aspect_ratio", "square");
    const square = await page.locator("#example-square").boundingBox();
    expect(square!.width).toBeCloseTo(160, 0);
    expect(square!.height).toBeCloseTo(160, 0);
    const four = await page.locator("#example-four-three").boundingBox();
    expect(four!.width).toBeCloseTo(224, 0);
    expect(four!.width / four!.height).toBeCloseTo(4 / 3, 1);
  });
});

test.describe("languages", () => {
  test("the picture is named in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("aspect_ratio", "image", { locale: "en" });
    await expect(
      page.getByRole("img", { name: "Hills under a pale sun" }),
    ).toBeVisible();
    await gotoExample("aspect_ratio", "image", { locale: "sw" });
    await expect(
      page.getByRole("img", { name: "Vilima chini ya jua hafifu" }),
    ).toBeVisible();
  });
});
