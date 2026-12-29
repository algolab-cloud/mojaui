// Typography (class A): the sizes and weights of shadcn's typography page as the
// browser computes them, the logical (right-to-left) edges of the quote and the
// list, and axe on every example in both themes.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["article", "text_styles"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("typography", example, { theme });
        await expect(page.locator("#example")).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("the article", () => {
  test("headings step down 36, 30, 24 and 20 px, in the right elements", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("typography", "article");
    const sizes: Record<string, string> = {
      h1: "36px",
      h2: "30px",
      h3: "24px",
      h4: "20px",
    };
    for (const [tag, size] of Object.entries(sizes)) {
      const heading = page.locator(`#example ${tag}`).first();
      await expect(heading).toBeVisible();
      expect(
        await heading.evaluate((el) => getComputedStyle(el).fontSize),
        tag,
      ).toBe(size);
    }
    const weights = await page
      .locator("#example h1, #example h2")
      .evaluateAll((els) => els.map((el) => getComputedStyle(el).fontWeight));
    expect(weights).toEqual(["800", "600"]);
    // h2 has the rule under it
    const border = await page
      .locator("#example h2")
      .evaluate((el) => getComputedStyle(el).borderBottomWidth);
    expect(border).toBe("1px");
  });

  test("a paragraph has 28px lines and the lead is larger and muted", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("typography", "article");
    const p = page.locator('[data-slot="typography-p"]').first();
    expect(await p.evaluate((el) => getComputedStyle(el).lineHeight)).toBe(
      "28px",
    );
    const lead = page.locator('[data-slot="typography-lead"]');
    expect(await lead.evaluate((el) => getComputedStyle(el).fontSize)).toBe(
      "20px",
    );
    const colours = await page.evaluate(() => ({
      lead: getComputedStyle(
        document.querySelector('[data-slot="typography-lead"]')!,
      ).color,
      p: getComputedStyle(document.querySelector('[data-slot="typography-p"]')!)
        .color,
    }));
    expect(colours.lead).not.toBe(colours.p);
  });

  test("the quote has a 2px rule at the start and the list has bullets", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("typography", "article");
    const quote = page.locator("blockquote");
    const style = await quote.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        rule: s.borderInlineStartWidth,
        pad: s.paddingInlineStart,
        font: s.fontStyle,
      };
    });
    expect(style).toEqual({ rule: "2px", pad: "24px", font: "italic" });

    const list = page.locator("ul");
    expect(
      await list.evaluate((el) => getComputedStyle(el).listStyleType),
    ).toBe("disc");
    expect(
      await list.evaluate((el) => getComputedStyle(el).marginInlineStart),
    ).toBe("24px");
  });

  test("inline code is monospace, semibold, on a muted fill with rounded-xs corners", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("typography", "article");
    const code = page.locator("#example code");
    const style = await code.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        family: s.fontFamily,
        weight: s.fontWeight,
        radius: s.borderTopLeftRadius,
        fill: s.backgroundColor,
      };
    });
    expect(style.family).toMatch(/mono|Menlo|Consolas|Courier/i);
    expect(style.weight).toBe("600");
    expect(style.radius).toBe(corners.xs);
    expect(style.fill).not.toBe("rgba(0, 0, 0, 0)");
  });

  test("in a right-to-left page the quote's rule and the list's indent move to the right", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("typography", "article");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl"),
    );
    const quote = await page.locator("blockquote").evaluate((el) => {
      const s = getComputedStyle(el);
      return { right: s.borderRightWidth, left: s.borderLeftWidth };
    });
    expect(quote).toEqual({ right: "2px", left: "0px" });
    const list = await page.locator("ul").evaluate((el) => {
      const s = getComputedStyle(el);
      return { right: s.marginRight, left: s.marginLeft };
    });
    expect(list).toEqual({ right: "24px", left: "0px" });
  });
});

test.describe("text styles", () => {
  test("large, small and muted have their sizes", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("typography", "text_styles");
    const size = (slot: string) =>
      page.locator(`[data-slot="typography-${slot}"]`).evaluate((el) => {
        const s = getComputedStyle(el);
        return `${s.fontSize}/${s.fontWeight}`;
      });
    expect(await size("large")).toBe("18px/600");
    expect(await size("small")).toBe("14px/500");
    expect(await size("muted")).toBe("14px/400");
  });
});

test.describe("languages", () => {
  test("the article reads in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("typography", "article", { locale: "sw" });
    await expect(
      page.getByRole("heading", {
        level: 1,
        name: "Kutunza hesabu za duka dogo",
      }),
    ).toBeVisible();
    await expect(page.getByText("Keeping the books")).toHaveCount(0);
  });
});
