// sign_in_email (block): the address, the letter, and back,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "sent"] as const;

for (const example of EXAMPLES)
  test(`sign_in_email/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_in_email", example, {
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

test("the link is sent, and the address can be corrected", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_email", "basic");
  const email = page.getByLabel("Email");
  await email.fill("someone@example.com");
  await page.keyboard.press("Enter");
  const heading = page.getByRole("heading", { level: 1 });
  await expect(page.locator("#example-block-sent-resend")).toBeDisabled();
  await expect(page.locator("#example-block")).toContainText(
    "someone@example.com",
  );
  await expect(heading).toBeFocused();
  await page.locator("#example-block-sent-back").click();
  await expect(email).toHaveValue("someone@example.com");
});

test("a wrong address is not sent", async ({ page, gotoExample }) => {
  await gotoExample("sign_in_email", "basic");
  await page.getByLabel("Email").fill("nobody");
  await page.keyboard.press("Enter");
  await page.waitForTimeout(300);
  await expect(page.locator("#example-block-form")).toBeVisible();
});
