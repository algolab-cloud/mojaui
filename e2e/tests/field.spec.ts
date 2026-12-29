// Input, label and field (M1-10), in the browser: shadcn's box, the text-field
// focus ring, typing across server validation, and the wiring a screen reader
// reads (label, description, error). Class A: no widget script, so no APG keys.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES: Array<[string, string]> = [
  ["input", "basic"],
  ["input", "types"],
  ["input", "disabled"],
  ["input", "looks"],
  ["label", "basic"],
  ["field", "form"],
  ["field", "description"],
  ["field", "errors"],
];

test.describe("axe", () => {
  for (const [component, example] of EXAMPLES) {
    test(`${component}/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample(component, example, { theme });
        await expect(page.locator("#example-root input").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("field/form passes axe with errors showing, in both languages", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      for (const locale of ["en", "sw"] as const) {
        await gotoExample("field", "form", { theme, locale });
        // Type and delete in `name` (blank, used), and type a bad address.
        await page.locator("#account_name").click();
        await page.keyboard.type("a");
        await page.keyboard.press("Backspace");
        await page.locator("#account_email").click();
        await page.keyboard.type("amina");
        await page.keyboard.press("Tab");
        await expect(page.locator("#account_name-error")).toBeVisible();
        await expect(page.locator("#account_email-error")).toBeVisible();
        await axeCheck(page);
      }
    });
  });
});

test.describe("shadcn's box", () => {
  test("an input is 36 px high, 8 px round, 1 px bordered, padded 12 by 4", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input", "basic");
    const style = await page.locator("#example-email").evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        height: s.height,
        boxSizing: s.boxSizing,
        radius: s.borderTopLeftRadius,
        border: s.borderTopWidth,
        borderStyle: s.borderTopStyle,
        paddingInline: [s.paddingLeft, s.paddingRight],
        paddingBlock: [s.paddingTop, s.paddingBottom],
        fontSize: s.fontSize,
        background: s.backgroundColor,
        width: s.width,
      };
    });

    expect(style.height).toBe("36px");
    expect(style.boxSizing).toBe("border-box");
    expect(style.radius).toBe(corners.md);
    expect(style.border).toBe("1px");
    expect(style.borderStyle).toBe("solid");
    expect(style.paddingInline).toEqual(["12px", "12px"]);
    expect(style.paddingBlock).toEqual(["4px", "4px"]);
    // text-base on a phone, md:text-sm (14 px) from the md breakpoint up.
    expect(style.fontSize).toBe("14px");
    // bg-transparent in the light theme.
    expect(style.background).toBe("rgba(0, 0, 0, 0)");
  });

  test("the small input is 32 px high", async ({ page, gotoExample }) => {
    await gotoExample("input", "basic");
    expect(
      await page
        .locator("#example-small")
        .evaluate((el) => getComputedStyle(el).height),
    ).toBe("32px");
  });

  test("inputs in one column or one grid have the same box, whatever the type", async ({
    page,
    gotoExample,
    expectSameBox,
  }) => {
    await gotoExample("input", "types");
    const text = page.locator("#example-text");
    for (const type of [
      "email",
      "password",
      "number",
      "search",
      "tel",
      "url",
      "date",
      "time",
      "file",
    ]) {
      await expectSameBox(text, page.locator(`#example-${type}`));
    }
  });

  test("an input and a field's input are the same box", async ({
    page,
    gotoExample,
    expectSameBox,
  }) => {
    await gotoExample("field", "description");
    await expectSameBox(
      page.locator("#example-username"),
      page.locator("#example-locked"),
    );
    expect(
      await page
        .locator("#example-username")
        .evaluate((el) => getComputedStyle(el).height),
    ).toBe("36px");
  });

  test("in the dark theme the input is tinted, not transparent", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input", "basic", { theme: "dark" });
    const background = await page
      .locator("#example-email")
      .evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(background).not.toBe("rgba(0, 0, 0, 0)");
  });
});

test.describe("focus", () => {
  test("a focused input draws an inset ring and no outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input", "basic");
    const input = page.locator("#example-email");

    const idle = await input.evaluate((el) => getComputedStyle(el).boxShadow);
    expect(idle).not.toContain("inset");

    await page.keyboard.press("Tab");
    await expect(input).toBeFocused();

    const focused = await input.evaluate((el) => {
      const s = getComputedStyle(el);
      return { shadow: s.boxShadow, outline: s.outlineStyle };
    });
    expect(focused.shadow).toContain("inset");
    expect(focused.shadow).toContain("1.5px");
    expect(focused.outline).toBe("none");
  });

  test("the ring is full strength: the ring colour, with no alpha", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input", "basic");
    await page.keyboard.press("Tab");
    const shadow = await page
      .locator("#example-email")
      .evaluate((el) => getComputedStyle(el).boxShadow);
    // The inset ring is `inset 0 0 0 1.5px <colour>`. A half-opacity ring would
    // carry an alpha channel.
    const inset = shadow.split(/,(?![^(]*\))/).find((s) => s.includes("inset"));
    expect(inset).toBeDefined();
    expect(inset).not.toMatch(/rgba\(|\/ ?0?\.\d/);
  });
});

test.describe("label and wiring", () => {
  test("clicking a label focuses its input", async ({ page, gotoExample }) => {
    await gotoExample("label", "basic");
    await page.locator('label[for="example-name"]').click();
    await expect(page.locator("#example-name")).toBeFocused();
  });

  test("the input's accessible name is its label", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("field", "description");
    await expect(page.locator("#example-username")).toHaveAccessibleName(
      "Username",
    );
    await expect(page.locator("#example-username")).toHaveAccessibleDescription(
      "This is your public name. You can change it later.",
    );
  });

  test("a disabled group dims its label", async ({ page, gotoExample }) => {
    await gotoExample("label", "basic");
    const dimmed = page.locator('label[for="example-phone"]');
    expect(await dimmed.evaluate((el) => getComputedStyle(el).opacity)).toBe(
      "0.5",
    );
    expect(
      await page
        .locator('label[for="example-name"]')
        .evaluate((el) => getComputedStyle(el).opacity),
    ).toBe("1");
  });

  test("the errors example names its errors in aria-describedby", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("field", "errors");
    const email = page.locator("#example-email");

    await expect(email).toHaveAttribute("aria-invalid", "true");
    await expect(email).toHaveAttribute(
      "aria-describedby",
      "example-email-description example-email-error",
    );
    await expect(email).toHaveAccessibleDescription(
      /We use it to send your receipt\..*has invalid format/s,
    );
    await expect(page.locator("#example-email-error")).toHaveAttribute(
      "role",
      "alert",
    );
  });

  test("in Kiswahili the errors come from the host's errors domain", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("field", "errors", { locale: "sw" });

    await expect(page.locator("#example-name-error")).toHaveText(
      "haiwezi kuwa tupu",
    );
    await expect(page.locator("#example-email-error")).toContainText(
      "inapaswa kuwa na angalau herufi 8",
    );
    await expect(page.locator("#example-name")).toHaveAccessibleName("Jina");
  });
});

test.describe("the form example", () => {
  test("typing keeps focus and every character across server validation", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("field", "form");
    const email = page.locator("#account_email");

    await email.click();
    await email.pressSequentially("amina@example.com", { delay: 30 });

    await expect(email).toBeFocused();
    await expect(email).toHaveValue("amina@example.com");
  });

  test("an error appears only after an input was used, and is announced through aria-describedby", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("field", "form");
    const name = page.locator("#account_name");
    const email = page.locator("#account_email");

    // Nothing is in error before anyone has touched the form.
    await expect(page.locator("[role=alert]")).toHaveCount(0);
    await expect(page.locator("[aria-invalid=true]")).toHaveCount(0);

    // Typing a bad address in `email`, then leaving it.
    await email.click();
    await email.pressSequentially("amina", { delay: 30 });
    await expect(email).toBeFocused();
    await page.keyboard.press("Tab");

    const error = page.locator("#account_email-error");
    await expect(error).toBeVisible();
    await expect(error).toHaveText("has invalid format");
    await expect(email).toHaveAttribute("aria-invalid", "true");
    await expect(email).toHaveAttribute(
      "aria-describedby",
      "account_email-description account_email-error",
    );
    await expect(email).toHaveAccessibleDescription(
      /We use it to send your receipt\..*has invalid format/s,
    );

    // `name` was never used, so it shows nothing.
    await expect(name).not.toHaveAttribute("aria-invalid", "true");
    await expect(page.locator("#account_name-error")).toHaveCount(0);

    // Fixing the address clears the error, and the value is kept.
    await email.click();
    await email.pressSequentially("@example.com", { delay: 30 });
    await expect(email).toHaveValue("amina@example.com");
    await expect(error).toHaveCount(0);
    await expect(email).not.toHaveAttribute("aria-invalid", "true");
    await expect(email).toHaveAttribute(
      "aria-describedby",
      "account_email-description",
    );
  });

  test("submitting the empty form shows every error at once, in the destructive colour", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("field", "form");
    await page.getByRole("button", { name: "Create account" }).click();

    for (const field of ["name", "email", "password"]) {
      await expect(page.locator(`#account_${field}-error`)).toBeVisible();
      await expect(page.locator(`#account_${field}`)).toHaveAttribute(
        "aria-invalid",
        "true",
      );
    }
    const border = await page
      .locator("#account_name")
      .evaluate((el) => getComputedStyle(el).borderTopColor);
    const text = await page
      .locator("#account_name-error")
      .evaluate((el) => getComputedStyle(el).color);
    // The invalid border and the error text share the destructive token.
    expect(border).toBe(text);
  });

  test("a valid submit says so, and the typed values survive a reconnect before it", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("field", "form");
    await page.locator("#account_name").fill("Amina");
    await page.locator("#account_email").fill("amina@example.com");
    await page.locator("#account_password").fill("longenough");

    await reconnect(page);
    await expect(page.locator("#account_name")).toHaveValue("Amina");
    await expect(page.locator("#account_email")).toHaveValue(
      "amina@example.com",
    );

    await page.getByRole("button", { name: "Create account" }).click();
    await expect(page.locator("#example-saved")).toHaveText(
      "Account created for Amina.",
    );
    await expect(page.locator("[role=alert]")).toHaveCount(0);
  });
});

test("field/marks passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("field", "marks", { theme });
    await axeCheck(page);
  });
});

test("the mark is part of the name, and the error is announced and whole once open", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("field", "marks");
  const name = page.getByRole("textbox", { name: "Name (required)" });
  await expect(name).toHaveAccessibleDescription("As it is on your card.");
  await expect(
    page.getByRole("textbox", { name: "Nickname (optional)" }),
  ).toBeVisible();
  await name.fill("A");
  await name.fill("");
  const error = page.getByRole("alert");
  await expect(error).toBeVisible();
  await expect
    .poll(async () => (await error.boundingBox())!.height)
    .toBeGreaterThan(14);
  await expect(name).toHaveAttribute("aria-invalid", "true");
});
