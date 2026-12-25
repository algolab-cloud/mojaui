// sign_in_reset (block): from a forgotten password to a new one,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "expired", "new_password"] as const;

for (const example of EXAMPLES)
  test(`sign_in_reset/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_in_reset", example, {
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

test("asks, says it is sent, and can send again", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_reset", "basic");
  await page.locator("#reset_email").fill("someone@example.com");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-block-sent-resend")).toBeVisible();
  await expect(page.locator("#example-block")).toContainText(
    "someone@example.com",
  );
});

test("a new password is checked, then saved", async ({ page, gotoExample }) => {
  await gotoExample("sign_in_reset", "new_password");
  const [one, two] = [
    page.locator("#chosen_password"),
    page.locator("#chosen_password_confirmation"),
  ];
  await one.fill("Correct-horse-9");
  await two.fill("something else");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-block")).toContainText(
    "The two are not the same.",
  );
  await two.fill("Correct-horse-9");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-block-new-form")).toHaveCount(0);
  await expect(page.getByRole("link", { name: /sign in/i })).toBeVisible();
});

test("an old link leads back to the start", async ({ page, gotoExample }) => {
  await gotoExample("sign_in_reset", "expired");
  await page.locator("#example-block-restart").click();
  await expect(page.locator("#expired_email")).toBeVisible();
});
