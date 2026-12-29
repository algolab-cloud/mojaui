// Card (class A): shadcn's surface. This proves what the browser decides: the
// the xl radius, the 1 px border, the shadow, the 24 px padding and gaps, the
// action placed at the end of the header, the Kiswahili text, and axe on every
// example in both themes.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "variants",
  "frame",
  "usage",
  "feature",
  "deck",
  "action",
  "plain",
  "link",
  "tones",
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
  test("the card is rounded-xl, 1px bordered, shadowed, padded 24", async ({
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
    expect(s.radius).toBe(corners.xl);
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

test.describe("frame", () => {
  test("the panels are raised on the tray, 4 px in, with a smaller corner", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("card", "frame");
    const s = await page.evaluate(() => {
      const card = document.querySelector('[data-slot="card"]')!;
      const panels = [...card.querySelectorAll('[data-slot="card-content"]')];
      const [tray, first, second] = [card, ...panels].map((el) =>
        el.getBoundingClientRect(),
      );
      const c = getComputedStyle(panels[0]);
      return {
        count: panels.length,
        inset: first.left - tray.left,
        gap: second.top - first.bottom,
        radius: c.borderTopLeftRadius,
        sameFill: c.backgroundColor === getComputedStyle(card).backgroundColor,
      };
    });
    // 1 px of border and 4 px of tray
    expect(s).toEqual({
      count: 2,
      inset: 5,
      gap: 4,
      radius: corners.lg,
      sameFill: false,
    });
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

test("the title's link covers the card, and the button stays above it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("card", "link");
  const card = page.locator("[data-slot=card]").first();
  const hit = (at: "corner" | "button") =>
    card.evaluate((el, where) => {
      const box = (
        where === "button" ? el.querySelector("button")! : el
      ).getBoundingClientRect();
      const [x, y] =
        where === "button"
          ? [box.x + box.width / 2, box.y + box.height / 2]
          : [box.x + 24, box.bottom - 8];
      return document.elementFromPoint(x, y)?.closest("a, button")?.tagName;
    }, at);
  expect(await hit("corner")).toBe("A");
  expect(await hit("button")).toBe("BUTTON");

  // it answers the pointer and stays where it is
  const before = await card.boundingBox();
  await card.hover({ position: { x: 24, y: 24 } });
  await page.waitForTimeout(400);
  expect(await card.boundingBox()).toEqual(before);
});
