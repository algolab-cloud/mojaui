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
          drawn: options.series.map((s: any) => s.data).flatMap(values) as number[],
          written: [...document.querySelectorAll('[data-slot="chart-table"] td')].map((td) => parseFloat(td.textContent!)),
        };
      });
      expect(drawn.length).toBeGreaterThan(0);
      for (const number of drawn) expect(written).toContain(number);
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
    for (const example of ["bar_stacked", "donut", "radar_multiple", "radial_bar"]) {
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
