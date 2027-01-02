// The chart gallery: every chart of every type is drawn, says the same numbers
// in its table, and passes axe; the choices on the interactive ones; the code.
import { test, expect } from "../fixtures/moja";

const TYPES = {
  area: 17,
  bar: 20,
  line: 17,
  composed: 3,
  pie: 15,
  radar: 14,
  radial: 9,
  heatmap: 4,
  sankey: 3,
  looks: 7,
  tooltip: 11,
} as const;

test.describe("charts @docs", () => {
  for (const [type, least] of Object.entries(TYPES))
    test(`/charts/${type} draws every chart, with its numbers in a table`, async ({ page, gotoPage, axeCheck, forEachTheme }) => {
      // Up to twenty charts, drawn and checked twice: more than the usual time on a busy machine.
      test.slow();
      const errors: string[] = [];
      page.on("console", (message) => message.type() === "error" && errors.push(message.text()));
      await forEachTheme(async (theme) => {
        const width = theme === "dark" ? 390 : 1440;
        await page.setViewportSize({ width, height: 900 });
        await gotoPage(`/charts/${type}`, { theme, locale: theme === "dark" ? "sw" : "en" });
        const cards = page.locator("#charts section");
        const count = await cards.count();
        expect(count).toBeGreaterThanOrEqual(least);
        // The card about a shared pointer has two charts.
        const charts = await cards.locator("[data-slot=chart]").count();
        expect(charts).toBe(type === "looks" ? count + 1 : count);
        await expect(cards.locator("[data-slot=chart] [data-state=ready] svg")).toHaveCount(charts);

        const wrong = await cards.evaluateAll((all) => {
          const values = (node: any): number[] =>
            typeof node === "number" ? [node] : Array.isArray(node) ? node.flatMap(values) : node ? values(node.value) : [];
          return all.flatMap((card) => {
            const series = [...card.querySelectorAll<HTMLElement>("[data-options]")].flatMap((el) => JSON.parse(el.dataset.options!).series);
            // a flow has its numbers on the links, not on the names
            const drawn = series.flatMap((s: any) => values(s.links ?? s.data));
            const written = [...card.querySelectorAll("[data-slot=chart-table] td")].map((td) => parseFloat(td.textContent!));
            const shapes = card.querySelectorAll("[data-state=ready] svg :is(path, polyline, polygon, circle, text)").length;
            return drawn.length && shapes > 3 && drawn.every((n: number) => written.includes(n)) ? [] : [card.id];
          });
        });
        expect(wrong).toEqual([]);

        await page.waitForTimeout(300);
        await axeCheck(page);
        expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
      });
      expect(errors.filter((text) => !/wss?:\/\//.test(text))).toEqual([]);
    });

  test("the choice of time and of numbers changes the picture and the table", async ({ page, gotoPage }) => {
    await gotoPage("/charts/area", { locale: "en" });
    const area = page.locator("#card-area_interactive");
    const line = () => area.locator("svg path").evaluateAll((all) => all.map((el) => el.getAttribute("d")).join("|"));
    await expect(area.locator("tbody tr")).toHaveCount(91);
    const before = await line();
    await area.getByLabel("Period").selectOption({ label: "Last 7 days" });
    await expect(area.locator("tbody tr")).toHaveCount(7);
    await expect.poll(line).not.toBe(before);

    await gotoPage("/charts/bar", { locale: "en" });
    const bar = page.locator("#card-bar_interactive");
    const missed = bar.getByRole("button", { name: /^Missed/ });
    await missed.focus();
    await page.keyboard.press("Enter");
    await expect(missed).toHaveAttribute("aria-pressed", "true");
    await expect(bar.getByRole("columnheader", { name: "Missed" })).toBeAttached();
    const sum = await bar.locator("tbody td").evaluateAll((all) => all.reduce((n, td) => n + Number(td.textContent), 0));
    await expect(missed).toContainText(sum.toLocaleString("en"));

    await gotoPage("/charts/pie", { locale: "en" });
    const pie = page.locator("#card-pie_interactive");
    await expect(pie.locator("[data-state=ready] svg")).toContainText("312");
    await pie.getByLabel("Channel", { exact: true }).selectOption({ label: "Chat" });
    await expect(pie.locator("[data-state=ready] svg")).toContainText("268");
  });

  test("the code opens in a sheet, and closing it goes back to its button", async ({ page, gotoPage }) => {
    await gotoPage("/charts/line", { locale: "en" });
    const button = page.locator("#card-line_step").getByRole("button", { name: "View code: Step line" });
    // Safari does not focus a button that is clicked, so with the keyboard.
    await button.focus();
    await page.keyboard.press("Enter");
    const sheet = page.getByRole("dialog", { name: "Step line" });
    await expect(sheet).toBeVisible();
    const code = sheet.locator("[data-slot=code-block]:visible");
    await expect(code).toContainText("defmodule MyAppWeb.ChartLineStep");
    await sheet.getByRole("button", { name: "Go", exact: true }).click();
    await expect(code).toContainText("templ chartLineStep");
    await page.keyboard.press("Escape");
    await expect(sheet).toBeHidden();
    await expect(button).toBeFocused();
    await page.locator("#card-line_dots").getByRole("button", { name: /^View code/ }).click();
    await expect(page.getByRole("dialog", { name: "Line with dots" })).toContainText("LineDots");
  });

  test("the tooltips page shows its tooltips, whole on a phone", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    // By a link too: the hook must run after a patch.
    await gotoPage("/charts/radial", { locale: "sw" });
    await page.locator("#charts-nav a").last().click();
    const cards = page.locator("#charts section");
    await expect(page.locator("#card-tooltip_text").getByText("Apr: simu 590 zimepokelewa")).toBeVisible();
    const out = await cards.evaluateAll((all) =>
      all.flatMap((card) => {
        const tip = card.querySelector<HTMLElement>("[data-state=ready] > div:last-child")!;
        const box = tip.getBoundingClientRect();
        return tip.innerText.trim() && box.left >= 0 && box.right <= innerWidth ? [] : [`${card.id} ${box.left} ${box.right}`];
      }),
    );
    expect(out).toEqual([]);
  });
});
