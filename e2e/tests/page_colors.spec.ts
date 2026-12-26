// The colours page: each value is what the browser paints, a click copies it,
// and the chosen form is in the address.
import { test, expect } from "../fixtures/moja";

test.describe("colours @docs", () => {
  test("passes axe and fits a phone and a wide screen", async ({ page, gotoPage, axeCheck, forEachTheme }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoPage("/colors?format=oklch", { theme, locale: theme === "dark" ? "sw" : "en" });
      await expect(page.locator("#colors button[data-copy]")).toHaveCount(286);
      await page.waitForTimeout(300);
      await axeCheck(page);
      expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
    });
  });

  for (const format of ["hex", "rgb", "hsl", "oklch"])
    test(`every ${format} value is the colour of its swatch`, async ({ page, gotoPage, browserName }) => {
      await gotoPage(`/colors?format=${format}`, { locale: "en" });
      const off = await page.locator("#colors button[data-copy]").evaluateAll((all) => {
        const context = Object.assign(document.createElement("canvas"), { width: 1, height: 1 }).getContext("2d")!;
        const paint = (colour: string) => {
          context.fillStyle = "#123456";
          context.fillStyle = colour;
          context.fillRect(0, 0, 1, 1);
          return [...context.getImageData(0, 0, 1, 1).data];
        };
        return all.flatMap((el) => {
          const [want, got] = [
            paint(el.querySelector<HTMLElement>("[style]")!.style.backgroundColor),
            paint((el as HTMLElement).dataset.copy!),
          ];
          return want.every((n, i) => Math.abs(n - got[i]) <= 2) ? [] : [`${el.id} ${want} ${got}`];
        });
      });
      expect(off, browserName).toEqual([]);
    });

  test("a click copies the colour as it is written, and says so", async ({ page, gotoPage, browserName, context }) => {
    if (browserName === "chromium") await context.grantPermissions(["clipboard-read", "clipboard-write"]);
    await page.addInitScript(() => {
      const write = navigator.clipboard.writeText.bind(navigator.clipboard);
      navigator.clipboard.writeText = (text) => ((window as any).__copied = text, write(text).catch(() => {}));
    });
    await gotoPage("/colors", { locale: "en" });
    const copied = () => page.evaluate(() => (window as any).__copied);
    await page.getByRole("button", { name: "Copy red 500 #fb2c36" }).click();
    expect(await copied()).toBe("#fb2c36");
    await expect(page.locator("#copy-status")).toHaveText("Copied: #fb2c36");
    await page.getByRole("navigation", { name: "How a colour is written" }).getByRole("link", { name: "Class" }).click();
    await expect(page).toHaveURL(/format=class/);
    await page.getByRole("button", { name: "Copy blue 600 blue-600" }).click();
    expect(await copied()).toBe("blue-600");
  });

  test("a dot goes to its palette, clear of the bars above", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await gotoPage("/colors", { locale: "en" });
    await page.getByRole("navigation", { name: "Palettes" }).getByRole("link", { name: "teal" }).click();
    const title = page.getByRole("heading", { name: "teal" });
    await expect(title).toBeInViewport();
    await expect
      .poll(() => title.evaluate((el) => { const b = el.getBoundingClientRect(); return el.contains(document.elementFromPoint(b.x + 5, b.y + 5)); }))
      .toBe(true);
  });

  test("the heading takes two lines on a phone, in both languages", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    for (const locale of ["en", "sw"] as const) {
      await gotoPage("/colors", { locale });
      const lines = await page
        .locator("#colors-hero h1")
        .evaluate((el) => el.getBoundingClientRect().height / parseFloat(getComputedStyle(el).lineHeight));
      expect(Math.round(lines)).toBe(2);
    }
  });
});
