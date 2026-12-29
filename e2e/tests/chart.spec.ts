// Chart (class B, the ECharts adapter): the chart draws with the theme's chart
// tokens in both themes, follows a server update and a reconnect, says what is
// missing when the host has no echarts, and axe on every example in both themes.
import type { Page } from "@playwright/test";
import { test, expect, staticBase } from "../fixtures/moja";

const EXAMPLES = ["bar", "live"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("chart", example, { theme });
        await expect(page.locator('[data-state="ready"] svg').first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("drawing", () => {
  test("the bars are drawn in the first chart token in both themes", async ({
    page,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("chart", "bar", { theme });
      const chart = page.locator('[data-slot="chart"] [data-state="ready"]');
      await expect(chart.locator("svg")).toBeVisible();
      // the token, as the browser paints it (oklch in, rgb out)
      const expected = await page.evaluate(() => {
        const token = getComputedStyle(document.documentElement).getPropertyValue("--chart-1").trim();
        const ctx = Object.assign(document.createElement("canvas"), { width: 1, height: 1 }).getContext("2d", { willReadFrequently: true })!;
        ctx.fillStyle = token;
        ctx.fillRect(0, 0, 1, 1);
        const [r, g, b] = ctx.getImageData(0, 0, 1, 1).data;
        return `rgb(${r}, ${g}, ${b})`;
      });
      // five bars, each a path filled with the token (as rgb)
      const painted = await chart.locator("svg path[fill]").evaluateAll((els) =>
        els.map((el) => el.getAttribute("fill")),
      );
      const rgb = (s: string) => (s.match(/\d+(\.\d+)?/g) ?? []).slice(0, 3).map(Number).map(Math.round).join(",");
      const matches = painted.filter((f) => f && rgb(f) === rgb(expected));
      expect(matches.length).toBeGreaterThanOrEqual(5);
    });
  });

  test("a theme flip repaints the chart with the new token values", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    const chart = page.locator('[data-slot="chart"] [data-state="ready"]');
    await expect(chart.locator("svg")).toBeVisible();
    await page.evaluate(() => {
      document.documentElement.style.setProperty("--chart-1", "rgb(200, 0, 10)");
      document.documentElement.classList.toggle("dark");
    });
    await expect
      .poll(async () =>
        chart.locator("svg path[fill]").evaluateAll((els) => els.filter((el) => /200,\s*0,\s*10/.test(el.getAttribute("fill") ?? "")).length),
      )
      .toBeGreaterThanOrEqual(5);
  });

  test("the chart fills its container and follows a resize", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    const svg = page.locator('[data-slot="chart"] svg').first();
    await expect(svg).toBeVisible();
    const wide = (await svg.boundingBox())!.width;
    await page.setViewportSize({ width: 390, height: 800 });
    await expect.poll(async () => (await svg.boundingBox())!.width).toBeLessThan(wide);
  });

  test("a hover shows a tooltip with the value", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    const box = (await page.locator('[data-slot="chart"] svg').first().boundingBox())!;
    await page.mouse.move(box.x + box.width * 0.5, box.y + box.height * 0.6);
    await page.mouse.move(box.x + box.width * 0.52, box.y + box.height * 0.65);
    await expect(page.getByText("Calls").first()).toBeVisible();
    await expect(page.locator("div[style*='border-radius: var(--radius)']").first()).toBeVisible();
  });
});

test.describe("accessibility", () => {
  test("one named image and a table that carries the numbers", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    await expect(page.getByRole("img", { name: "Calls per day" })).toBeVisible();
    const table = page.getByRole("table", { name: "Calls per day" });
    await expect(table.getByRole("row")).toHaveCount(6);
    await expect(table.getByRole("row", { name: "Thu 22" })).toBeAttached();
  });

  test("the table and the image name are in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar", { locale: "sw" });
    await expect(page.getByRole("img", { name: "Simu kwa siku" })).toBeVisible();
    await expect(page.getByRole("row", { name: "Alh 22" })).toBeAttached();
  });
});

test.describe("server", () => {
  test("new options from the server redraw the chart", async ({ page, gotoExample }) => {
    await gotoExample("chart", "live");
    const points = page.locator('[data-slot="chart"] svg circle, [data-slot="chart"] svg path[fill-opacity]');
    await expect(page.locator('[data-state="ready"] svg')).toBeVisible();
    const table = page.getByRole("table", { name: "Readings" });
    await expect(table.getByRole("row")).toHaveCount(6);
    const before = await page.locator('[data-slot="chart"] svg').innerHTML();
    await page.getByRole("button", { name: "Add a reading" }).click();
    await expect(table.getByRole("row")).toHaveCount(7);
    await expect.poll(async () => page.locator('[data-slot="chart"] svg').innerHTML()).not.toBe(before);
    void points;
  });

  test("the chart is drawn again after a reconnect", async ({ page, gotoExample, reconnect }) => {
    await gotoExample("chart", "live");
    await expect(page.locator('[data-state="ready"] svg')).toBeVisible();
    await reconnect(page);
    await expect(page.locator('[data-slot="chart"] svg')).toHaveCount(1);
    await page.getByRole("button", { name: "Add a reading" }).click();
    await expect(page.getByRole("table", { name: "Readings" }).getByRole("row")).toHaveCount(7);
  });
});

test.describe("a host without echarts", () => {
  test("the page stays up, the container says what is wrong and the console says what to add", async ({
    page,
    gotoExample,
  }) => {
    const errors: string[] = [];
    page.on("console", (m) => m.type() === "error" && errors.push(m.text()));
    await page.addInitScript(() => {
      Object.defineProperty(window, "echarts", { get: () => undefined, set: () => {} });
    });
    await gotoExample("chart", "bar");
    const canvas = page.locator('[data-slot="chart"] [data-state="missing"]');
    await expect(canvas).toContainText("The chart could not be drawn because the chart library is not loaded.");
    expect(errors.join("\n")).toContain("npm install echarts");
    // the table is still there for screen readers
    await expect(page.getByRole("table", { name: "Calls per day" })).toBeAttached();
  });

  test("the message is in Kiswahili", async ({ page, gotoExample }) => {
    await page.addInitScript(() => {
      Object.defineProperty(window, "echarts", { get: () => undefined, set: () => {} });
    });
    await gotoExample("chart", "bar", { locale: "sw" });
    await expect(page.locator('[data-state="missing"]')).toContainText("Chati haikuweza kuchorwa");
  });
});

// Draw other options with the real hook: put them where the server's are and
// flip the theme, which redraws from the attribute.
async function redrawWith(page: Page, options: unknown) {
  await page.evaluate((json) => {
    document.querySelector<HTMLElement>("[data-options]")!.dataset.options = json;
    document.documentElement.classList.toggle("dark");
  }, JSON.stringify(options));
}

async function hover(page: Page, x: number, y: number) {
  const box = (await page.locator('[data-slot="chart"] svg').first().boundingBox())!;
  await page.mouse.move(box.x + box.width * x, box.y + box.height * y);
  await page.mouse.move(box.x + box.width * x + 4, box.y + box.height * y + 4);
}

const axes = (data: string[]) => ({ xAxis: { type: "category", data }, yAxis: { type: "value" } });

test.describe("options are data", () => {
  const EVIL = '<img src="x" onerror="window.__pwned = 1">';

  for (const [what, tooltip] of [
    ["a name", { trigger: "axis" }],
    ["a tooltip formatter", { trigger: "axis", formatter: `${EVIL}{b}<br/>{c}` }],
    ["a tooltip colour", { trigger: "item", position: "top", backgroundColor: `red"><img src=x onerror="window.__pwned = 1"` }],
  ] as const) {
    test(`${what} cannot put HTML into the page`, async ({ page, gotoExample }) => {
      await gotoExample("chart", "bar");
      await redrawWith(page, {
        tooltip,
        ...axes([EVIL]),
        series: [{ name: EVIL, type: "bar", data: [42], itemStyle: { color: `red"${EVIL}` } }, { name: "b", type: "bar", data: [42] }],
      });
      await hover(page, 0.6, 0.7);
      await expect(page.locator("[data-options] > div").filter({ hasText: "42" }).last()).toBeVisible();
      await expect(page.locator('[data-slot="chart"] img')).toHaveCount(0);
      expect(await page.evaluate(() => (window as any).__pwned)).toBeUndefined();
    });
  }

  test("a missing value reads as a dash in a formatted tooltip, not as zero", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    await redrawWith(page, {
      tooltip: { trigger: "axis", valueKind: "compact" },
      ...axes(["only"]),
      series: [{ name: "gone", type: "bar", data: [null] }, { name: "there", type: "bar", data: [12_500] }],
    });
    await hover(page, 0.5, 0.5);
    const tip = page.locator("[data-options] > div").filter({ hasText: "gone" }).last();
    await expect(tip).toContainText("gone—");
    await expect(tip).toContainText("there12.5K");
  });

  test("a chart type the host did not register leaves the page working", async ({ page, gotoExample }) => {
    await gotoExample("chart", "live");
    await redrawWith(page, { series: [{ type: "candlestick", data: [] }] });
    await page.getByRole("button", { name: "Add a reading" }).click();
    await expect(page.getByRole("table", { name: "Readings" }).getByRole("row")).toHaveCount(7);
  });
});

// Every frame counts: a growing stack shows false values and gaps between its
// segments, and a picture can be taken at any moment.
for (const example of ["bar_stacked", "tooltip_formatted"]) {
  test(`${example}: from the first frame each segment ends at its true value, 1 px apart`, async ({ page, gotoExample }) => {
    await page.addInitScript(() => {
      const frames: string[] = ((window as any).__frames = []);
      const tick = () => {
        requestAnimationFrame(tick);
        const el = document.querySelector<HTMLElement>("[data-options]");
        const chart = el && (window as any).echarts?.getInstanceByDom(el);
        if (!chart || !el.querySelector("svg path")) return;
        const [low, high] = JSON.parse(el.dataset.options!).series.map((s: any) => s.data as number[]);
        const y = (value: number) => chart.convertToPixel({ yAxisIndex: 0 }, value) as number;
        const rgb = (colour: string | null) => (colour?.match(/[\d.]+/g) ?? []).slice(0, 3).join();
        const colours = [0, 1].map((seriesIndex) => rgb(chart.getVisual({ seriesIndex }, "color")));
        const bars = [...el.querySelectorAll<SVGPathElement>("svg path")]
          .filter((p) => colours.includes(rgb(p.getAttribute("fill"))))
          .map((p) => p.getBBox())
          .filter((box) => box.width > 10);
        if (bars.length !== low.length * 2) return void frames.push(`${bars.length} bars`);
        const off: string[] = [];
        low.forEach((value, i) => {
          const [a, b] = [bars[i], bars[i + low.length]];
          const near = (what: string, got: number, want: number) =>
            Math.abs(got - want) <= 1.01 || off.push(`${what} ${i}: ${got} is not ${want}`);
          near("lower bottom", a.y + a.height, y(0));
          near("lower top", a.y, y(value));
          near("upper top", b.y, y(value + high[i]));
          const gap = a.y - (b.y + b.height);
          if (gap < 0 || gap > 2) off.push(`gap ${i}: ${gap} px`);
        });
        frames.push(off.join("; "));
      };
      requestAnimationFrame(tick);
    });
    await gotoExample("chart", example);
    await expect.poll(() => page.evaluate(() => (window as any).__frames.length)).toBeGreaterThan(30);
    const wrong = await page.evaluate(() => (window as any).__frames.filter(Boolean));
    expect(wrong).toEqual([]);
  });
}

test.describe("lifecycle", () => {
  test("a chart drawn while hidden gets its size when it is shown", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    const root = page.locator('[data-slot="chart"]');
    await root.evaluate((el) => (el.style.display = "none"));
    await page.evaluate(() => document.documentElement.classList.toggle("dark"));
    await root.evaluate((el) => (el.style.display = ""));
    await expect
      .poll(async () => Math.round((await root.locator("svg").boundingBox())!.width - (await root.boundingBox())!.width))
      .toBe(0);
  });

  // Between two frames the box looks unchanged to a ResizeObserver.
  test("a chart hidden, redrawn and shown within one frame gets its size", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar");
    const root = page.locator('[data-slot="chart"]');
    await expect(root.locator("svg")).toBeVisible();
    await root.evaluate(async (el) => {
      await new Promise(requestAnimationFrame);
      el.style.display = "none";
      document.documentElement.classList.toggle("dark");
      await Promise.resolve();
      el.style.display = "";
    });
    await expect
      .poll(async () => Math.round((await root.locator("svg").boundingBox())!.width - (await root.boundingBox())!.width))
      .toBe(0);
  });

  test("live navigation disposes every chart @docs", async ({ page, gotoPage }) => {
    test.skip(staticBase !== undefined, "there the next page is another file, and nothing is left");
    await page.addInitScript(() => {
      let library: any;
      (window as any).__charts = [];
      Object.defineProperty(window, "echarts", {
        get: () => library,
        set: (real) =>
          (library = {
            ...real,
            init: (...args: unknown[]) => {
              const chart = real.init(...args);
              (window as any).__charts.push(chart);
              return chart;
            },
          }),
      });
    });
    await gotoPage("/components/chart?locale=en");
    const alive = () => page.evaluate(() => (window as any).__charts.filter((c: any) => !c.isDisposed()).length);
    const count = await page.locator('[data-slot="chart"]').count();
    expect(count).toBeGreaterThan(8);
    await expect.poll(alive).toBe(count);
    // a theme flip replaces the instances and leaves none behind
    await page.evaluate(() => document.documentElement.classList.toggle("dark"));
    await expect.poll(() => page.evaluate(() => (window as any).__charts.length)).toBeGreaterThanOrEqual(2 * count);
    await expect.poll(alive).toBe(count);

    await page.locator('#docs-nav a[href="/components/meter"]').click();
    await expect(page.locator('[data-slot="meter"]').first()).toBeVisible();
    expect(await alive()).toBe(0);
  });

  test("the same options again do not redraw", async ({ page, gotoExample, reconnect }) => {
    await gotoExample("chart", "live");
    const svg = page.locator('[data-slot="chart"] svg');
    await expect(svg).toBeVisible();
    await svg.evaluate((el) => el.setAttribute("data-mark", "kept"));
    await reconnect(page);
    await expect(page.locator('[data-slot="chart"] [data-state="ready"]')).toBeVisible();
    await expect(svg).toHaveAttribute("data-mark", "kept");
  });
});

test("a token set on a section colours the charts in it", async ({ page, gotoExample }) => {
  await gotoExample("chart", "bar");
  await page.locator("#example").evaluate((el) => el.style.setProperty("--chart-1", "rgb(200, 0, 10)"));
  await page.evaluate(() => document.documentElement.classList.toggle("dark"));
  await expect(page.locator('[data-slot="chart"] svg path[fill^="rgb(200,0,10"]')).toHaveCount(5);
});

test("under a strict content security policy the chart draws, with a richText tooltip", async ({
  page,
  gotoExample,
  browserName,
}) => {
  // Chromium takes a page whose response a test rewrote for a public one, and
  // blocks its WebSocket to this machine.
  if (browserName === "chromium") await page.context().grantPermissions(["local-network-access"]);
  await page.route("**/examples/**", async (route) => {
    // Firefox also accepts zstd, which `route.fetch()` does not decode.
    const response = await route.fetch({ headers: { ...route.request().headers(), "accept-encoding": "gzip" } });
    const { "content-encoding": _, "content-length": __, ...headers } = response.headers();
    await route.fulfill({
      response,
      headers: {
        ...headers,
        "content-security-policy": "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self'; connect-src 'self' ws:",
      },
    });
  });
  await page.addInitScript(() => {
    (window as any).__blocked = [];
    document.addEventListener("securitypolicyviolation", (e) => (window as any).__blocked.push(`${e.violatedDirective} ${e.sourceFile} ${e.sample}`));
  });
  await gotoExample("chart", "bar");
  await expect(page.locator('[data-state="ready"] svg')).toBeVisible();
  await page.evaluate(() => ((window as any).__blocked.length = 0));
  await redrawWith(page, {
    tooltip: { trigger: "axis", renderMode: "richText" },
    ...axes(["a < b"]),
    series: [{ name: "Calls", type: "bar", data: [7] }],
  });
  await hover(page, 0.5, 0.5);
  await expect(page.locator('[data-slot="chart"] svg text', { hasText: "Calls" })).toBeVisible();
  expect(await page.evaluate(() => (window as any).__blocked)).toEqual([]);
});
