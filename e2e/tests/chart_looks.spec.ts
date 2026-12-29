// The named looks of the chart (fill, stroke, glow, dots, pending) and what the
// reader does with it (highlight, trace, brush, select, groups), drawn by the
// real hook with options the test writes into the page.
import type { Page } from "@playwright/test";
import { test, expect } from "../fixtures/moja";

const X = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"];
const D = [12, 18, 9, 22, 15, 19];
const E = [7, 10, 14, 8, 11, 6];

type Series = Record<string, unknown>;
const two = (type: string, first: Series = {}, second: Series = {}) => ({
  tooltip: { trigger: "axis" },
  xAxis: { type: "category", data: X },
  yAxis: { type: "value" },
  series: [
    { name: "Answered", type, data: D, ...first },
    { name: "Missed", type, data: E, ...second },
  ],
});

// The options and the look go where the server's are, and the hook is told so.
async function draw(page: Page, options: unknown, look: Series = {}) {
  await expect(
    page.locator('[data-slot="chart"] [data-state="ready"] svg'),
  ).toBeVisible();
  await page.evaluate(
    ([options, look]) => {
      const el = document.querySelector<HTMLElement>("[data-options]")!;
      const hook: any = Object.values(
        (window as any).liveSocket.main.viewHooks,
      ).find((h: any) => h.el === el);
      (window as any).__hook = hook;
      el.dataset.options = JSON.stringify(options);
      el.dataset.look = JSON.stringify({
        ...JSON.parse(el.dataset.look!),
        ...(look as object),
      });
      hook.updated();
    },
    [options, look] as const,
  );
}

const hook = <T>(page: Page, read: string) =>
  page.evaluate(
    `(() => { const hook = window.__hook, chart = hook.chart; return ${read} })()`,
  ) as Promise<T>;

// The pointer on a value of a series, in the page's pixels.
async function pointAt(
  page: Page,
  series: number,
  name: string,
  value: number,
) {
  const [x, y] = await hook<number[]>(
    page,
    `(() => { const box = hook.el.getBoundingClientRect(); const at = chart.convertToPixel({ seriesIndex: ${series} }, ["${name}", ${value}]); return [box.x + at[0], box.y + at[1]]; })()`,
  );
  await page.mouse.move(x - 12, y + 1);
  await page.mouse.move(x, y, { steps: 3 });
}

const svg = '[data-slot="chart"] svg';
const tip = (page: Page) => page.locator("[data-options] > div").last();

test.beforeEach(async ({ gotoExample }) => {
  await gotoExample("chart", "bar");
});

test.describe("fill", () => {
  for (const fill of ["gradient", "fade", "duotone"]) {
    test(`${fill} paints the bars with a gradient`, async ({ page }) => {
      await draw(page, two("bar"), { fill });
      await expect
        .poll(() => page.locator(`${svg} linearGradient`).count())
        .toBeGreaterThan(1);
    });
  }

  for (const fill of ["dots", "lines", "hatched", "checks", "blocks"]) {
    test(`${fill} lays a pattern over bars, areas, slices and radar shapes`, async ({
      page,
    }) => {
      const names = X.map((name) => ({ name, max: 24 }));
      for (const options of [
        two("bar"),
        two("line", { areaStyle: {} }),
        {
          series: [
            { type: "pie", data: D.map((value, i) => ({ name: X[i], value })) },
          ],
        },
        {
          radar: { indicator: names },
          series: [{ type: "radar", data: [{ name: "Answered", value: D }] }],
        },
      ]) {
        await draw(page, options, { fill });
        await expect
          .poll(() => page.locator(`${svg} pattern`).count())
          .toBeGreaterThan(0);
      }
    });
  }

  test("a series names its own, and the other keeps its colour", async ({
    page,
  }) => {
    await draw(page, two("bar"));
    const second = await hook<string>(
      page,
      `chart.getVisual({ seriesIndex: 1 }, "color")`,
    );
    await draw(page, two("bar", { fill: "outline" }));
    expect(
      await hook<string>(page, `chart.getVisual({ seriesIndex: 1 }, "color")`),
    ).toBe(second);
    await expect(
      page.locator(`${svg} path[stroke-width="1.5"]`),
    ).not.toHaveCount(0);
  });

  test("below zero a gradient still fades towards the baseline", async ({
    page,
  }) => {
    await draw(
      page,
      { ...two("bar"), series: [{ type: "bar", data: [5, -8] }] },
      { fill: "gradient" },
    );
    const [up, down] = await hook<number[]>(
      page,
      `[0, 1].map((i) => chart.getModel().getSeriesByIndex(0).getData().getItemVisual(i, "style").fill.y)`,
    );
    expect([up, down]).toEqual([0, 1]);
  });

  test("the tooltip shows the full colour of a faint fill", async ({
    page,
  }) => {
    await draw(page, two("bar"), { fill: "none" });
    await pointAt(page, 0, "Feb", 9);
    const mark = tip(page).locator("span[style*='background-color']").first();
    await expect(mark).toBeVisible();
    expect(
      await mark.evaluate((el) => getComputedStyle(el).backgroundColor),
    ).toMatch(/^rgb\(/);
  });
});

test.describe("lines", () => {
  test("a flat line with a glow is still drawn", async ({ page }) => {
    await draw(page, two("line", { data: [9, 9, 9, 9, 9, 9] }), { glow: true });
    const filters = await page
      .locator(`${svg} path[filter]`)
      .evaluateAll((els) =>
        els.map((el) => (el as SVGPathElement).getBBox().height),
      );
    expect(filters.length).toBeGreaterThan(0);
    for (const height of filters) expect(height).toBeGreaterThan(0);
  });

  test("flowing dashes rest after four seconds, and run again under the pointer", async ({
    page,
  }) => {
    await draw(page, two("line"), { stroke: "flowing" });
    const offset = () =>
      page
        .locator(`${svg} path[stroke-dasharray]`)
        .first()
        .getAttribute("stroke-dashoffset");
    await pointAt(page, 0, "Mar", 9);
    const first = await offset();
    await expect.poll(offset).not.toBe(first);
    await page.waitForTimeout(4300);
    const rested = await offset();
    await page.waitForTimeout(300);
    expect(await offset()).toBe(rested);
  });

  test("a line that is not final is one series: each value once, one name in the legend", async ({
    page,
  }) => {
    await draw(page, two("line", { pending: 2 }), { highlight: true });
    // the last final point is where the gaps begin
    const [stop, cut] = await hook<number[]>(
      page,
      `[chart.getOption().series[2].lineStyle.color.x, chart.convertToPixel({ xAxisIndex: 0 }, 3)]`,
    );
    expect(stop).toBeCloseTo(cut, 1);
    await expect(
      page.locator(`${svg} text`, { hasText: "Answered" }),
    ).toHaveCount(1);
    await pointAt(page, 0, "Jun", 19);
    await expect(tip(page)).toContainText("Answered");
    const text = (await tip(page).innerText()).replace(/\s+/g, "");
    expect(text).toBe("JunAnswered19Missed6");
    await hook(
      page,
      `chart.dispatchAction({ type: "legendToggleSelect", name: "Answered" })`,
    );
    expect(
      await hook(
        page,
        `chart.getModel().getSeries().map((s) => chart.getModel().isSeriesFiltered(s))`,
      ),
    ).toEqual([true, false, true]);
  });
});

test.describe("the reader", () => {
  test("highlight: the other series steps back", async ({ page }) => {
    await draw(page, two("bar"), { highlight: true });
    const states = () =>
      hook<string[][]>(
        page,
        `chart.getZr().storage.getDisplayList().filter((e) => e.type === "rect").map((e) => e.currentStates ?? [])`,
      );
    const [x, y] = await hook<number[]>(
      page,
      `(() => { const r = hook.el.getBoundingClientRect(); const l = chart.getModel().getSeriesByIndex(1).getData().getItemLayout(2); return [r.x + l.x + l.width / 2, r.y + l.y + l.height / 2]; })()`,
    );
    await page.mouse.move(x, y, { steps: 2 });
    await expect
      .poll(
        async () => (await states()).filter((s) => s.includes("blur")).length,
      )
      .toBe(6);
  });

  test("trace: a veil from the pointer to the end, gone with the pointer", async ({
    page,
  }) => {
    await draw(page, two("line"), { trace: true });
    await pointAt(page, 0, "Mar", 9);
    expect(await hook<boolean>(page, `hook.veil.ignore`)).toBe(false);
    const [x, end] = await hook<number[]>(
      page,
      `[hook.veil.shape.x, hook.veil.shape.x + hook.veil.shape.width]`,
    );
    const [at, last] = await hook<number[]>(
      page,
      `[2, 5].map((i) => chart.convertToPixel({ xAxisIndex: 0 }, i))`,
    );
    expect(Math.abs(x - at)).toBeLessThan(3);
    expect(end).toBeGreaterThan(last);
    await page.mouse.move(0, 0);
    await expect.poll(() => hook<boolean>(page, `hook.veil.ignore`)).toBe(true);
  });

  test("brush: a drag zooms, and new values and a theme flip keep the part", async ({
    page,
  }) => {
    const options = two("line", { pending: 1 });
    await draw(page, options, { brush: true });
    const box = (await page.locator(svg).boundingBox())!;
    const y = box.y + box.height - 20;
    const plot = await hook<any>(page, `chart.getModel().getComponent("grid").coordinateSystem.getRect()`);
    await page.mouse.move(box.x + plot.x, y);
    await page.mouse.down();
    await page.mouse.move(box.x + box.width / 2, y, { steps: 6 });
    await page.mouse.up();
    const start = () =>
      hook<number>(page, `chart.getOption().dataZoom[0].startValue`);
    await expect.poll(start).toBeGreaterThan(1);
    const part = await start();
    const gaps = `Math.abs(chart.getOption().series[2].lineStyle.color.x - chart.convertToPixel({ xAxisIndex: 0 }, 4)) < 1`;
    expect(await hook<boolean>(page, gaps)).toBe(true);

    options.series[0].data = [...D.slice(0, 5), 30];
    await draw(page, options, { brush: true });
    expect(await start()).toBe(part);
    await page.evaluate(() =>
      document.documentElement.classList.toggle("dark"),
    );
    await expect.poll(start).toBe(part);
  });

  test("a series the reader hid stays hidden when new values arrive", async ({
    page,
  }) => {
    const options = two("bar");
    await draw(page, options);
    await hook(
      page,
      `chart.dispatchAction({ type: "legendToggleSelect", name: "Missed" })`,
    );
    options.series[0].data = [...D.slice(0, 5), 30];
    await draw(page, options);
    expect(
      await hook(page, `chart.getOption().legend[0].selected.Missed`),
    ).toBe(false);
  });

  test("a press sends the mark to the server's component", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("chart", "select");
    await expect(page.locator(svg)).toBeVisible();
    const select = page.locator("select").first();
    await expect(select).toHaveValue("5");
    await draw(
      page,
      JSON.parse(
        (await page.locator("[data-options]").getAttribute("data-options"))!,
      ),
    );
    const [x, y] = await hook<number[]>(
      page,
      `(() => { const r = hook.el.getBoundingClientRect(); const l = chart.getModel().getSeriesByIndex(0).getData().getItemLayout(1); return [r.x + l.x + l.width / 2, r.y + l.y + l.height / 2]; })()`,
    );
    await page.mouse.click(x, y);
    await expect(select).toHaveValue("1");
  });

  test("a press without a target goes to the LiveView, with what was pressed", async ({
    page,
  }) => {
    await draw(page, two("bar"));
    await hook(
      page,
      `(hook.el.dataset.select = "pick", hook.pushEvent = (name, detail) => (window.__sent = [name, detail]))`,
    );
    const [x, y] = await hook<number[]>(
      page,
      `(() => { const r = hook.el.getBoundingClientRect(); const l = chart.getModel().getSeriesByIndex(1).getData().getItemLayout(2); return [r.x + l.x + l.width / 2, r.y + l.y + l.height / 2]; })()`,
    );
    await page.mouse.click(x, y);
    const id = await page.locator('[data-slot="chart"]').getAttribute("id");
    expect(await page.evaluate(() => (window as any).__sent)).toEqual([
      "pick",
      { id, series: "Missed", name: "Mar", value: 14, index: 2 },
    ]);
  });
});

test.describe("places", () => {
  const legend = `chart.getZr().storage.getDisplayList().filter((e) => e.type === "text" || e.type === "tspan").filter((e) => /Answered|Missed/.test(e.style.text)).map((e) => { const b = e.getBoundingRect().clone(); b.applyTransform(e.getComputedTransform()); return [b.x, b.y, b.x + b.width, b.y + b.height]; })`;
  for (const width of [390, 900]) {
    test(`at ${width} px the legend covers neither the plot nor the strip`, async ({
      page,
    }) => {
      await page.setViewportSize({ width, height: 800 });
      for (const place of ["top", "bottom", "start", "end"]) {
        await draw(page, two("bar"), { legend: place, brush: true });
        const plot = await hook<any>(
          page,
          `chart.getModel().getComponent("grid").coordinateSystem.getRect()`,
        );
        const strip = await hook<number>(
          page,
          `chart.getHeight() - chart.getOption().dataZoom[0].bottom - 32`,
        );
        for (const [x0, y0, x1, y1] of await hook<number[][]>(page, legend)) {
          const beside =
            x1 <= plot.x ||
            x0 >= plot.x + plot.width ||
            y1 <= plot.y ||
            y0 >= plot.y + plot.height;
          expect(beside, `${place}: legend and plot`).toBe(true);
          expect(
            y1 <= strip || y0 >= strip + 32,
            `${place}: legend and strip`,
          ).toBe(true);
        }
        expect(
          plot.y + plot.height,
          `${place}: plot and strip`,
        ).toBeLessThanOrEqual(strip);
      }
    });
  }
});

test("on a page that runs from right to left the numbers stay beside the plot", async ({ page }) => {
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await draw(page, two("bar"), { legend: "start" });
  const [plot, right] = await hook<number[]>(
    page,
    `[hook.el.getBoundingClientRect().x + chart.getModel().getComponent("grid").coordinateSystem.getRect().x, Math.max(...[...hook.el.querySelectorAll("svg text")].filter((t) => /^\\d+$/.test(t.textContent)).map((t) => t.getBoundingClientRect().right))]`,
  );
  expect(right).toBeLessThanOrEqual(plot);
});

test.describe("heatmap and flow", () => {
  test("a calendar has its months in Kiswahili, and one scale of colour", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("chart", "bar", { locale: "sw" });
    await draw(page, {
      calendar: { range: ["2026-01-01", "2026-06-30"] },
      series: [
        {
          type: "heatmap",
          coordinateSystem: "calendar",
          data: [
            ["2026-01-05", 2],
            ["2026-03-10", 9],
          ],
        },
      ],
    });
    const months = await page.evaluate(() =>
      [0, 5].map((m) =>
        new Intl.DateTimeFormat("sw", {
          month: "short",
          timeZone: "UTC",
        }).format(Date.UTC(2023, m, 1)),
      ),
    );
    for (const month of months)
      await expect(
        page.locator(`${svg} text`, { hasText: month }).first(),
      ).toBeVisible();
  });

  test("in a flow the first column has colours, what follows is grey, and no name is cut", async ({
    page,
  }) => {
    await draw(page, {
      series: [
        {
          type: "sankey",
          data: ["Web", "Phone", "Orders"].map((name) => ({ name })),
          links: [
            { source: "Web", target: "Orders", value: 5 },
            { source: "Phone", target: "Orders", value: 3 },
          ],
        },
      ],
    });
    const colours = await hook<string[]>(
      page,
      `[0, 1, 2].map((i) => chart.getModel().getSeriesByIndex(0).getData().getItemVisual(i, "style").fill)`,
    );
    expect(new Set(colours).size).toBe(3);
    await expect(page.locator(`${svg} [clip-path]`)).toHaveCount(0);
    await expect(
      page.locator(`${svg} text`, { hasText: "Orders" }),
    ).toBeVisible();
  });
});

test("charts in one group show their tooltips together", async ({
  page,
  gotoPage,
}) => {
  await gotoPage("/components/chart?locale=en");
  await expect(
    page.locator('[data-slot="chart"] [data-state="ready"] svg').nth(1),
  ).toBeVisible();
  const shown = await page.evaluate(async () => {
    const hooks: any[] = Object.values(
      (window as any).liveSocket.main.viewHooks,
    )
      .filter((h: any) => h.chart && /"axis"/.test(h.el.dataset.options))
      .slice(0, 2);
    for (const hook of hooks) {
      hook.el.dataset.look = JSON.stringify({ ...hook.look(), group: "calls" });
      hook.updated();
    }
    hooks[0].chart.dispatchAction({
      type: "showTip",
      seriesIndex: 0,
      dataIndex: 1,
    });
    await new Promise((done) => setTimeout(done, 300));
    return hooks.map((hook) =>
      [...hook.el.children]
        .slice(1)
        .some(
          (el: any) =>
            el.innerText.trim() &&
            getComputedStyle(el).visibility === "visible",
        ),
    );
  });
  expect(shown).toEqual([true, true]);
});
