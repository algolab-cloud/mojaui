// sign_up_email (block): an account with an email address alone,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "taken"] as const;

for (const example of EXAMPLES)
  test(`sign_up_email/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_up_email", example, {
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

test("the letter is sent, and there is a way back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_up_email", "basic");
  await page.getByLabel("Email").fill("new@example.com");
  await page.getByRole("button", { name: "Continue with email" }).click();
  await expect(page.locator("#example-block")).toContainText("new@example.com");
  await page.locator("#example-block-sent-back").click();
  await expect(page.getByLabel("Email")).toHaveValue("new@example.com");
});

test("an address in use is said", async ({ page, gotoExample }) => {
  await gotoExample("sign_up_email", "taken");
  await expect(page.locator("#example-block").getByRole("alert")).toContainText(
    "That is not a whole email address.",
  );
});
