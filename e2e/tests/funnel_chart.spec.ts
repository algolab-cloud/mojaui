// Funnel chart (class A): one segment per stage, the hidden table, Kiswahili,
// and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "colors", "large_numbers"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("funnel_chart", example, { theme });
        await expect(
          page.locator('[data-slot="funnel-chart"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("funnel", () => {
  test("every stage is drawn side by side and has a visible shape", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("funnel_chart", "basic");
    const stages = page.locator("[data-funnel-stage]");
    await expect(stages).toHaveCount(4);
    const boxes = await stages.evaluateAll((els) =>
      els.map((el) => el.getBoundingClientRect().x),
    );
    expect([...boxes].sort((a, b) => a - b)).toEqual(boxes);
    const path = await page
      .locator("[data-funnel-stage] svg path")
      .last()
      .boundingBox();
    expect(path!.height).toBeGreaterThan(5);
  });

  test("the chart is one named image and a table carries the numbers", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("funnel_chart", "basic");
    await expect(
      page.getByRole("img", { name: "Bills from issued to paid" }),
    ).toBeVisible();
    const table = page.getByRole("table", {
      name: "Bills from issued to paid",
    });
    await expect(table.getByRole("row")).toHaveCount(5);
    await expect(
      table.getByRole("row", { name: /Paid in full 540 45%/ }),
    ).toBeAttached();
  });

  test("the table is in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("funnel_chart", "basic", { locale: "sw" });
    await expect(
      page.getByRole("columnheader", { name: "Sehemu ya hatua ya kwanza" }),
    ).toBeAttached();
  });
});

test("the hidden table never widens a 390 px screen, in Kiswahili too", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  for (const example of EXAMPLES) {
    await gotoExample("funnel_chart", example, { locale: "sw" });
    const overflow = await page.evaluate(
      () => document.documentElement.scrollWidth - window.innerWidth,
    );
    expect(overflow).toBeLessThanOrEqual(0);
  }
});

test("each stage is as tall as its share, and the stages stay 4 px apart", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("funnel_chart", "basic");
  const stages = await page.locator("[data-funnel-stage]").evaluateAll((els) =>
    els.map((el) => {
      const box = el.getBoundingClientRect();
      const [, top, bottom] = el
        .querySelector("path")!
        .getAttribute("d")!
        .match(/^M 0 ([\d.]+) .* 0 ([\d.]+) Z$/)!;
      return {
        left: box.left,
        right: box.right,
        height: Number(bottom) - Number(top),
      };
    }),
  );
  const values = [1200, 960, 610, 540];
  stages.forEach((stage, i) => {
    expect(stage.height / stages[0].height).toBeCloseTo(
      values[i] / values[0],
      2,
    );
    if (i) expect(stage.left - stages[i - 1].right).toBeCloseTo(4, 1);
  });
});

test.describe("numbers are never cut", () => {
  const cut = (els: Element[]) =>
    els
      .flatMap((el) => [el, ...el.querySelectorAll("*")])
      .filter(
        (el) =>
          el.scrollWidth > el.clientWidth + 1 &&
          getComputedStyle(el).display !== "inline",
      )
      .map((el) => el.textContent?.trim());

  for (const width of [320, 390, 640, 820, 1440]) {
    for (const example of EXAMPLES) {
      test(`${example} at ${width} px`, async ({ page, gotoExample }) => {
        await page.setViewportSize({ width, height: 900 });
        await gotoExample("funnel_chart", example, { locale: "sw" });
        const charts = page.locator('[data-slot="funnel-chart"]');
        for (const chart of await charts.all()) {
          // the numbers stand either inside the drawing or in the list, never in both
          const inside = await chart
            .locator('[data-slot="funnel-chart-value"]')
            .first()
            .isVisible();
          const list = chart.locator('[data-slot="funnel-chart-list"]');
          await expect(list).toBeVisible({ visible: !inside });
          const values = inside
            ? chart.locator('[data-slot="funnel-chart-value"]')
            : list.locator("li");
          expect(await values.evaluateAll(cut)).toEqual([]);
          if (inside) {
            // a value box stays within its own stage
            const over = await values.evaluateAll((els) =>
              els.map(
                (el) =>
                  el.firstElementChild!.getBoundingClientRect().width -
                  el.clientWidth,
              ),
            );
            expect(Math.max(...over)).toBeLessThanOrEqual(0);
          }
        }
      });
    }
  }

  test("large numbers stand in the list on a phone and inside the drawing when it is wide", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 390, height: 900 });
    await gotoExample("funnel_chart", "large_numbers");
    const chart = page.locator('[data-slot="funnel-chart"]').first();
    await expect(
      chart.getByRole("listitem", { includeHidden: true }).first(),
    ).toHaveText(/Billed\s*1,248,500,000\s*100%/);
    await expect(
      chart.locator('[data-slot="funnel-chart-value"]').first(),
    ).toBeHidden();
    await page.setViewportSize({ width: 1440, height: 900 });
    await expect(
      chart.locator('[data-slot="funnel-chart-value"]').first(),
    ).toBeVisible();
    await expect(chart.locator('[data-slot="funnel-chart-list"]')).toBeHidden();
  });
});
