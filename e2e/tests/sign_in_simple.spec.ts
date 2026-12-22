// Sign in (block): the keyboard, an error of the whole attempt, the second
// step and the way back, what is typed through a reconnect, touch height on a
// phone, and axe on every example in both themes and both languages.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "code_step", "providers"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`sign_in_simple/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("sign_in_simple", example, { theme });
        await expect(page.locator("#example-block form")).toBeAttached();
        await axeCheck(page);
      });
    });
  }

  test("the error and the second step pass axe, in Kiswahili too", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sign_in_simple", "code_step", {
        theme,
        locale: "sw",
      });
      await page.locator("#two_email").fill("a@example.com");
      await page.locator("#two_password").fill("long enough");
      await page.keyboard.press("Enter");
      await expect(page.locator("#two_code")).toBeFocused();
      await axeCheck(page);
      await page.keyboard.type("000000");
      await page.keyboard.press("Enter");
      await expect(page.getByRole("alert")).toHaveText("Msimbo huo si sahihi.");
      await axeCheck(page);
    });
  });
});

test("signs in with the keyboard alone, and says when it cannot", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sign_in_simple", "basic");
  await page.locator("#basic_email").focus();
  await page.keyboard.type("a@example.com");
  await page.keyboard.press("Tab");
  await page.keyboard.type("short");
  await page.keyboard.press("Enter");

  await expect(page.getByRole("alert")).toHaveText("Wrong email or password.");
  // The page did not leave, and what was typed is still there.
  expect(page.url()).not.toContain("password");
  await expect(page.locator("#basic_email")).toHaveValue("a@example.com");
  await expect(page.locator("#basic_password")).toHaveValue("short");

  await page.locator("#basic_password").fill("long enough");
  await page.locator("#basic_password").press("Enter");
  await expect(page.locator("#example-done")).toBeVisible();
  await expect(page.getByRole("alert")).toHaveCount(0);
});

test("asks for the code, and goes back", async ({ page, gotoExample }) => {
  await gotoExample("sign_in_simple", "code_step");
  await page.locator("#two_email").fill("a@example.com");
  await page.locator("#two_password").fill("long enough");
  await page.getByRole("button", { name: "Sign in" }).click();

  await expect(page.locator("#two_code")).toBeFocused();
  await page.keyboard.type("123456");
  await page.getByRole("button", { name: "Verify" }).click();
  await expect(page.locator("#example-done")).toBeVisible();

  await page.getByRole("button", { name: "Back" }).click();
  await expect(page.locator("#two_email")).toBeVisible();
  await expect(page.locator("#two_code")).toHaveCount(0);
});

test("what is typed survives a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("sign_in_simple", "basic");
  await page.locator("#basic_email").fill("a@example.com");
  await page.locator("#basic_password").fill("secret words");
  await page.locator("#basic_remember").check();

  await reconnect(page);
  await expect(page.locator("#basic_email")).toHaveValue("a@example.com");
  await expect(page.locator("#basic_password")).toHaveValue("secret words");
  await expect(page.locator("#basic_remember")).toBeChecked();
});

test("is 40 px to the finger on a phone", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sign_in_simple", "providers");
  for (const target of [
    page.locator("#other_email"),
    page.locator("#other_password"),
    page.getByRole("button", { name: "Sign in" }),
    page.getByRole("button", { name: "Email me a sign-in link" }),
    page.getByRole("link", { name: "Forgot password?" }),
  ]) {
    expect((await target.boundingBox())!.height).toBeGreaterThanOrEqual(40);
  }
});
