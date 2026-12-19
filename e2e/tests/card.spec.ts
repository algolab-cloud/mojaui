// Card (class A): shadcn's surface. This proves what the browser decides: the
// 14 px radius, the 1 px border, the shadow, the 24 px padding and gaps, the
// action placed at the end of the header, the Kiswahili text, and axe on every
// example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "action", "plain"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("card", example, { theme });
        await expect(
          page.locator('#example-root [data-slot="card"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shapes", () => {
  test("the card is rounded-xl (14px), 1px bordered, shadowed, padded 24", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "basic");
    const card = page.locator('[data-slot="card"]');
    const s = await card.evaluate((el) => {
      const c = getComputedStyle(el);
      return {
        radius: c.borderTopLeftRadius,
        border: c.borderTopWidth,
        py: c.paddingTop,
        gap: c.rowGap,
        direction: c.flexDirection,
        shadow: c.boxShadow,
      };
    });
    expect(s.radius).toBe("14px");
    expect(s.border).toBe("1px");
    expect(s.py).toBe("24px");
    expect(s.gap).toBe("24px");
    expect(s.direction).toBe("column");
    expect(s.shadow).not.toBe("none");
  });

  test("the parts are spaced 24 px apart and indented 24 px", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "basic");
    const card = await page.locator('[data-slot="card"]').boundingBox();
    const header = await page
      .locator('[data-slot="card-header"]')
      .boundingBox();
    const content = await page
      .locator('[data-slot="card-content"]')
      .boundingBox();
    const footer = await page
      .locator('[data-slot="card-footer"]')
      .boundingBox();
    const title = await page.locator('[data-slot="card-title"]').boundingBox();

    // border 1 + padding 24
    expect(header!.y - card!.y).toBeCloseTo(25, 0);
    expect(title!.x - card!.x).toBeCloseTo(25, 0);
    expect(content!.y - (header!.y + header!.height)).toBeCloseTo(24, 0);
    expect(footer!.y - (content!.y + content!.height)).toBeCloseTo(24, 0);
    expect(card!.y + card!.height - (footer!.y + footer!.height)).toBeCloseTo(
      25,
      0,
    );
  });

  test("the title is semibold with no extra line height; the description is muted", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "basic");
    const title = await page
      .locator('[data-slot="card-title"]')
      .evaluate((el) => {
        const c = getComputedStyle(el);
        return { weight: c.fontWeight, lh: c.lineHeight, fs: c.fontSize };
      });
    expect(title.weight).toBe("600");
    expect(parseFloat(title.lh)).toBeCloseTo(parseFloat(title.fs), 0);

    const colors = await page.evaluate(() => {
      const color = (s: string) =>
        getComputedStyle(document.querySelector(s)!).color;
      return [
        color('[data-slot="card-title"]'),
        color('[data-slot="card-description"]'),
      ];
    });
    expect(colors[0]).not.toBe(colors[1]);
  });

  test("the action sits at the end of the header, beside the title", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "action");
    const header = await page
      .locator('[data-slot="card-header"]')
      .boundingBox();
    const action = await page
      .locator('[data-slot="card-action"]')
      .boundingBox();
    const title = await page.locator('[data-slot="card-title"]').boundingBox();

    // the header's right padding is 24 px
    expect(
      header!.x + header!.width - 24 - (action!.x + action!.width),
    ).toBeCloseTo(0, 0);
    expect(action!.x).toBeGreaterThan(title!.x + title!.width - 1);
    // it starts at the top, level with the title row
    expect(action!.y).toBeLessThan(title!.y + title!.height + 12);
  });

  test("a border-b header and a border-t footer take their own padding", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "action");
    const s = await page.evaluate(() => {
      const pad = (sel: string, side: "Top" | "Bottom") =>
        getComputedStyle(document.querySelector(sel)!)[`padding${side}`];
      return {
        headerBottom: pad('[data-slot="card-header"]', "Bottom"),
        footerTop: pad('[data-slot="card-footer"]', "Top"),
      };
    });
    expect(s).toEqual({ headerBottom: "24px", footerTop: "24px" });
  });
});

test.describe("languages", () => {
  test("the text reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "basic", { locale: "en" });
    await expect(page.locator('[data-slot="card-title"]')).toHaveText(
      "Balance",
    );
    await expect(page.getByRole("button", { name: "Pay now" })).toBeVisible();

    await gotoExample("card", "basic", { locale: "sw" });
    await expect(page.locator('[data-slot="card-title"]')).toHaveText("Salio");
    await expect(page.getByRole("button", { name: "Lipa sasa" })).toBeVisible();
  });
});
