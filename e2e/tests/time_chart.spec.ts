// Time chart (class A): columns scale to the axis, only the top segment is
// rounded, the hidden table, the limit line, Kiswahili, and axe on every
// example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["calls_by_hour", "single_series", "hover", "totals"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("time_chart", example, { theme });
        await expect(page.locator('[data-slot="time-chart"]')).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("chart", () => {
  test("a taller stack draws a taller column", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("time_chart", "calls_by_hour");
    const cols = page.locator('[data-slot="time-chart-col"]');
    await expect(cols).toHaveCount(10);
    const heights = await cols.evaluateAll((els) =>
      els.map((el) =>
        [...el.querySelectorAll('[data-slot="time-chart-segment"]')].reduce(
          (n, s) => n + s.getBoundingClientRect().height,
          0,
        ),
      ),
    );
    // 08 holds 3 calls, 10 holds 14
    expect(heights[2]).toBeGreaterThan(heights[0] * 3);
  });

  test("the limit line and its label are drawn", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("time_chart", "calls_by_hour");
    await expect(page.locator('[data-slot="time-chart-cap"]')).toBeVisible();
    await expect(page.getByText("16 channels")).toBeVisible();
  });

  test("a table with the x label carries every number", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("time_chart", "calls_by_hour");
    const table = page.getByRole("table", { name: "Today's calls by hour" });
    await expect(
      table.getByRole("columnheader", { name: "Hour" }),
    ).toBeAttached();
    await expect(table.getByRole("row")).toHaveCount(11);
    await expect(table.getByRole("row", { name: /^10 7 5 2$/ })).toBeAttached();
  });

  test("only the top segment of a stack is rounded", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("time_chart", "calls_by_hour");
    const radii = await page
      .locator('[data-slot="time-chart-col"]')
      .nth(2)
      .locator('[data-slot="time-chart-segment"]')
      .evaluateAll((els) =>
        els.map((el) => parseFloat(getComputedStyle(el).borderTopLeftRadius)),
      );
    expect(radii).toHaveLength(3);
    expect(radii[0]).toBe(0);
    expect(radii[2]).toBeGreaterThan(0);
  });

  test("the legend and the table are in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("time_chart", "calls_by_hour", { locale: "sw" });
    await expect(page.getByText("Wafanyakazi").first()).toBeVisible();
    await expect(
      page.getByRole("columnheader", { name: "Saa" }),
    ).toBeAttached();
  });
});

test("each segment of a stack ends at its true value, with a gap of 2 px", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_chart", "calls_by_hour");
  const off = await page.evaluate(() => {
    const rows = [
      ...document.querySelectorAll('[data-slot="time-chart-table"] tbody tr'),
    ].map((tr) =>
      [...tr.querySelectorAll("td")].map((td) => Number(td.textContent)),
    );
    const axis = 20;
    const wrong: string[] = [];
    document
      .querySelectorAll('[data-slot="time-chart-col"]')
      .forEach((col, i) => {
        const plot = col.getBoundingClientRect();
        let sum = 0;
        const values = rows[i].filter((v) => v > 0);
        col
          .querySelectorAll('[data-slot="time-chart-segment"]')
          .forEach((segment, n) => {
            sum += values[n];
            const top = segment.getBoundingClientRect().top;
            const want = plot.bottom - (plot.height * sum) / axis;
            if (Math.abs(top - want) > 0.5)
              wrong.push(`${i}.${n}: ${top} is not ${want}`);
            const gap = getComputedStyle(segment).borderTopWidth;
            if (gap !== (n ? "2px" : "0px"))
              wrong.push(`${i}.${n}: gap ${gap}`);
          });
      });
    return wrong;
  });
  expect(off).toEqual([]);
});

test("a column shows its panel on hover, inside the chart", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_chart", "hover");
  const chart = page.locator("[data-slot=time-chart]");
  const columns = page.locator("[data-slot=time-chart-col]");
  for (const column of [columns.first(), columns.last()]) {
    const panel = column.locator("[data-slot=time-chart-panel]");
    await expect(panel).toBeHidden();
    await column.hover();
    await expect(panel).toBeVisible();
    const [p, c] = [(await panel.boundingBox())!, (await chart.boundingBox())!];
    expect(p.x).toBeGreaterThanOrEqual(c.x);
    expect(p.x + p.width).toBeLessThanOrEqual(c.x + c.width + 1);
  }
});

test("the columns grow to their height, at once with less motion", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await gotoExample("time_chart", "totals");
  const segment = page.locator("[data-slot=time-chart-segment]").first();
  const height = (await segment.boundingBox())!.height;
  expect(height).toBeGreaterThan(20);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("time_chart", "totals");
  await expect
    .poll(async () => (await segment.boundingBox())!.height)
    .toBeCloseTo(height, 0);
});
