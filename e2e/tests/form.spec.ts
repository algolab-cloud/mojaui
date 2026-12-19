import { test, expect } from "../fixtures/moja";

const EXAMPLES: Array<[string, string, string]> = [
  ["form", "signup", "#signup_name"],
  ["form", "settings", "#settings_username"],
];

test.describe("axe", () => {
  for (const [component, example, control] of EXAMPLES) {
    test(`${component}/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample(component, example, { theme });
        await expect(page.locator(control)).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("form/signup with errors showing passes axe in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("form", "signup", { theme });
      await page.getByRole("button", { name: "Create account" }).click();
      await expect(page.locator("#signup_name-error")).toBeVisible();
      await axeCheck(page);
    });
  });
});

test.describe("sign up", () => {
  test("typing keeps focus and the typed value across server validation", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("form", "signup");
    const email = page.locator("#signup_email");

    await email.click();
    await email.pressSequentially("amina@example.com", { delay: 30 });

    await expect(email).toBeFocused();
    await expect(email).toHaveValue("amina@example.com");
  });

  test("an error appears only for a used input and clears when fixed", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("form", "signup");
    const email = page.locator("#signup_email");

    await expect(page.locator("[role=alert]")).toHaveCount(0);
    await email.click();
    await email.pressSequentially("amina", { delay: 30 });
    await page.keyboard.press("Tab");

    await expect(page.locator("#signup_email-error")).toHaveText(
      "has invalid format"
    );
    await expect(email).toHaveAttribute("aria-invalid", "true");
    await expect(page.locator("#signup_name")).not.toHaveAttribute(
      "aria-invalid",
      "true"
    );
    await expect(page.locator("#signup_name-error")).toHaveCount(0);

    await email.click();
    await email.pressSequentially("@example.com", { delay: 30 });
    await expect(email).toHaveValue("amina@example.com");
    await expect(page.locator("#signup_email-error")).toHaveCount(0);
    await expect(email).not.toHaveAttribute("aria-invalid", "true");
  });

  test("submitting the empty form shows each error, and a valid submit succeeds", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("form", "signup");
    await page.getByRole("button", { name: "Create account" }).click();

    for (const field of ["name", "email", "password", "country", "terms"]) {
      await expect(page.locator(`#signup_${field}-error`)).toBeVisible();
      await expect(page.locator(`#signup_${field}`)).toHaveAttribute(
        "aria-invalid",
        "true"
      );
    }

    await page.locator("#signup_name").fill("Amina");
    await page.locator("#signup_email").fill("amina@example.com");
    await page.locator("#signup_password").fill("longenough");
    await page.locator("#signup_country").selectOption("tz");
    await page.locator("#signup_plan-pro").check();
    await page.locator("#signup_terms").check();
    await expect(page.locator("[role=alert]")).toHaveCount(0);
    await page.getByRole("button", { name: "Create account" }).click();

    await expect(page.locator("#signup-saved")).toHaveText(
      "Account created for Amina."
    );
    await expect(page.locator("[role=alert]")).toHaveCount(0);
  });
});

test.describe("settings", () => {
  test("input group, textarea, switch and slider submit through the same form", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("form", "settings");

    await expect(page.locator("output[for=settings_volume]")).toHaveText("40");
    await page.locator("#settings_username").fill("amina");
    await page.locator("#settings_bio").fill("Karibu.");
    await page.locator("#settings_notifications").uncheck();
    await page.locator("#settings_volume").press("ArrowRight");
    await expect(page.locator("output[for=settings_volume]")).toHaveText("41");

    await page.getByRole("button", { name: "Save settings" }).click();
    await expect(page.locator("#settings-saved")).toHaveText(
      "Settings saved for amina."
    );
    await expect(page.locator("[role=alert]")).toHaveCount(0);
  });

  test("validation errors appear and clear in the input group and textarea", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("form", "settings");
    const username = page.locator("#settings_username");
    const bio = page.locator("#settings_bio");

    await username.fill("ab");
    await bio.fill("a".repeat(161));
    await bio.press("Tab");

    await expect(page.locator("#settings_username-error")).toContainText(
      "should be at least 3 character(s)"
    );
    await expect(page.locator("#settings_bio-error")).toHaveText(
      "Keep the bio under 160 characters."
    );

    await username.fill("amina");
    await bio.fill("Karibu.");
    await expect(page.locator("#settings_username-error")).toHaveCount(0);
    await expect(page.locator("#settings_bio-error")).toHaveCount(0);
  });
});
