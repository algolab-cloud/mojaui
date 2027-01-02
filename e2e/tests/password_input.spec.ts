// Password input, class B: show and hide, the Caps Lock notice, the strength
// line the server gives, a typed password across patches and a reconnect, and
// axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = ["basic", "strength", "form", "disabled"] as const;

const field = (page: Page, id: string) => page.locator(`#${id}`);
const toggle = (page: Page, id: string) =>
  page.locator(`#${id}-root`).getByRole("button", { name: "Show password" });

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`password_input/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("password_input", example, { theme });
        await expect(page.locator("#example-root input").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("a shown password with a strength level and an error pass axe", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("password_input", "strength", { theme });
      await field(page, "signup_password").fill("abc");
      await expect(page.locator("#signup_password-strength")).toContainText(
        "Weak",
      );
      await toggle(page, "signup_password").click();
      await axeCheck(page);
    });
  });
});

test.describe("show and hide", () => {
  test("the button shows and hides, and keeps the focus in the field", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("password_input", "basic");
    const input = field(page, "example-current");
    await input.fill("hunter22");
    await expect(input).toHaveAttribute("type", "password");
    await toggle(page, "example-current").click();
    await expect(input).toHaveAttribute("type", "text");
    await expect(toggle(page, "example-current")).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    await expect(input).toBeFocused();
    await toggle(page, "example-current").click();
    await expect(input).toHaveAttribute("type", "password");
    await expect(input).toHaveValue("hunter22");
  });

  test("by keyboard alone", async ({ page, gotoExample }) => {
    await gotoExample("password_input", "basic");
    await field(page, "example-current").focus();
    // WebKit on a Mac tabs to buttons only with Alt.
    await toggle(page, "example-current").focus();
    await page.keyboard.press("Enter");
    await expect(field(page, "example-current")).toHaveAttribute(
      "type",
      "text",
    );
    await page.keyboard.press("Space");
    await expect(field(page, "example-current")).toHaveAttribute(
      "type",
      "password",
    );
  });

  test("a disabled one cannot be shown", async ({ page, gotoExample }) => {
    await gotoExample("password_input", "disabled");
    await expect(toggle(page, "example-password")).toBeDisabled();
  });

  test("a submit hides it again, and the server clears it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("password_input", "form");
    const input = field(page, "account_password");
    await input.fill("long enough password");
    await toggle(page, "account_password").click();
    await input.press("Enter");
    await expect(page.locator("#example-saved")).toBeVisible();
    await expect(input).toHaveAttribute("type", "password");
    await expect(input).toHaveValue("");
  });

  test("the name is Kiswahili on a Kiswahili page", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("password_input", "basic", { locale: "sw" });
    await expect(
      page
        .locator("#example-current-root")
        .getByRole("button", { name: "Onyesha nenosiri" }),
    ).toBeVisible();
  });
});

test.describe("Caps Lock", () => {
  const press = (page: Page, caps: boolean) =>
    field(page, "example-current").evaluate((el, on) => {
      // A real Caps Lock cannot be turned on from a test.
      const event = new KeyboardEvent("keydown", { key: "A", bubbles: true });
      Object.defineProperty(event, "getModifierState", {
        value: (key: string) => key === "CapsLock" && on,
      });
      el.dispatchEvent(event);
    }, caps);

  test("says so while it is on, and stops when the field is left", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("password_input", "basic");
    const notice = page.locator("#example-current-root [data-password-caps]");
    await field(page, "example-current").focus();
    await expect(notice).toBeHidden();
    await press(page, true);
    await expect(notice).toBeVisible();
    await expect(notice).toContainText("Caps Lock is on");
    await press(page, false);
    await expect(notice).toBeHidden();
    await press(page, true);
    await field(page, "example-current").blur();
    await expect(notice).toBeHidden();
  });
});

test.describe("the server", () => {
  test("gives the strength, and what is shown and typed survives patches", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("password_input", "strength");
    const input = field(page, "signup_password");
    const level = page.locator('[data-slot="password-strength"]');
    await input.fill("abcdefghij");
    await expect(level).toHaveAttribute("data-level", "2");
    await input.fill("Abcdefgh-1234");
    await expect(level).toHaveAttribute("data-level", "4");
    await expect(input).toHaveAccessibleDescription(/Strong/);
    await toggle(page, "signup_password").click();
    await input.blur();
    await serverTickWhileOpen(page);
    await expect(input).toHaveAttribute("type", "text");
    await expect(input).toHaveValue("Abcdefgh-1234");
    await expect(toggle(page, "signup_password")).toHaveAttribute(
      "aria-pressed",
      "true",
    );
  });

  test("without phx-change a typed password survives patches", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("password_input", "basic");
    const input = field(page, "example-current");
    await input.fill("hunter22");
    // LiveView leaves a focused field alone, so the focus goes elsewhere.
    await input.blur();
    await serverTickWhileOpen(page);
    await expect(input).toHaveValue("hunter22");
  });

  test("a typed password survives a reconnect", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("password_input", "form");
    await field(page, "account_password").fill("abcdefghij");
    await reconnect(page);
    await expect(field(page, "account_password")).toHaveValue("abcdefghij");
  });

  test("a short password shows the host's error", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("password_input", "form");
    await field(page, "account_password").fill("abc");
    await expect(field(page, "account_password")).toHaveAttribute(
      "aria-invalid",
      "true",
    );
    await expect(page.locator("#account_password-error")).toBeVisible();
  });
});

test("password_input/requirements passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("password_input", "requirements", { theme });
    await axeCheck(page);
  });
});

test("requirements are met one by one, and the typed password stays", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("password_input", "requirements");
  const input = page.locator("#join_password");
  const met = page.locator(
    '[data-slot="password-requirements"] [data-met="true"]',
  );
  const line = page.locator('[data-slot="password-strength-line"]');
  await expect(met).toHaveCount(0);
  await input.pressSequentially("aB");
  await expect(met).toHaveCount(2);
  await expect(line).toHaveAttribute("style", /^width: 50%;?$/);
  await input.pressSequentially("345678");
  await expect(met).toHaveCount(4);
  await expect(page.getByText("4 of 4 met")).toHaveCount(1);
  await expect(input).toHaveValue("aB345678");
});

test("the strength line is as wide as the field", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("password_input", "requirements");
  const box = (await page
    .locator('[data-slot="password-input-box"]')
    .boundingBox())!;
  const track = (await page
    .locator('[data-slot="password-strength-line"]')
    .locator("..")
    .boundingBox())!;
  expect(Math.abs(track.width - box.width)).toBeLessThan(1);
});
