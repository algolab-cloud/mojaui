// Sign up (block): errors as the person types, the terms box, making an
// account with the keyboard, a reconnect, and axe on every example.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "terms", "minimal"] as const;

for (const example of EXAMPLES) {
  test(`sign_up_simple/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sign_up_simple", example, { theme });
      await expect(page.locator("#example-block form")).toBeAttached();
      await axeCheck(page);
    });
  });
}

test("checks as the person types, and needs the terms ticked", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("sign_up_simple", "terms");
  await page.locator("#terms_account_name").fill("Asha");
  await page.locator("#terms_account_email").fill("a@example.com");
  await page.locator("#terms_account_password").fill("short");
  await expect(page.locator("#terms_account_password-error")).toBeVisible();
  await expect(page.locator("#terms_account_password")).toHaveAttribute(
    "aria-invalid",
    "true",
  );
  await axeCheck(page);

  await page.locator("#terms_account_password").fill("long enough");
  await expect(page.locator("#terms_account_password-error")).toHaveCount(0);

  await page.locator("#terms_account_terms").focus();
  await page.keyboard.press("Space");
  await expect(page.locator("#terms_account_terms")).toBeChecked();
  await page.locator("#terms_account_password").press("Enter");
  await expect(page.locator("#example-done")).toBeVisible();
});

test("an error of the whole attempt is announced, in Kiswahili", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("sign_up_simple", "minimal", { locale: "sw" });
  await page.locator("#short_email").fill("a@example.com");
  await page.locator("#short_password").fill("long enough");
  await page.locator("#short_password").press("Enter");
  await expect(page.getByRole("alert")).toHaveText(
    "Tayari kuna akaunti ya barua pepe hii.",
  );
  await axeCheck(page);
});

test("what is typed survives a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("sign_up_simple", "basic");
  await page.locator("#account_name").fill("Asha");
  await page.locator("#account_password").fill("secret words");
  await reconnect(page);
  await expect(page.locator("#account_name")).toHaveValue("Asha");
  await expect(page.locator("#account_password")).toHaveValue("secret words");
});
