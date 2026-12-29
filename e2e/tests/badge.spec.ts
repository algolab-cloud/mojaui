// Badge (class A): shadcn's label, slightly rounded. This proves what the browser decides:
// the shape and height, the corners that follow the theme, that the text is never clipped (the descender
// check with a "gyp" label), the link focus outline and navigation, the six
// variants, and axe on every example in both themes.
import { test, expect, corners, staticPath } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to links with
// Option+Tab. Elsewhere it is plain Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["variants", "icon", "link"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("badge", example, { theme });
        await expect(
          page.locator('#example-root [data-slot="badge"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shapes", () => {
  test("a badge has rounded-sm corners, is 22 px high with 8 px of side padding", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "variants");
    const badge = page.locator('[data-slot="badge"]').first();
    const box = await badge.boundingBox();
    // 16 px line + 2 x 2 px padding + 2 x 1 px border
    expect(box!.height).toBeCloseTo(22, 0);
    const s = await badge.evaluate((el) => {
      const c = getComputedStyle(el);
      return {
        radius: parseFloat(c.borderTopLeftRadius),
        px: c.paddingLeft,
        fontSize: c.fontSize,
        weight: c.fontWeight,
        overflow: c.overflow,
        whiteSpace: c.whiteSpace,
      };
    });
    expect(s.radius).toBeCloseTo(parseFloat(corners.sm), 1);
    expect(s).toMatchObject({
      px: "8px",
      fontSize: "12px",
      weight: "500",
      overflow: "hidden",
      whiteSpace: "nowrap",
    });
  });

  test("its corners follow the theme, and are never those of a pill", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "variants");
    const badge = page.locator('[data-slot="badge"]').first();
    for (const [radius, px] of [
      ["0rem", 0],
      ["0.375rem", 3.6],
      ["1.375rem", 8],
    ] as const) {
      await page.evaluate(
        (r) => document.documentElement.style.setProperty("--radius", r),
        radius,
      );
      const got = await badge.evaluate((el) =>
        parseFloat(getComputedStyle(el).borderTopLeftRadius),
      );
      expect(got, radius).toBeCloseTo(px, 1);
    }
  });

  test("the six variants do not all look alike", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "variants");
    const looks = await page.locator('[data-slot="badge"]').evaluateAll((els) =>
      els.map((el) => {
        const c = getComputedStyle(el);
        return `${c.backgroundColor}|${c.color}|${c.borderTopColor}`;
      }),
    );
    expect(looks).toHaveLength(6);
    expect(new Set(looks).size).toBeGreaterThanOrEqual(5);
  });

  test("an icon inside is 12 px", async ({ page, gotoExample }) => {
    await gotoExample("badge", "icon");
    const box = await page
      .locator('[data-slot="badge"] > svg')
      .first()
      .boundingBox();
    expect(box!.width).toBeCloseTo(12, 0);
    expect(box!.height).toBeCloseTo(12, 0);
  });
});

// The descender check. A badge clips its content (`overflow-hidden`), so the
// glyphs of "gyp", which reach below the baseline, must fit inside the badge's
// padding box. It measures the real ink of the text with canvas `measureText`
// at the badge's own font, places it on the badge's line box, and compares it
// with the box the badge clips to. A `leading-none` label, or a truncating span
// with a tight line height, fails it.
test.describe("text is not clipped", () => {
  test('the ink of a "gyp" label sits inside the badge, in every variant', async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "variants");

    const results = await page.evaluate(() => {
      const badges = Array.from(
        document.querySelectorAll<HTMLElement>('[data-slot="badge"]'),
      );
      const canvas = document.createElement("canvas");
      const ctx = canvas.getContext("2d")!;
      return badges.map((source) => {
        const el = source.cloneNode(true) as HTMLElement;
        el.textContent = "gyp";
        source.parentElement!.appendChild(el);

        const c = getComputedStyle(el);
        const fontSize = parseFloat(c.fontSize);
        const rect = el.getBoundingClientRect();
        ctx.font = `${c.fontStyle} ${c.fontWeight} ${c.fontSize} ${c.fontFamily}`;
        const m = ctx.measureText("gyp");

        const fontBox = m.fontBoundingBoxAscent + m.fontBoundingBoxDescent;
        const lh =
          c.lineHeight === "normal" ? fontBox : parseFloat(c.lineHeight);
        const contentTop =
          rect.top + parseFloat(c.borderTopWidth) + parseFloat(c.paddingTop);
        const contentHeight =
          rect.height -
          parseFloat(c.borderTopWidth) -
          parseFloat(c.borderBottomWidth) -
          parseFloat(c.paddingTop) -
          parseFloat(c.paddingBottom);
        // the line box is centred in the content box by `items-center`
        const lineTop = contentTop + (contentHeight - lh) / 2;
        const baseline = lineTop + (lh - fontBox) / 2 + m.fontBoundingBoxAscent;
        const inkTop = baseline - m.actualBoundingBoxAscent;
        const inkBottom = baseline + m.actualBoundingBoxDescent;

        // overflow-hidden clips at the padding box
        const clipTop = rect.top + parseFloat(c.borderTopWidth);
        const clipBottom = rect.bottom - parseFloat(c.borderBottomWidth);

        const range = document.createRange();
        range.selectNodeContents(el);
        const text = range.getBoundingClientRect();
        const scrollOverflow = el.scrollHeight - el.clientHeight;
        el.remove();

        return {
          variant: source.dataset.variant,
          lineHeight: lh,
          fontSize,
          slackTop: inkTop - clipTop,
          slackBottom: clipBottom - inkBottom,
          textTop: text.top - clipTop,
          textBottom: clipBottom - text.bottom,
          scrollOverflow,
        };
      });
    });

    expect(results).toHaveLength(6);
    for (const r of results) {
      const why = JSON.stringify(r);
      // the line is taller than the type, so a descender has room
      expect(r.lineHeight, why).toBeGreaterThanOrEqual(r.fontSize * 1.25);
      // ink of g, y and p is inside the clip box, top and bottom
      expect(r.slackTop, `top ${why}`).toBeGreaterThanOrEqual(-0.5);
      expect(r.slackBottom, `bottom ${why}`).toBeGreaterThanOrEqual(-0.5);
      // the text's own box is inside it too, and nothing scrolls
      expect(r.textTop, `text top ${why}`).toBeGreaterThanOrEqual(-0.5);
      expect(r.textBottom, `text bottom ${why}`).toBeGreaterThanOrEqual(-0.5);
      expect(r.scrollOverflow, `scroll ${why}`).toBeLessThanOrEqual(0);
    }
  });

  test("the badges with descenders in the examples show whole", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "icon");
    for (const text of ["Typography", "Jogging"]) {
      const badge = page.locator('[data-slot="badge"]', { hasText: text });
      const { client, scroll } = await badge.evaluate((el) => ({
        client: el.clientHeight,
        scroll: el.scrollHeight,
      }));
      expect(scroll, text).toBeLessThanOrEqual(client);
    }
  });
});

test.describe("links", () => {
  test("a badge link takes the 2px focus outline on Tab", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("badge", "link", { theme });
      await page.keyboard.press(tabKey(browserName));
      const first = page.locator('a[data-slot="badge"]').first();
      await expect(first).toBeFocused();
      await expect
        .poll(() =>
          first.evaluate((el) => {
            const s = getComputedStyle(el);
            return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
          }),
        )
        .toBe("solid 2px 2px");
    });
  });

  test("Enter follows a navigate link; a span is not focusable", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "link");
    const link = page.locator(`a[href="${staticPath("/components/badge")}"]`);
    await link.focus();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/\/components\/badge/);

    await gotoExample("badge", "variants");
    await expect(page.locator('a[data-slot="badge"]')).toHaveCount(0);
    await expect(page.locator('span[data-slot="badge"]')).toHaveCount(6);
  });
});

test.describe("languages", () => {
  test("the labels read in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("badge", "variants", { locale: "en" });
    await expect(page.getByText("Secondary", { exact: true })).toBeVisible();
    await gotoExample("badge", "variants", { locale: "sw" });
    await expect(page.getByText("Ya pili", { exact: true })).toBeVisible();
    await expect(page.getByText("Secondary", { exact: true })).toHaveCount(0);
  });
});
