// Chart (class B, the ECharts adapter): the chart draws with the theme's chart
// tokens in both themes, follows a server update and a reconnect, says what is
// missing when the host has no echarts, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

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
    await expect(page.locator("div[style*='border-radius: 8px']").first()).toBeVisible();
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
