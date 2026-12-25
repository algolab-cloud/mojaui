// app_welcome (block): the first steps in a new account,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading", "ready"] as const;

for (const example of EXAMPLES)
  test(`app_welcome/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("app_welcome", example, {
        theme,
        locale: theme === "dark" ? "sw" : "en",
      });
      await expect(
        page.locator("#example-root, [id^=example]").first(),
      ).toBeAttached();
      // The colours fade from one theme to the other.
      await page.waitForTimeout(250);
      await axeCheck(page);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    });
  });

test("a step is done, and the next one is the one to take", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("app_welcome", "basic");
  const [product, people] = [
    page.locator("#example-block-step-product"),
    page.locator("#example-block-step-people"),
  ];
  await expect(product).toHaveAttribute("aria-current", "step");
  await page.locator("#example-block-step-product-button").click();
  await expect(page.locator("#example-block-summary")).toHaveText(
    "2 of 4 done",
  );
  await expect(people).toHaveAttribute("aria-current", "step");
  await page.locator("#example-block-step-people-button").click();
  await page.locator("#example-block-step-order-button").click();
  await expect(page.locator("#example-block-ready")).toBeVisible();
  await expect(page.locator("#example-block-skip")).toHaveCount(0);
});
