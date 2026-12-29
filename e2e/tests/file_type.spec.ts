// File type (class A): it is readable in both themes, fits a phone, and is silent.
import { test, expect } from "../fixtures/moja";

for (const example of ["basic", "looks", "list", "unknown", "rtl"]) {
  test(`${example}: no serious or critical finding, and it fits a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    await forEachTheme(async (theme) => {
      await gotoExample("file_type", example, { theme });
      await axeCheck(page);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(390);
    });
  });
}

test("a drawing stands apart from its ground, and no extension leaves its page", async ({
  page,
  gotoExample,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("file_type", "basic", { theme });
    const icons = page.locator('[data-slot="file-type"]');
    await expect(icons).toHaveCount(19);
    const out = await icons.evaluateAll(
      (all) =>
        all.filter((svg) => {
          const text = svg.querySelector("text");
          if (!text) return false;
          const a = text.getBoundingClientRect();
          const b = svg.getBoundingClientRect();
          return (
            a.left < b.left + 3 || a.right > b.right - 3 || a.bottom > b.bottom
          );
        }).length,
    );
    expect(out).toBe(0);
  });
});

test("only an icon with a label is announced", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_type", "unknown");
  await expect(page.getByRole("img")).toHaveCount(1);
  await expect(page.getByRole("img", { name: "Unknown file" })).toBeVisible();
});
