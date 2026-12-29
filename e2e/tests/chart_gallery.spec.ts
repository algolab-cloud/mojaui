// Chart gallery (M4-10): the examples on the `chart` component in shadcn's
// groups. Each draws in both themes, has a text table for screen readers with
// the same numbers, and passes axe.
import { test, expect } from "../fixtures/moja";

const GALLERY = [
  "area_basic",
  "area_stacked",
  "area_gradient",
  "bar_vertical",
  "bar_horizontal",
  "bar_stacked",
  "bar_labels",
  "line_basic",
  "line_multiple",
  "line_step",
  "line_dots",
  "pie_basic",
  "donut",
  "pie_rose",
  "radar_basic",
  "radar_multiple",
  "radial_bar",
  "radial_gauge",
  "tooltip_crosshair",
  "tooltip_formatted",
  "tooltip_percent",
  // the looks, and the kinds that came with them
  "area_patterns",
  "area_brush",
  "area_pending",
  "bar_blocks",
  "bar_hatched",
  "bar_highest",
  "bar_pending",
  "line_flowing",
  "line_glow",
  "line_shapes",
  "composed_average",
  "composed_goal",
  "radar_patterns",
  "pie_patterns",
  "donut_sweep",
  "radial_gradient",
  "radial_half",
  "heatmap_hours",
  "heatmap_steps",
  "heatmap_values",
  "heatmap_year",
  "sankey_budget",
  "sankey_columns",
  "tooltip_glass",
  "tooltip_inverse",
  "playground",
  "select",
  "background",
  "legend",
  "reveal",
] as const;

for (const example of GALLERY) {
  test.describe(example, () => {
    test("draws a chart and has no serious or critical finding in both themes", async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("chart", example, { theme });
        const chart = page.locator('[data-slot="chart"] [data-state="ready"]');
        await expect(chart.locator("svg")).toBeVisible();
        // something was drawn: shapes with a size, not an empty frame
        const shapes = await chart.locator("svg path, svg rect, svg circle, svg text").count();
        expect(shapes).toBeGreaterThan(3);
        await axeCheck(page);
      });
    });

    test("has a text table with the same numbers as the picture", async ({ page, gotoExample }) => {
      await gotoExample("chart", example);
      const table = page.locator('[data-slot="chart-table"]');
      await expect(table).toBeAttached();
      await expect(table.locator("tbody tr").first()).toBeAttached();
      const { drawn, written } = await page.evaluate(() => {
        const options = JSON.parse(document.querySelector<HTMLElement>("[data-options]")!.dataset.options!);
        const values = (node: any): number[] =>
          typeof node === "number" ? [node] : Array.isArray(node) ? node.flatMap(values) : node ? values(node.value) : [];
        return {
          // a flow has its numbers on the links, not on the names
          drawn: options.series.map((s: any) => s.links ?? s.data).flatMap(values) as number[],
          written: [...document.querySelectorAll('[data-slot="chart-table"] td')].map((td) => parseFloat(td.textContent!)),
        };
      });
      expect(drawn.length).toBeGreaterThan(0);
      // As often as it is drawn: a lost column hides behind equal numbers elsewhere.
      const times = (all: number[], number: number) => all.filter((n) => n === number).length;
      const lost = [...new Set(drawn)].filter((number) => times(written, number) < times(drawn, number));
      expect(lost).toEqual([]);
      expect(await table.locator("thead th").count()).toBeGreaterThanOrEqual(2);
    });
  });
}

test.describe("sizes and languages", () => {
  // A pie brings its own first-draw animation; the first picture must be the
  // last one, or the slices show false shares while they sweep in.
  for (const example of ["pie_basic", "donut", "pie_rose", "tooltip_percent"] as const) {
    test(`${example} is whole from its first draw`, async ({ page, gotoExample }) => {
      await gotoExample("chart", example);
      const shapes = () =>
        page
          .locator('[data-slot="chart"] [data-state="ready"] svg path')
          .evaluateAll((all) => all.map((el) => el.getAttribute("d")).join("|"));
      await expect.poll(shapes).not.toBe("");
      const first = await shapes();
      await page.waitForTimeout(1200);
      expect(await shapes()).toBe(first);
    });
  }

  test("a chart fits a 390 px screen without a horizontal scroll", async ({ page, gotoExample }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    for (const example of [
      "bar_stacked",
      "donut",
      "radar_multiple",
      "radial_bar",
      "heatmap_hours",
      "heatmap_year",
      "sankey_columns",
      "playground",
      "select",
    ]) {
      await gotoExample("chart", example);
      await expect(page.locator('[data-slot="chart"] svg')).toBeVisible();
      const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
      expect(overflow).toBeLessThanOrEqual(0);
    }
  });

  test("the legend and the table are in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("chart", "bar_stacked", { locale: "sw" });
    await expect(page.locator('[data-slot="chart"] svg').getByText("Kompyuta")).toBeVisible();
    await expect(page.getByRole("columnheader", { name: "Mwezi" })).toBeAttached();
    await gotoExample("chart", "donut", { locale: "sw" });
    await expect(page.getByRole("columnheader", { name: "Njia" })).toBeAttached();
  });

  test("formatted tooltip values read in compact form", async ({ page, gotoExample }) => {
    await gotoExample("chart", "tooltip_formatted");
    await expect(page.locator('[data-slot="chart"] svg').getByText("5K").first()).toBeVisible();
    const box = (await page.locator('[data-slot="chart"] svg').boundingBox())!;
    await page.mouse.move(box.x + box.width * 0.3, box.y + box.height * 0.5);
    await page.mouse.move(box.x + box.width * 0.32, box.y + box.height * 0.52);
    await expect(page.getByText(/\d\.?\d*K/).first()).toBeVisible();
  });
});

test.describe("examples that change", () => {
  const options = (page: any) =>
    page.locator("[data-options]").first().evaluate((el: HTMLElement) => ({
      series: JSON.parse(el.dataset.options!).series,
      look: JSON.parse(el.dataset.look!),
      id: el.id,
    }));

  test("the playground changes the chart and the line to copy", async ({ page, gotoExample }) => {
    await gotoExample("chart", "playground");
    const code = page.locator("[data-slot=code-block]");
    await expect(code).toContainText('fill="gradient"');
    await page.getByLabel("Fill", { exact: true }).selectOption("hatched");
    await expect(code).toContainText('fill="hatched"');
    await expect.poll(async () => (await options(page)).look.fill).toBe("hatched");
    await page.getByLabel("Glow", { exact: true }).focus();
    await page.keyboard.press("Space");
    await expect(code).toContainText(" glow />");
    await page.getByRole("button", { name: "Bar", exact: true }).click();
    await expect.poll(async () => (await options(page)).series[0].type).toBe("bar");
    // What does nothing for bars cannot be chosen, and is not in the line.
    await expect(page.getByLabel("Stroke", { exact: true })).toBeDisabled();
    await expect(page.locator('[data-slot="chart"] [data-state="ready"] svg')).toBeVisible();
  });

  test("an entrance that is played again ends with the same picture", async ({ page, gotoExample }) => {
    await gotoExample("chart", "reveal");
    const box = page.locator('[data-slot="chart"] [data-state="ready"]');
    const shapes = () => box.locator("svg path").evaluateAll((all) => all.map((el) => el.getAttribute("d")).join("|"));
    const rest = () =>
      box.evaluate((el: HTMLElement) => ({ moving: el.getAnimations().length, mask: el.style.mask, clip: getComputedStyle(el).clipPath }));
    const still = { moving: 0, mask: "", clip: "none" };
    await expect.poll(rest).toEqual(still);
    const first = await shapes();
    const { id } = await options(page);
    for (const kind of ["edges", "sweep"]) {
      await page.getByLabel("Entrance", { exact: true }).selectOption(kind);
      await expect.poll(async () => (await options(page)).look.reveal).toBe(kind);
      await expect.poll(rest).toEqual(still);
      expect(await shapes()).toBe(first);
    }
    expect((await options(page)).id).not.toBe(id);
  });

  test("a press on a bar and the list choose the same month", async ({ page, gotoExample }) => {
    await gotoExample("chart", "select");
    const list = page.locator("[id$=-list][aria-live=polite]");
    const month = page.getByLabel("Month", { exact: true });
    await expect(list).toContainText("245");
    await expect(month).toHaveValue("5");
    const box = (await page.locator('[data-slot="chart"] [data-state="ready"]').boundingBox())!;
    // the first of six bars
    await page.mouse.click(box.x + 16 + (box.width - 32) / 12, box.y + box.height * 0.8);
    await expect(month).toHaveValue("0");
    await expect(list).toContainText("150");
    await month.selectOption({ label: "Mar" });
    await expect(list).toContainText("170");
  });

  test("the waiting picture gives way to the numbers, and nothing moves", async ({ page, gotoExample }) => {
    await gotoExample("chart", "loading");
    const chart = page.locator('[data-slot="chart"]');
    await expect(chart.locator('[data-slot="chart-loading"]')).toBeVisible();
    const before = await chart.boundingBox();
    await page.getByRole("button", { name: "Show the numbers" }).click();
    await expect(chart.locator('[data-slot="chart-loading"]')).toHaveCount(0);
    expect(await chart.boundingBox()).toEqual(before);
  });

  test("two charts show their tooltips together", async ({ page, gotoExample }) => {
    await gotoExample("chart", "group");
    const charts = page.locator('[data-slot="chart"] [data-state="ready"]');
    await expect(charts).toHaveCount(2);
    const box = (await charts.first().boundingBox())!;
    await page.mouse.move(box.x + box.width * 0.4, box.y + box.height * 0.5);
    await page.mouse.move(box.x + box.width * 0.42, box.y + box.height * 0.5);
    await expect(charts.nth(1).getByText(/1,?530/)).toBeVisible();
  });
});
