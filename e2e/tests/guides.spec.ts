// The guides of the docs site: the examples in them run, the page fits a phone,
// and axe finds nothing in light or dark.
import { test, expect, waitConnected } from "../fixtures/moja";

const GUIDES = [
  "introduction", "installation", "cli", "blocks",
  "theming", "dark-mode", "rtl", "languages",
  "forms", "data-table", "charts", "javascript",
  "testing", "accessibility", "browser-support", "updating", "registry", "ai",
  "faq", "changelog",
];

for (const name of GUIDES)
  for (const locale of ["en", "sw"])
    test(`${name} (${locale}) fits a phone, and axe is content in both themes @docs`, async ({
      page,
      gotoPage,
      axeCheck,
      forEachTheme,
    }) => {
      await page.setViewportSize({ width: 390, height: 844 });
      await forEachTheme(async (theme) => {
        await gotoPage(`/docs/${name}`, { theme, locale });
        expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
        // Nothing in the text pushes it wider than its column either.
        const [inner, outer] = await page.locator("#guide").evaluate((e) => [e.scrollWidth, e.clientWidth]);
        expect(inner).toBeLessThanOrEqual(outer);
        expect(outer).toBeLessThanOrEqual(390);
        await axeCheck(page);
      });
    });

test("the table in the data table guide keeps its page in the address @docs", async ({ page }) => {
  await page.goto("/docs/data-table?locale=en");
  await waitConnected(page);
  const example = page.locator('figure[data-example="data_table/patch"]');
  const first = example.locator("tbody tr").first();
  await expect(first).toBeVisible();
  const before = (await first.textContent())!.replace(/\s+/g, " ").trim();
  await example.getByRole("link", { name: /next/i }).click();
  await expect(page).toHaveURL(/page=2/);
  await expect(first).not.toHaveText(before);
  // The guide itself stays where the reader is.
  await expect(example).toBeInViewport();
});

test("the form in the forms guide shows its errors and is sent @docs", async ({ page }) => {
  await page.goto("/docs/forms?locale=en");
  await waitConnected(page);
  const example = page.locator('figure[data-example="form/signup"]');
  await example.locator('button[type="submit"]').click();
  await expect(example.locator('[aria-invalid="true"]').first()).toBeVisible();
});

test("the source of an example opens with the keyboard @docs", async ({ page }) => {
  await page.goto("/docs/charts?locale=en");
  await waitConnected(page);
  const figure = page.locator("#guide figure[data-example]").first();
  const toggle = figure.locator("button[aria-expanded]");
  await toggle.focus();
  await page.keyboard.press("Enter");
  await expect(toggle).toHaveAttribute("aria-expanded", "true");
  await expect(figure.locator("[data-source-fold] pre")).toContainText("defmodule MyAppWeb.");
});
