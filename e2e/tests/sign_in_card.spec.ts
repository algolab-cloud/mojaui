// sign_in_card (block): a form and a picture in one card,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading", "words"] as const;

for (const example of EXAMPLES)
  test(`sign_in_card/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_in_card", example, {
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

test("a wrong password is said, a right one goes on", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_card", "basic");
  await page.getByLabel("Email").fill("someone@example.com");
  const password = page.locator("#card_password");
  await password.fill("short");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-block-error")).toContainText(
    "Wrong email or password.",
  );
  await expect(page.getByLabel("Email")).toHaveValue("someone@example.com");
  await password.fill("long enough");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-done")).toBeVisible();
});

test("the picture stands beside the form, and leaves a phone", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_card", "basic");
  const aside = page.locator("[data-slot=auth-aside]");
  const [form, picture] = [
    (await page.locator("#example-block-form").boundingBox())!,
    (await aside.boundingBox())!,
  ];
  expect(picture.x).toBeGreaterThanOrEqual(form.x + form.width);
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(aside).toBeHidden();
});
