// Skeleton (class A): this proves what the browser decides: the pulse (and
// that it stops under reduced motion), that the block is not invisible against
// its background in either theme, the sizes the caller gives it, and axe on
// every example in both themes.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["card", "list"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("skeleton", example, { theme });
        await expect(
          page.locator('#example-root [data-slot="skeleton"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

// WCAG asks no contrast of a placeholder, but a skeleton that cannot be seen is
// no skeleton. Measures the block against the nearest opaque background behind
// it, in sRGB, as the browser paints it.
async function contrast(
  page: import("@playwright/test").Page,
  selector: string,
) {
  return page.evaluate((sel) => {
    const canvas = document.createElement("canvas");
    canvas.width = canvas.height = 1;
    const ctx = canvas.getContext("2d", { willReadFrequently: true })!;
    const rgba = (css: string) => {
      ctx.clearRect(0, 0, 1, 1);
      ctx.fillStyle = "#000";
      ctx.fillStyle = css;
      ctx.fillRect(0, 0, 1, 1);
      return Array.from(ctx.getImageData(0, 0, 1, 1).data);
    };
    const lum = ([r, g, b]: number[]) => {
      const f = (v: number) => {
        const s = v / 255;
        return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
      };
      return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
    };
    const el = document.querySelector(sel)!;
    const fg = rgba(getComputedStyle(el).backgroundColor);
    let bgCss = "rgb(255, 255, 255)";
    for (let p = el.parentElement; p; p = p.parentElement) {
      const c = rgba(getComputedStyle(p).backgroundColor);
      if (c[3] === 255) {
        bgCss = getComputedStyle(p).backgroundColor;
        break;
      }
    }
    const bg = rgba(bgCss);
    const [hi, lo] = [lum(fg), lum(bg)].sort((a, b) => b - a);
    return {
      fg,
      bg,
      ratio: (hi + 0.05) / (lo + 0.05),
      delta: Math.max(...fg.slice(0, 3).map((v, i) => Math.abs(v - bg[i]))),
    };
  }, selector);
}

test.describe("visibility", () => {
  test("the block differs from the background it sits on, in both themes", async ({
    page,
    gotoExample,
    forEachTheme,
  }, testInfo) => {
    await forEachTheme(async (theme) => {
      await gotoExample("skeleton", "card", { theme });
      const m = await contrast(page, '[data-slot="skeleton"]');
      testInfo.annotations.push({
        type: `contrast-${theme}`,
        description: `${m.ratio.toFixed(3)}:1, max channel difference ${m.delta}`,
      });
      // it has a fill at all (a transparent block would "differ" from anything)
      expect(m.fg[3], JSON.stringify(m)).toBe(255);
      // shadcn's `bg-accent` is a quiet fill; it must at least be a visible step
      expect(m.delta, JSON.stringify(m)).toBeGreaterThanOrEqual(8);
      expect(m.ratio, JSON.stringify(m)).toBeGreaterThan(1.04);
    });
  });

  test("the card example's blocks are visible inside a card too", async ({
    page,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("skeleton", "list", { theme });
      const m = await contrast(page, '[data-slot="skeleton"]');
      expect(m.fg[3], JSON.stringify(m)).toBe(255);
      expect(m.delta, JSON.stringify(m)).toBeGreaterThanOrEqual(8);
    });
  });
});

test.describe("motion", () => {
  test("it pulses, and stops under reduced motion", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("skeleton", "card");
    const pulse = await page
      .locator('[data-slot="skeleton"]')
      .first()
      .evaluate((el) => {
        const c = getComputedStyle(el);
        return { name: c.animationName, iterations: c.animationIterationCount };
      });
    expect(pulse).toEqual({ name: "pulse", iterations: "infinite" });

    await page.emulateMedia({ reducedMotion: "reduce" });
    const still = await page
      .locator('[data-slot="skeleton"]')
      .first()
      .evaluate((el) => getComputedStyle(el).animationName);
    expect(still).toBe("none");
  });
});

test.describe("shapes", () => {
  test("the caller's classes size it and shape it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("skeleton", "card");
    const blocks = page.locator('[data-slot="skeleton"]');
    await expect(blocks).toHaveCount(3);

    const avatar = blocks.first();
    const box = await avatar.boundingBox();
    expect(box!.width).toBeCloseTo(48, 0);
    expect(box!.height).toBeCloseTo(48, 0);
    const avatarRadius = await avatar.evaluate((el) =>
      parseFloat(getComputedStyle(el).borderTopLeftRadius),
    );
    expect(avatarRadius).toBeGreaterThanOrEqual(24);

    const line = blocks.nth(1);
    const lineBox = await line.boundingBox();
    expect(lineBox!.width).toBeCloseTo(250, 0);
    expect(lineBox!.height).toBeCloseTo(16, 0);
    await expect(line).toHaveCSS("border-top-left-radius", corners.md);
  });

  test("a skeleton says nothing to a screen reader; the region says it is busy", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("skeleton", "card");
    await expect(page.locator('[aria-busy="true"]')).toHaveCount(1);
    await expect(page.locator('[data-slot="skeleton"]').first()).toHaveText("");
  });
});
