// Textarea (M2-01), in the browser: typing, the counter the server keeps, the
// inset text-field focus ring, shadcn's box, and axe in both themes.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["basic", "disabled", "with_field", "counter"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`textarea/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("textarea", example, { theme });
        await expect(page.getByRole("textbox").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("typing", () => {
  test("typing and a line break go into the textarea", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "basic");
    const area = page.getByRole("textbox", { name: "Your message" });
    await area.click();
    await page.keyboard.type("Hello");
    await page.keyboard.press("Enter");
    await page.keyboard.type("again");
    await expect(area).toHaveValue("Hello\nagain");
  });

  test("Tab moves on to the next field", async ({ page, gotoExample }) => {
    await gotoExample("textarea", "basic");
    await page.locator("#example-message").focus();
    await page.keyboard.press("Tab");
    await expect(page.locator("#example-bare")).toBeFocused();
  });

  test("a disabled textarea takes no focus and no typing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "disabled");
    const area = page.locator("#example-labelled");
    await expect(area).toBeDisabled();
    await expect(area).toHaveValue("This note is locked.");
    await area.click({ force: true });
    await page.keyboard.type("x");
    await expect(area).toHaveValue("This note is locked.");
  });
});

test.describe("the counter", () => {
  test("the server counts the characters as you type", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "counter");
    const count = page.locator("#example-count");
    await expect(count).toHaveText("0 of 120 characters");
    await page.locator("#example-form textarea").click();
    await page.keyboard.type("Hello");
    await expect(count).toHaveText("5 of 120 characters");
    await page.keyboard.press("Backspace");
    await expect(count).toHaveText("4 of 120 characters");
  });

  test("maxlength stops typing at the limit", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "counter");
    const area = page.locator("#example-form textarea");
    await area.fill("a".repeat(130));
    await expect
      .poll(() => area.evaluate((el: HTMLTextAreaElement) => el.value.length))
      .toBeLessThanOrEqual(120);
    await expect(page.locator("#example-count")).toHaveText(
      "120 of 120 characters",
    );
  });
});

test.describe("shadcn's textarea", () => {
  test("is as wide as an input, has the input's radius, border and padding", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "with_field");
    const style = await page.locator("#example-bio").evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        radius: s.borderTopLeftRadius,
        border: s.borderTopWidth,
        paddingX: s.paddingInlineStart,
        paddingY: s.paddingTop,
        minHeight: parseFloat(s.minHeight),
      };
    });
    expect(style).toMatchObject({
      radius: corners.md,
      border: "1px",
      paddingX: "12px",
      paddingY: "8px",
    });
    expect(style.minHeight).toBe(64);
    const box = (await page.locator("#example-bio").boundingBox())!;
    expect(box.width).toBeGreaterThan(300);
  });

  test("focus is the inset 1.5 px ring, with no outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "basic");
    await page.keyboard.press("Tab");
    const area = page.locator("#example-message");
    await expect(area).toBeFocused();
    const style = await area.evaluate((el) => {
      const s = getComputedStyle(el);
      return { outline: s.outlineStyle, shadow: s.boxShadow };
    });
    expect(style.outline).toBe("none");
    expect(style.shadow).toContain("inset");
    expect(style.shadow).toContain("1.5px");
  });

  test("grows with its content (field-sizing)", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "basic");
    const area = page.locator("#example-message");
    const before = (await area.boundingBox())!.height;
    await area.fill(Array.from({ length: 12 }, (_, i) => `line ${i}`).join("\n"));
    const supported = await area.evaluate(() => CSS.supports("field-sizing", "content"));
    // An engine without field-sizing keeps the fixed height and scrolls: both fine.
    if (supported) {
      await expect
        .poll(async () => (await area.boundingBox())!.height)
        .toBeGreaterThan(before + 40);
    } else {
      expect((await area.boundingBox())!.height).toBe(before);
    }
  });
});

test.describe("in a field", () => {
  test("the label, description and error are wired to the textarea", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("textarea", "with_field");
    const bio = page.getByRole("textbox", { name: "Bio" });
    await expect(bio).toHaveAccessibleDescription("A few words about you.");
    await expect(bio).not.toHaveAttribute("aria-invalid", "true");
    const reason = page.getByRole("textbox", { name: "Reason" });
    await expect(reason).toHaveAttribute("aria-invalid", "true");
    await expect(page.locator("#example-reason-error")).toHaveAttribute(
      "role",
      "alert",
    );
    await expect(reason).toHaveAccessibleDescription(
      await page.locator("#example-reason-error").innerText(),
    );
  });
});

test("textarea/looks passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("textarea", "looks", { theme });
    await axeCheck(page);
  });
});

test("the counter follows the typing, and the box stops at maxlength", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("textarea", "looks");
  const box = page.locator("#example-filled");
  const count = page.locator('[data-slot="textarea-count"]');
  await box.pressSequentially("Hello");
  await expect(count).toContainText("5 / 80");
  await expect(box).toHaveAccessibleDescription("5 of 80 characters");
  await expect(box).toBeFocused();
  await box.fill("a".repeat(72));
  await expect(count).toHaveAttribute("data-near", "true");
});
