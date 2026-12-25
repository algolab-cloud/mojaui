// sign_in_muted (block): other ways in first, on a quiet ground,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "error"] as const;

for (const example of EXAMPLES)
  test(`sign_in_muted/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_in_muted", example, {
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

test("the other ways come first, then the form", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_muted", "basic");
  const y = async (l: import("@playwright/test").Locator) =>
    (await l.boundingBox())!.y;
  const phone = page.getByRole("button", { name: "Continue with your phone" });
  expect(await y(phone)).toBeLessThan(await y(page.locator("#muted_email")));
  // The order in the page is the order seen, so Tab goes the same way.
  const order = await page
    .locator("#example-block button, #example-block input")
    .evaluateAll((all) => all.map((el) => el.id));
  expect(order.indexOf("muted_email")).toBe(2);
});

test("an error is an alert above the form", async ({ page, gotoExample }) => {
  await gotoExample("sign_in_muted", "error");
  await expect(page.locator("#example-block-error")).toHaveAttribute(
    "role",
    "alert",
  );
  await expect(page.locator("#example-block-error")).not.toBeEmpty();
});
