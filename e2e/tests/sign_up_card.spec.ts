// sign_up_card (block): a new account beside a picture,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading"] as const;

for (const example of EXAMPLES)
  test(`sign_up_card/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sign_up_card", example, {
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

test("the two passwords must be the same", async ({ page, gotoExample }) => {
  await gotoExample("sign_up_card", "basic");
  await page.locator("#account_name").fill("Alex Morgan");
  await page.locator("#account_email").fill("alex@example.com");
  await page.locator("#account_password").fill("long enough words");
  await page.locator("#account_password_confirmation").fill("other words here");
  await page.getByRole("button", { name: "Create account" }).click();
  await expect(page.locator("#example-block")).toContainText(
    "The two are not the same.",
  );
  await expect(page.locator("#example-done")).toHaveCount(0);
  await page
    .locator("#account_password_confirmation")
    .fill("long enough words");
  await page.getByRole("button", { name: "Create account" }).click();
  await expect(page.locator("#example-done")).toBeVisible();
});

test("the picture is at the start, and at the right in Arabic", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_up_card", "basic");
  const x = async (l: string) => (await page.locator(l).boundingBox())!.x;
  expect(await x("[data-slot=auth-aside]")).toBeLessThan(
    await x("#example-block-form"),
  );
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  expect(await x("[data-slot=auth-aside]")).toBeGreaterThan(
    await x("#example-block-form"),
  );
});
