// Number input (M2-02), class B: a text input that reads as a spin button, with
// a lower and a raise button. The APG spin button keys, the buttons and their
// limits, a held button repeating, typing a number, the value reaching the
// form's phx-change, a value the server sets (no echo), a typed value that
// survives server patches and a reconnect, shadcn's box (the same one as an
// input), and axe in both themes.
import { test, expect, corners } from "../fixtures/moja";
import type { Locator, Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "min_max",
  "decimal",
  "form",
  "server_value",
] as const;

const root = (page: Page, id: string) => page.locator(`#${id}-root`);
const field = (page: Page, id: string) => page.locator(`#${id}`);
const lower = (page: Page, id: string) =>
  root(page, id).getByRole("button", { name: "Decrease" });
const raise = (page: Page, id: string) =>
  root(page, id).getByRole("button", { name: "Increase" });

// The number the hook keeps for assistive technology.
const now = (el: Locator) => el.getAttribute("aria-valuenow");

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`number_input/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("number_input", example, { theme });
        await expect(page.locator("#example-root input").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("an invalid field and a field at its limit pass axe in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("number_input", "form", { theme });
      const quantity = field(page, "order_quantity");
      await quantity.fill("");
      await expect(page.locator("#order_quantity-error")).toBeVisible();
      await axeCheck(page);

      await gotoExample("number_input", "min_max", { theme });
      await field(page, "example-guests").focus();
      await page.keyboard.press("End");
      await expect(raise(page, "example-guests")).toBeDisabled();
      await axeCheck(page);
    });
  });

  test("passes axe in Kiswahili", async ({ page, gotoExample, axeCheck }) => {
    await gotoExample("number_input", "min_max", { locale: "sw" });
    await expect(page.getByText("Wageni", { exact: true })).toBeVisible();
    await axeCheck(page);
  });
});

test.describe("roles and names", () => {
  test("the input is a spin button named by its label, with its range", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await expect(guests).toHaveRole("spinbutton");
    await expect(guests).toHaveAccessibleName("Guests");
    await expect(guests).toHaveAttribute("aria-valuemin", "0");
    await expect(guests).toHaveAttribute("aria-valuemax", "10");
    await expect(guests).toHaveAttribute("aria-valuenow", "5");
    await expect(guests).toHaveAttribute("inputmode", "decimal");
    await expect(guests).toHaveAttribute("type", "text");
  });

  test("the buttons are named in English", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "basic");
    await expect(lower(page, "example-quantity")).toBeVisible();
    await expect(raise(page, "example-quantity")).toBeVisible();
  });

  test("and in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "basic", { locale: "sw" });
    await expect(
      root(page, "example-quantity").getByRole("button", { name: "Punguza" }),
    ).toBeVisible();
    await expect(
      root(page, "example-quantity").getByRole("button", { name: "Ongeza" }),
    ).toBeVisible();
    await expect(field(page, "example-quantity")).toHaveAccessibleName("Idadi");
  });

  test("the buttons are out of the tab order, so one Tab leaves the control", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    await page.keyboard.press("Tab");
    await expect(field(page, "example-quantity")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(field(page, "example-name")).toBeFocused();
  });

  test("a label click focuses the input", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "basic");
    await page.locator('label[for="example-quantity"]').click();
    await expect(field(page, "example-quantity")).toBeFocused();
  });
});

test.describe("keys (APG spin button)", () => {
  test("ArrowUp and ArrowDown step by one", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.focus();

    await page.keyboard.press("ArrowUp");
    await expect(guests).toHaveValue("6");
    expect(await now(guests)).toBe("6");
    await page.keyboard.press("ArrowUp");
    await expect(guests).toHaveValue("7");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await expect(guests).toHaveValue("4");
    expect(await now(guests)).toBe("4");
    await expect(guests).toBeFocused();
  });

  test("PageUp and PageDown step by ten, and stop at the limits", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.focus();

    await page.keyboard.press("PageUp");
    await expect(guests).toHaveValue("10");
    await page.keyboard.press("PageDown");
    await expect(guests).toHaveValue("0");
    await page.keyboard.press("PageDown");
    await expect(guests).toHaveValue("0");
  });

  test("Home goes to min and End to max", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.focus();

    await page.keyboard.press("End");
    await expect(guests).toHaveValue("10");
    await page.keyboard.press("Home");
    await expect(guests).toHaveValue("0");
  });

  test("Home and End move the caret in a field with no min or max", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    const quantity = field(page, "example-quantity");
    await quantity.focus();
    await page.keyboard.press("End");
    await page.keyboard.press("Home");
    // Nothing was stepped: the keys were left alone.
    await expect(quantity).toHaveValue("1");
  });

  test("from an empty field a step starts from zero", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "server_value");
    const quantity = field(page, "example-quantity");
    await expect(quantity).toHaveValue("");
    await quantity.focus();
    await page.keyboard.press("ArrowUp");
    await expect(quantity).toHaveValue("1");
    await quantity.fill("");
    await page.keyboard.press("ArrowDown");
    // min is 0, so there is no step below it.
    await expect(quantity).toHaveValue("0");
  });

  test("a decimal step does not drift", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "decimal");
    const rating = field(page, "example-rating");
    await rating.focus();

    await expect(rating).toHaveValue("2.5");
    await page.keyboard.press("ArrowUp");
    await expect(rating).toHaveValue("3");
    await page.keyboard.press("ArrowUp");
    await expect(rating).toHaveValue("3.5");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await expect(rating).toHaveValue("2");
    await page.keyboard.press("PageUp");
    await expect(rating).toHaveValue("5");
    await page.keyboard.press("PageDown");
    await expect(rating).toHaveValue("0");
  });

  test("a step that would pass a limit stops at it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "decimal");
    const rating = field(page, "example-rating");
    await rating.fill("4.8");
    await rating.press("ArrowUp");
    await expect(rating).toHaveValue("5");
  });
});

test.describe("the buttons", () => {
  test("a press steps once and keeps the focus where it was", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.focus();

    await raise(page, "example-guests").click();
    await expect(guests).toHaveValue("6");
    await expect(guests).toBeFocused();
    await lower(page, "example-guests").click();
    await lower(page, "example-guests").click();
    await expect(guests).toHaveValue("4");
    expect(await now(guests)).toBe("4");
  });

  test("a press with no focus in the field steps, and focuses nothing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    await raise(page, "example-quantity").click();
    await expect(field(page, "example-quantity")).toHaveValue("2");
    await expect(field(page, "example-quantity")).not.toBeFocused();
  });

  test("the lower button is disabled at min, and the raise button at max", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");

    // rooms: 1 to 3, starting at 1.
    await expect(lower(page, "example-rooms")).toBeDisabled();
    await expect(raise(page, "example-rooms")).toBeEnabled();
    await raise(page, "example-rooms").click();
    await expect(field(page, "example-rooms")).toHaveValue("2");
    await expect(lower(page, "example-rooms")).toBeEnabled();
    await raise(page, "example-rooms").click();
    await expect(field(page, "example-rooms")).toHaveValue("3");
    await expect(raise(page, "example-rooms")).toBeDisabled();
    await expect(lower(page, "example-rooms")).toBeEnabled();

    // A disabled button does nothing.
    await raise(page, "example-rooms").click({ force: true });
    await expect(field(page, "example-rooms")).toHaveValue("3");

    await lower(page, "example-rooms").click();
    await lower(page, "example-rooms").click();
    await expect(field(page, "example-rooms")).toHaveValue("1");
    await expect(lower(page, "example-rooms")).toBeDisabled();
  });

  test("the keys move the limits too", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.focus();
    await page.keyboard.press("End");
    await expect(raise(page, "example-guests")).toBeDisabled();
    await expect(lower(page, "example-guests")).toBeEnabled();
    await page.keyboard.press("Home");
    await expect(lower(page, "example-guests")).toBeDisabled();
    await expect(raise(page, "example-guests")).toBeEnabled();
  });

  test("holding a button repeats the step, and stops at the limit", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "server_value");
    const quantity = field(page, "example-quantity");
    await expect(quantity).toHaveValue("");

    const box = (await raise(page, "example-quantity").boundingBox())!;
    await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
    await page.mouse.down();
    // One step at once, then nothing for a moment, then a run of them.
    await expect(quantity).toHaveValue("1");
    await page.waitForTimeout(150);
    await expect(quantity).toHaveValue("1");
    await expect
      .poll(async () => Number(await quantity.inputValue()))
      .toBeGreaterThan(3);
    await page.mouse.up();

    const stopped = await quantity.inputValue();
    await page.waitForTimeout(400);
    await expect(quantity).toHaveValue(stopped);
  });

  test("a held button runs to max and stops there", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const box = (await raise(page, "example-guests").boundingBox())!;
    await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
    await page.mouse.down();
    await expect(field(page, "example-guests")).toHaveValue("10", {
      timeout: 8000,
    });
    await expect(raise(page, "example-guests")).toBeDisabled();
    await page.mouse.up();
    await expect(field(page, "example-guests")).toHaveValue("10");
  });

  test("a click from the keyboard or a screen reader steps once", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    // element.click() sends a click with no pointer press, as assistive technology does.
    await raise(page, "example-guests").evaluate((el) =>
      (el as HTMLElement).click(),
    );
    await expect(field(page, "example-guests")).toHaveValue("6");
  });
});

test.describe("typing", () => {
  test("only the characters of a number go in", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "decimal");
    const rating = field(page, "example-rating");
    await rating.fill("");
    await rating.focus();
    await page.keyboard.type("a1b.2e3 ");
    await expect(rating).toHaveValue("1.23");
  });

  test("a second decimal mark is refused, and a comma is a decimal mark", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "decimal");
    const rating = field(page, "example-rating");
    await rating.fill("");
    await rating.focus();
    await page.keyboard.type("1.2.3");
    await expect(rating).toHaveValue("1.23");
    await rating.fill("");
    await page.keyboard.type("1,5");
    await expect(rating).toHaveValue("1.5");
  });

  test("a dash is taken at the start only where a negative number is possible", async ({
    page,
    gotoExample,
  }) => {
    // guests has min 0: no minus sign.
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.fill("");
    await guests.focus();
    await page.keyboard.type("-3");
    await expect(guests).toHaveValue("3");

    // basic has no min: a minus sign is allowed once, at the start.
    await gotoExample("number_input", "basic");
    const quantity = field(page, "example-quantity");
    await quantity.fill("");
    await quantity.focus();
    await page.keyboard.type("-2-");
    await expect(quantity).toHaveValue("-2");
  });

  test("leaving the field holds a typed number to min and max", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.fill("99");
    await expect(guests).toHaveValue("99");
    await page.keyboard.press("Tab");
    await expect(guests).toHaveValue("10");
    expect(await now(guests)).toBe("10");
    await expect(raise(page, "example-guests")).toBeDisabled();
  });

  test("a typed number moves the buttons and aria-valuenow as it is typed", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const guests = field(page, "example-guests");
    await guests.fill("10");
    await expect(raise(page, "example-guests")).toBeDisabled();
    expect(await now(guests)).toBe("10");
    await guests.fill("0");
    await expect(lower(page, "example-guests")).toBeDisabled();
    await guests.fill("");
    await expect(lower(page, "example-guests")).toBeEnabled();
    await expect(raise(page, "example-guests")).toBeEnabled();
    expect(await now(guests)).toBeNull();
  });

  test("a lone dash or dot is cleared when the field is left", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    const quantity = field(page, "example-quantity");
    await quantity.fill("-");
    await page.keyboard.press("Tab");
    await expect(quantity).toHaveValue("");
  });

  test("Enter on a form submits the held value", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "form");
    const quantity = field(page, "order_quantity");
    await quantity.fill("40");
    await quantity.press("Enter");
    await expect(page.locator("#example-ordered")).toHaveText("Ordered: 10");
  });
});

test.describe("the value reaches the server", () => {
  test("stepping sends the form's phx-change, with the number", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("number_input", "server_value");
    const before = await pushCount(page);
    await field(page, "example-quantity").focus();

    await page.keyboard.press("ArrowUp");
    await expect(page.locator("#example-value")).toHaveText("1");
    await page.keyboard.press("ArrowUp");
    await expect(page.locator("#example-value")).toHaveText("2");
    await expect(page.locator("#example-changes")).toHaveText("2");
    expect(await pushCount(page)).toBe(before + 2);
  });

  test("a button press sends it too", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "server_value");
    await raise(page, "example-quantity").click();
    await expect(page.locator("#example-value")).toHaveText("1");
    await raise(page, "example-quantity").click();
    await lower(page, "example-quantity").click();
    await expect(page.locator("#example-value")).toHaveText("1");
  });

  test("typing sends it, and a rapid run of steps is not cut back by the replies", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "server_value");
    const quantity = field(page, "example-quantity");
    await quantity.focus();
    for (let i = 0; i < 8; i++) await page.keyboard.press("ArrowUp");
    await expect(quantity).toHaveValue("8");
    await expect(page.locator("#example-value")).toHaveText("8");
    await page.waitForTimeout(300);
    await expect(quantity).toHaveValue("8");
  });

  test("a button held while the replies come back is not cut back either", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "server_value");
    const quantity = field(page, "example-quantity");
    const box = (await raise(page, "example-quantity").boundingBox())!;
    await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
    await page.mouse.down();
    await expect(quantity).toHaveValue("10", { timeout: 8000 });
    await page.mouse.up();
    await expect(page.locator("#example-value")).toHaveText("10");
    await expect(quantity).toHaveValue("10");
  });
});

test.describe("the server owns the value", () => {
  test("a value the server sets shows, with no event pushed back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("number_input", "server_value");
    const before = await pushCount(page);

    await page.locator("#example-set").click();
    await expect(page.locator("#example-value")).toHaveText("7");
    await expect(field(page, "example-quantity")).toHaveValue("7");
    expect(await now(field(page, "example-quantity"))).toBe("7");

    // One push: the click itself. Writing the value into the field sent no change.
    expect(await pushCount(page)).toBe(before + 1);
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#example-changes")).toHaveText("0");
  });

  test("the server can clear it, and a person can then step from empty", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "server_value");
    await page.locator("#example-set").click();
    await expect(field(page, "example-quantity")).toHaveValue("7");
    await page.locator("#example-clear").click();
    await expect(field(page, "example-quantity")).toHaveValue("");
    await expect(lower(page, "example-quantity")).toBeEnabled();

    await raise(page, "example-quantity").click();
    await expect(page.locator("#example-value")).toHaveText("1");
  });

  test("the buttons follow a value the server sets to a limit", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "server_value");
    await page.locator("#example-set").click();
    await expect(field(page, "example-quantity")).toHaveValue("7");
    await expect(raise(page, "example-quantity")).toBeEnabled();
    await field(page, "example-quantity").focus();
    await page.keyboard.press("End");
    await expect(raise(page, "example-quantity")).toBeDisabled();
    await page.locator("#example-set").click();
    await expect(field(page, "example-quantity")).toHaveValue("7");
    await expect(raise(page, "example-quantity")).toBeEnabled();
  });

  test("what a person typed stays across server patches", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("number_input", "server_value");
    const quantity = field(page, "example-quantity");
    await quantity.fill("4");
    await expect(page.locator("#example-value")).toHaveText("4");
    await page.keyboard.press("Tab");
    await quantity.evaluate((el: HTMLInputElement) => el.blur());

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(quantity).toHaveValue("4");
    expect(await now(quantity)).toBe("4");
    await expect(lower(page, "example-quantity")).toBeEnabled();
  });

  test("the buttons keep their limits across a patch", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("number_input", "server_value");
    const quantity = field(page, "example-quantity");
    await quantity.focus();
    await page.keyboard.press("End");
    await expect(quantity).toHaveValue("10");
    await expect(raise(page, "example-quantity")).toBeDisabled();
    await quantity.evaluate((el: HTMLInputElement) => el.blur());

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(quantity).toHaveValue("10");
    await expect(raise(page, "example-quantity")).toBeDisabled();
    await expect(lower(page, "example-quantity")).toBeEnabled();
  });

  test("a form keeps its typed value over a reconnect", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("number_input", "form");
    const quantity = field(page, "order_quantity");
    await quantity.focus();
    await page.keyboard.press("ArrowUp");
    await page.keyboard.press("ArrowUp");
    await expect(quantity).toHaveValue("4");

    await reconnect(page);
    await expect(quantity).toHaveValue("4");
    await expect(raise(page, "order_quantity")).toBeEnabled();
  });
});

test.describe("in a form", () => {
  test("an error shows only after the input was used, and is announced", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "form");
    const quantity = field(page, "order_quantity");

    await expect(page.locator("[role=alert]")).toHaveCount(0);
    await expect(quantity).not.toHaveAttribute("aria-invalid", "true");
    await expect(quantity).toHaveAccessibleDescription(
      "How many to order, 1 to 10.",
    );

    await quantity.fill("");
    const error = page.locator("#order_quantity-error");
    await expect(error).toBeVisible();
    await expect(error).toHaveText("can't be blank");
    await expect(quantity).toHaveAttribute("aria-invalid", "true");
    await expect(quantity).toHaveAttribute(
      "aria-describedby",
      "order_quantity-description order_quantity-error",
    );

    // The box takes the destructive border.
    const text = await error.evaluate((el) => getComputedStyle(el).color);
    await expect
      .poll(() =>
        root(page, "order_quantity").evaluate(
          (el) => getComputedStyle(el).borderTopColor,
        ),
      )
      .toBe(text);

    await raise(page, "order_quantity").click();
    await expect(error).toHaveCount(0);
    await expect(quantity).toHaveValue("1");
  });

  test("a submit shows the number ordered", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "form");
    await raise(page, "order_quantity").click();
    await page.getByRole("button", { name: "Order" }).click();
    await expect(page.locator("#example-ordered")).toHaveText("Ordered: 3");
  });

  test("an empty submit shows the error", async ({ page, gotoExample }) => {
    await gotoExample("number_input", "form");
    await field(page, "order_quantity").fill("");
    await page.getByRole("button", { name: "Order" }).click();
    await expect(page.locator("#order_quantity-error")).toBeVisible();
    await expect(page.locator("#example-ordered")).toHaveCount(0);
  });

  test("in Kiswahili the error comes from the host's errors domain", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "form", { locale: "sw" });
    await field(page, "order_quantity").fill("");
    await expect(page.locator("#order_quantity-error")).toHaveText(
      "haiwezi kuwa tupu",
    );
    await expect(field(page, "order_quantity")).toHaveAccessibleName("Idadi");
  });
});

test.describe("shadcn's box", () => {
  test("the whole control is the box of an input: the same height and width", async ({
    page,
    gotoExample,
    expectSameBox,
  }) => {
    await gotoExample("number_input", "basic");
    await expectSameBox(
      root(page, "example-quantity"),
      field(page, "example-name"),
    );
    const style = await root(page, "example-quantity").evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        height: s.height,
        boxSizing: s.boxSizing,
        radius: s.borderTopLeftRadius,
        border: s.borderTopWidth,
        borderStyle: s.borderTopStyle,
        background: s.backgroundColor,
        overflow: s.overflow,
      };
    });
    expect(style.height).toBe("36px");
    expect(style.boxSizing).toBe("border-box");
    expect(style.radius).toBe(corners.md);
    expect(style.border).toBe("1px");
    expect(style.borderStyle).toBe("solid");
    expect(style.background).toBe("rgba(0, 0, 0, 0)");
    expect(style.overflow).toBe("hidden");
  });

  test("the small one is 32 px high, like a small input", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    expect(
      await root(page, "example-small").evaluate(
        (el) => getComputedStyle(el).height,
      ),
    ).toBe("32px");
  });

  test("the buttons are square: 36 by 36 inside the border, with one divider each", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    const parts = await root(page, "example-quantity").evaluate((el) => {
      const [down, up] = [...el.querySelectorAll("button")].map((b) => {
        const r = b.getBoundingClientRect();
        const s = getComputedStyle(b);
        return {
          width: r.width,
          height: r.height,
          start: s.borderInlineStartWidth,
          end: s.borderInlineEndWidth,
        };
      });
      const wrapper = el.getBoundingClientRect();
      const input = el.querySelector("input")!.getBoundingClientRect();
      return { down, up, wrapper: wrapper.width, input: input.width };
    });

    expect(parts.down.width).toBe(36);
    expect(parts.up.width).toBe(36);
    // The box's own border is 1 px, so the buttons fill the inside: 34 high.
    expect(parts.down.height).toBe(34);
    expect(parts.down.end).toBe("1px");
    expect(parts.down.start).toBe("0px");
    expect(parts.up.start).toBe("1px");
    expect(parts.up.end).toBe("0px");
    expect(parts.input).toBeCloseTo(parts.wrapper - 2 - 72, 0);
  });

  test("the number is centred and in tabular figures", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    const style = await field(page, "example-quantity").evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        align: s.textAlign,
        variant: s.fontVariantNumeric,
        size: s.fontSize,
      };
    });
    expect(style.align).toBe("center");
    expect(style.variant).toContain("tabular-nums");
    expect(style.size).toBe("14px");
  });

  test("a focused field draws one inset ring round the whole box, no outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    const box = root(page, "example-quantity");
    const idle = await box.evaluate((el) => getComputedStyle(el).boxShadow);
    expect(idle).not.toContain("inset");

    await page.keyboard.press("Tab");
    await expect(field(page, "example-quantity")).toBeFocused();
    const style = await box.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        shadow: s.boxShadow,
        inputOutline: getComputedStyle(el.querySelector("input")!).outlineStyle,
      };
    });
    const inset = style.shadow
      .split(/,(?![^(]*\))/)
      .find((s) => s.includes("inset"));
    expect(inset).toBeDefined();
    expect(inset).toContain("1.5px");
    expect(inset).not.toMatch(/rgba\(|\/ ?0?\.\d/);
    expect(style.inputOutline).toBe("none");
  });

  test("in the dark theme the box is tinted, not transparent", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic", { theme: "dark" });
    const background = await root(page, "example-quantity").evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    expect(background).not.toBe("rgba(0, 0, 0, 0)");
  });

  test("the minus and the plus are Lucide's, 16 px, and hidden from assistive technology", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "basic");
    const icons = root(page, "example-quantity").locator("button svg");
    await expect(icons).toHaveCount(2);
    for (const icon of await icons.all()) {
      await expect(icon).toHaveAttribute("aria-hidden", "true");
      const box = (await icon.boundingBox())!;
      expect(box.width).toBe(16);
    }
    expect(
      await root(page, "example-quantity")
        .locator("button path")
        .evaluateAll((p) => p.map((x) => x.getAttribute("d"))),
    ).toEqual(["M5 12h14", "M5 12h14", "M12 5v14"]);
  });

  test("a disabled button is dimmed and takes no pointer", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("number_input", "min_max");
    const button = lower(page, "example-rooms");
    await expect(button).toBeDisabled();
    const style = await button.evaluate((el) => {
      const s = getComputedStyle(el);
      return { opacity: s.opacity, events: s.pointerEvents };
    });
    expect(style.opacity).toBe("0.5");
    expect(style.events).toBe("none");
  });
});

test("number_input/controls passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("number_input", "controls", { theme });
    await axeCheck(page);
  });
});

test("the number moves to its new value, and stays still when movement is off", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("number_input", "controls");
  const input = page.locator("#example-end");
  const moved = () =>
    input.evaluate((el: HTMLInputElement) => {
      const seen: number[] = [];
      const real = el.animate.bind(el);
      el.animate = (...args) => {
        seen.push(1);
        return real(...args);
      };
      el.dispatchEvent(
        new KeyboardEvent("keydown", { key: "ArrowUp", bubbles: true }),
      );
      el.animate = real;
      return seen.length;
    });
  expect(await moved()).toBe(1);
  await expect(input).toHaveValue("13");
  await page.addStyleTag({ content: "html:root { --motion: 0 }" });
  expect(await moved()).toBe(0);
  await expect(input).toHaveValue("14");
});

test("with both buttons at the end the number comes first", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("number_input", "controls");
  const root = page.locator("#example-end-root");
  const left = async (selector: string) =>
    (await root.locator(selector).boundingBox())!.x;
  expect(await left("input")).toBeLessThan(
    await left('[data-number-step="-1"]'),
  );
  expect(await left('[data-number-step="-1"]')).toBeLessThan(
    await left('[data-number-step="1"]'),
  );
  await root.locator('[data-number-step="1"]').click();
  await expect(page.locator("#example-end")).toHaveValue("13");
  await expect(
    page.locator('#example-none-root [data-number-step="1"]'),
  ).toBeHidden();
});
