// Stat (class A): open by default, the inline graph, the framed band, the
// change spoken for screen readers, Kiswahili, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["open", "framed", "sparkline"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("stat", example, { theme });
        await expect(
          page.locator('[data-slot="stat"], [data-slot="sparkline"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("open layout", () => {
  test("the band has no frame and each stat draws a mini graph", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("stat", "open");
    const band = page.locator('[data-slot="stat-band"]');
    const frame = await band.evaluate((el) => {
      const s = getComputedStyle(el);
      return { border: s.borderTopWidth, radius: s.borderTopLeftRadius };
    });
    expect(frame.border).toBe("0px");
    expect(frame.radius).toBe("0px");
    await expect(band.locator('[data-slot="sparkline"]')).toHaveCount(3);
    const graph = await band
      .locator('[data-slot="sparkline"]')
      .first()
      .boundingBox();
    expect(graph!.width).toBeGreaterThan(40);
  });

  test("the framed band draws a border and thin dividers", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("stat", "framed");
    const band = page.locator('[data-slot="stat-band"]');
    expect(
      await band.evaluate((el) => getComputedStyle(el).borderTopWidth),
    ).toBe("1px");
    const stat = band.locator('[data-slot="stat"]').nth(1);
    expect(
      await stat.evaluate((el) => getComputedStyle(el).borderInlineStartWidth),
    ).toBe("1px");
  });

  test("the figures are tabular", async ({ page, gotoExample }) => {
    await gotoExample("stat", "open");
    const v = await page
      .locator("[data-stat-value]")
      .first()
      .evaluate((el) => getComputedStyle(el).fontVariantNumeric);
    expect(v).toContain("tabular-nums");
  });

  test("a change is read aloud with its direction", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("stat", "open");
    await expect(page.getByText("Up 12%")).toHaveCount(1);
    await expect(page.getByText("Down 3%")).toHaveCount(1);
  });

  test("a named graph is an image", async ({ page, gotoExample }) => {
    await gotoExample("stat", "sparkline");
    await expect(
      page.getByRole("img", { name: "Rising, from 3 to 12" }),
    ).toBeVisible();
  });
});

test.describe("languages", () => {
  test("the change and the limit word are in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("stat", "open", { locale: "sw" });
    await expect(page.getByText("Imepanda 12%")).toHaveCount(1);
    await expect(page.getByText("kati ya 16")).toBeVisible();
  });
});

test("a rolling number is never cut, also in a narrow column", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("stat", "live");
  for (const width of [640, 480, 360, 320]) {
    await page.setViewportSize({ width, height: 600 });
    const cut = await page.locator("[data-stat-value]").evaluateAll(
      (els) =>
        els.filter((el) => {
          const marks = el.querySelector("[aria-hidden]")!;
          const end = marks.getBoundingClientRect().right;
          for (let up = marks.parentElement; up; up = up.parentElement)
            if (
              getComputedStyle(up).overflowX !== "visible" &&
              up.getBoundingClientRect().right < end - 0.5
            )
              return true;
          return end > window.innerWidth;
        }).length,
    );
    expect(cut, `at ${width} px`).toBe(0);
  }
});
