// Separator (class A): this proves what the browser decides: the 1 px line in
// both orientations, that a decorative separator is left out of the
// accessibility tree and a semantic one is exposed with its orientation, the
// Kiswahili text, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = [
  "horizontal",
  "vertical",
  "semantic",
  "lines",
  "label",
] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("separator", example, { theme });
        await expect(
          page.locator('#example-root [data-slot="separator"]').first(),
        ).toBeAttached();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shapes", () => {
  test("a horizontal separator is 1 px high and as wide as its parent", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("separator", "horizontal");
    const sep = page.locator('[data-slot="separator"]');
    const box = await sep.boundingBox();
    // the parent's content box: its width less its own padding
    const parent = await sep.evaluate((el) => {
      const p = el.parentElement!;
      const c = getComputedStyle(p);
      return (
        p.getBoundingClientRect().width -
        parseFloat(c.paddingLeft) -
        parseFloat(c.paddingRight)
      );
    });
    expect(box!.height).toBeCloseTo(1, 1);
    expect(box!.width).toBeCloseTo(parent, 0);
  });

  test("a vertical separator is 1 px wide and as high as its parent", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("separator", "vertical");
    const seps = page.locator('[data-slot="separator"]');
    await expect(seps).toHaveCount(2);
    for (let i = 0; i < 2; i++) {
      const box = await seps.nth(i).boundingBox();
      expect(box!.width).toBeCloseTo(1, 1);
      expect(box!.height).toBeCloseTo(20, 0);
    }
  });

  test("the line is the border colour and is visible in both themes", async ({
    page,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("separator", "horizontal", { theme });
      const [line, page_] = await page.evaluate(() => {
        const c = (el: Element) => getComputedStyle(el).backgroundColor;
        return [
          c(document.querySelector('[data-slot="separator"]')!),
          c(document.body),
        ];
      });
      expect(line).not.toBe("rgba(0, 0, 0, 0)");
      expect(line).not.toBe(page_);
    });
  });
});

test.describe("roles", () => {
  test("a decorative separator has role none and is not in the accessibility tree", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("separator", "vertical");
    const seps = page.locator('[data-slot="separator"]');
    await expect(seps.first()).toHaveAttribute("role", "none");
    await expect(seps.first()).not.toHaveAttribute("aria-orientation", /.*/);
    await expect(
      page.locator("#example-root").getByRole("separator"),
    ).toHaveCount(0);
  });

  test("a semantic separator is a separator with its orientation", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("separator", "semantic");
    const seps = page.locator("#example-root").getByRole("separator");
    await expect(seps).toHaveCount(2);
    await expect(seps.first()).toHaveAttribute(
      "aria-orientation",
      "horizontal",
    );
    await expect(seps.last()).toHaveAttribute("aria-orientation", "vertical");
  });
});

test.describe("languages", () => {
  test("the text around it reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("separator", "vertical", { locale: "en" });
    await expect(page.getByText("Docs", { exact: true })).toBeVisible();
    await gotoExample("separator", "vertical", { locale: "sw" });
    await expect(page.getByText("Nyaraka", { exact: true })).toBeVisible();
  });
});

test.describe("words in the line", () => {
  test("the lines fill the room beside the words, on one or both sides", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("separator", "label");
    const rows = page.locator("[data-slot=separator]");
    const widths = (n: number) =>
      rows
        .nth(n)
        .locator("> [aria-hidden=true]")
        .evaluateAll((els) =>
          els.map((el) => el.getBoundingClientRect().width),
        );
    const [before, after] = await widths(0);
    expect(before).toBeGreaterThan(50);
    expect(after).toBeCloseTo(before, 0);
    expect(await widths(1)).toHaveLength(1);
  });
});
