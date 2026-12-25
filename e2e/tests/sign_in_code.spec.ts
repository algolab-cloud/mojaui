// sign_in_code (block): a code in one page,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "error"] as const;

for (const example of EXAMPLES)
  test(`sign_in_code/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_in_code", example, {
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

test("a wrong code is said, the right one goes on", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_code", "basic");
  const code = page.locator("#check_code");
  await code.focus();
  await page.keyboard.type("111111");
  await page.getByRole("button", { name: "Verify" }).click();
  await expect(page.locator("#example-block-error")).toHaveAttribute(
    "role",
    "alert",
  );
  await code.fill("123456");
  await page.getByRole("button", { name: "Verify" }).click();
  await expect(page.locator("#example-block-error")).toHaveCount(0);
  await expect(page.locator("#example-done")).toBeVisible();
});

test("another code can be asked for after the wait", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_code", "basic");
  const again = page.locator("#example-block-resend");
  await expect(again).toBeDisabled();
  const seconds = async () =>
    Number((await again.innerText()).match(/\d+/)?.[0]);
  const first = await seconds();
  await expect.poll(seconds).toBeLessThan(first);
});
