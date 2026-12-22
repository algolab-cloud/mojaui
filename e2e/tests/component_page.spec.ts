// A component page: the live example is on the first screen, and a long line of
// code scrolls in its own box, never the page.
import { test, expect, waitConnected } from "../fixtures/moja";

const PAGES = ["command", "tabs", "timeline", "select", "button", "sign_in_simple", "data_table"];

for (const name of PAGES)
  for (const locale of ["en", "sw"])
    for (const width of [1280, 390])
      test(`${name} (${locale}, ${width}) @docs`, async ({ page }) => {
        await page.setViewportSize({ width, height: 844 });
        await page.goto(`/components/${name}?locale=${locale}`);
        await waitConnected(page);
        const preview = (await page.locator("#preview").boundingBox())!;
        const install = (await page.locator("#install").boundingBox())!;
        expect(preview.y).toBeLessThan(422);
        expect(install.y).toBeGreaterThan(preview.y + preview.height - 1);
        // Every block of code keeps its lines and stays inside the page.
        const boxes = await page.locator("#about pre").evaluateAll((pres) =>
          pres.map((pre) => ({
            space: getComputedStyle(pre).whiteSpace,
            right: pre.getBoundingClientRect().right,
            scroll: getComputedStyle(pre).overflowX,
          })),
        );
        for (const box of boxes) {
          expect(box.space).toBe("pre");
          expect(box.scroll).toBe("auto");
          expect(box.right).toBeLessThanOrEqual(width);
        }
        expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
      });
