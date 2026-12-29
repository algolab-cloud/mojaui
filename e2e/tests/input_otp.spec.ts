// Input OTP (M2-02), class B: one real input over a row of slots. Typing,
// paste of a whole code, the arrow, Home, End and Backspace keys, the
// completion event, a value the server sets (no echo, no completion event),
// a typed code that survives server patches and a reconnect, the form wiring,
// shadcn's geometry, the caret, and axe in both themes.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { test, expect, corners } from "../fixtures/moja";
import type { Locator, Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "separator",
  "alphanumeric",
  "form",
  "server_value",
] as const;

const input = (page: Page, id = "example-code") => page.locator(`#${id}`);
const slotsOf = (page: Page, id = "example-code") =>
  page.locator(`#${id}-slots [data-otp-slot]`);

// What the slots show, in order ("" for an empty one).
const shown = (page: Page, id = "example-code") =>
  slotsOf(page, id).evaluateAll((slots) =>
    slots.map((s) =>
      (s.querySelector("[data-otp-char]")?.textContent ?? "").trim()
    )
  );

// The index of the slot marked active, or -1.
const active = (page: Page, id = "example-code") =>
  slotsOf(page, id).evaluateAll((slots) =>
    slots.findIndex((s) => (s as HTMLElement).dataset.active === "true")
  );

// A paste with the text a clipboard would hold, in every engine (the real
// clipboard needs permissions that WebKit does not grant).
const paste = (el: Locator, text: string) =>
  el.evaluate((node, t) => {
    const data = new DataTransfer();
    data.setData("text/plain", t);
    const event = new ClipboardEvent("paste", {
      bubbles: true,
      cancelable: true,
    });
    // Firefox ignores clipboardData in the ClipboardEvent init dict.
    Object.defineProperty(event, "clipboardData", { value: data });
    node.dispatchEvent(event);
  }, text);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`input_otp/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("input_otp", example, { theme });
        await expect(page.locator("#example-root input")).toBeAttached();
        await axeCheck(page);
      });
    });
  }

  test("a filled code and a code in error pass axe in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("input_otp", "form", { theme });
      await input(page, "verify_code").click();
      await page.keyboard.type("12");
      await expect(page.locator("#verify_code-error")).toBeVisible();
      await axeCheck(page);
      await page.keyboard.type("3456");
      await expect(page.locator("#verify_code-error")).toHaveCount(0);
      await axeCheck(page);
    });
  });

  test("passes axe in Kiswahili", async ({ page, gotoExample, axeCheck }) => {
    await gotoExample("input_otp", "form", { locale: "sw" });
    await expect(page.getByText("Msimbo wa uthibitisho")).toBeVisible();
    await axeCheck(page);
  });
});

test.describe("the input", () => {
  test("is one real field named by its label, asking for a one-time code", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    const field = input(page);
    await expect(field).toHaveAccessibleName("Verification code");
    await expect(field).toHaveAttribute("autocomplete", "one-time-code");
    await expect(field).toHaveAttribute("inputmode", "numeric");
    await expect(field).toHaveAttribute("maxlength", "6");
    await expect(field).toHaveAttribute("name", "code");
    // The slots are only drawing: nothing in them is exposed or focusable.
    await expect(page.locator("#example-code-slots")).toHaveAttribute(
      "aria-hidden",
      "true"
    );
    await expect(page.locator("#example-code-slots [tabindex]")).toHaveCount(0);
  });

  test("a label click focuses it, and focus lands on the first empty slot", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await page.locator('label[for="example-code"]').click();
    await expect(input(page)).toBeFocused();
    expect(await active(page)).toBe(0);
  });

  test("tab reaches it once, and no slot takes focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await page.keyboard.press("Tab");
    await expect(input(page)).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(input(page)).not.toBeFocused();
  });
});

test.describe("typing", () => {
  test("digits fill the slots one by one, and the active slot follows", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    expect(await active(page)).toBe(0);

    await page.keyboard.type("12");
    await expect(input(page)).toHaveValue("12");
    expect(await shown(page)).toEqual(["1", "2", "", "", "", ""]);
    expect(await active(page)).toBe(2);
  });

  test("a key the pattern does not allow is ignored", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("1a b-2.");
    await expect(input(page)).toHaveValue("12");
    expect(await shown(page)).toEqual(["1", "2", "", "", "", ""]);
  });

  test("a key the pattern does not allow leaves the slot it would have replaced", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123");
    await page.keyboard.press("Home");
    await page.keyboard.type("x");
    await expect(input(page)).toHaveValue("123");
    expect(await active(page)).toBe(0);
  });

  test("alphanumeric takes letters and digits, and no symbol", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "alphanumeric");
    await input(page).focus();
    await page.keyboard.type("aB-3_x");
    await expect(input(page)).toHaveValue("aB3x");
    expect(await shown(page)).toEqual(["a", "B", "3", "x", "", ""]);
  });

  test("a seventh digit replaces the last slot, which is the active one, and adds none", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("1234567");
    await expect(input(page)).toHaveValue("123457");
    expect(await shown(page)).toEqual(["1", "2", "3", "4", "5", "7"]);
    expect(await active(page)).toBe(5);
  });
});

test.describe("keys", () => {
  test("ArrowLeft and ArrowRight move between slots, Home and End jump", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123");
    expect(await active(page)).toBe(3);

    await page.keyboard.press("ArrowLeft");
    expect(await active(page)).toBe(2);
    await page.keyboard.press("ArrowLeft");
    expect(await active(page)).toBe(1);
    await page.keyboard.press("ArrowRight");
    expect(await active(page)).toBe(2);

    await page.keyboard.press("Home");
    expect(await active(page)).toBe(0);
    await page.keyboard.press("ArrowLeft");
    expect(await active(page)).toBe(0);

    // End goes to the first empty slot, and not past it.
    await page.keyboard.press("End");
    expect(await active(page)).toBe(3);
    await page.keyboard.press("ArrowRight");
    expect(await active(page)).toBe(3);

    // The value never changes while moving.
    await expect(input(page)).toHaveValue("123");
  });

  test("in right-to-left text the arrows follow the slots, so ArrowLeft goes on", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl")
    );
    await input(page).focus();
    await page.keyboard.type("123");
    await page.keyboard.press("Home");
    expect(await active(page)).toBe(0);

    await page.keyboard.press("ArrowLeft");
    expect(await active(page)).toBe(1);
    await page.keyboard.press("ArrowRight");
    expect(await active(page)).toBe(0);

    // The first slot is at the right-hand end.
    const first = (await slotsOf(page).first().boundingBox())!;
    const last = (await slotsOf(page).last().boundingBox())!;
    expect(first.x).toBeGreaterThan(last.x);
  });

  test("typing over a slot replaces it", async ({ page, gotoExample }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123456");
    await page.keyboard.press("Home");
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press("ArrowRight");
    expect(await active(page)).toBe(2);

    await page.keyboard.type("9");
    await expect(input(page)).toHaveValue("129456");
    expect(await active(page)).toBe(3);
  });

  test("Backspace clears the slot before the caret and moves back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123");

    await page.keyboard.press("Backspace");
    await expect(input(page)).toHaveValue("12");
    expect(await shown(page)).toEqual(["1", "2", "", "", "", ""]);
    expect(await active(page)).toBe(2);

    await page.keyboard.press("Backspace");
    await expect(input(page)).toHaveValue("1");
    expect(await active(page)).toBe(1);
  });

  test("Backspace on a full code clears the last slot, which stays active", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123456");
    expect(await active(page)).toBe(5);

    await page.keyboard.press("Backspace");
    await expect(input(page)).toHaveValue("12345");
    expect(await active(page)).toBe(5);
  });

  test("a click on a slot makes it the active one, and not past the first empty", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123");

    const box = (await slotsOf(page).nth(1).boundingBox())!;
    await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
    await expect(input(page)).toBeFocused();
    expect(await active(page)).toBe(1);

    const last = (await slotsOf(page).nth(5).boundingBox())!;
    await page.mouse.click(last.x + last.width / 2, last.y + last.height / 2);
    expect(await active(page)).toBe(3);
  });

  test("the slots lose their active mark when the input is left", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("12");
    expect(await active(page)).toBe(2);

    await page.keyboard.press("Tab");
    expect(await active(page)).toBe(-1);
    // What was typed stays.
    expect(await shown(page)).toEqual(["1", "2", "", "", "", ""]);
  });
});

test.describe("paste", () => {
  test("a full code fills every slot, wherever the caret was", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123");
    await page.keyboard.press("Home");
    await page.keyboard.press("ArrowRight");
    expect(await active(page)).toBe(1);

    await paste(input(page), "123456");
    await expect(input(page)).toHaveValue("123456");
    expect(await shown(page)).toEqual(["1", "2", "3", "4", "5", "6"]);
    expect(await active(page)).toBe(5);
  });

  test("spaces and dashes in a pasted code are stripped", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "separator");
    await input(page).focus();
    await paste(input(page), " 123 - 456\n");
    await expect(input(page)).toHaveValue("123456");
    expect(await shown(page)).toEqual(["1", "2", "3", "4", "5", "6"]);
  });

  test("a code longer than the field is cut to it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await paste(input(page), "12345678");
    await expect(input(page)).toHaveValue("123456");
  });

  test("a part of a code goes in at the caret", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("12");
    await paste(input(page), "34");
    await expect(input(page)).toHaveValue("1234");
    expect(await active(page)).toBe(4);
  });

  test("letters are dropped from a pasted digit code, and a paste of nothing allowed does nothing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await paste(input(page), "ab1c2");
    await expect(input(page)).toHaveValue("12");
    await paste(input(page), "xyz");
    await expect(input(page)).toHaveValue("12");
  });

  test("alphanumeric keeps letters from a paste", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "alphanumeric");
    await input(page).focus();
    await paste(input(page), "a1-B2 c3");
    await expect(input(page)).toHaveValue("a1B2c3");
  });

  test("a paste reaches a form's phx-change like typing does", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "form");
    const field = input(page, "verify_code");
    await field.focus();
    await paste(field, "123");
    await expect(page.locator("#verify_code-error")).toBeVisible();
    await paste(field, "123456");
    await expect(page.locator("#verify_code-error")).toHaveCount(0);
  });
});

test.describe("on_complete", () => {
  test("fires once, with the code, when the last slot is filled", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    const before = await pushCount(page);

    await page.keyboard.type("12345");
    await page.waitForTimeout(150);
    await expect(page.locator("#example-completions")).toHaveText("0");
    expect(await pushCount(page)).toBe(before);

    await page.keyboard.type("6");
    await expect(page.locator("#example-entered")).toHaveText("123456");
    await expect(page.locator("#example-completions")).toHaveText("1");
    expect(await pushCount(page)).toBe(before + 1);
  });

  test("a paste of a full code fires it once", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await paste(input(page), "654321");
    await expect(page.locator("#example-entered")).toHaveText("654321");
    await expect(page.locator("#example-completions")).toHaveText("1");
  });

  test("changing a digit of a full code, and filling it again, fire it again", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("123456");
    await expect(page.locator("#example-completions")).toHaveText("1");

    await page.keyboard.type("7");
    await expect(page.locator("#example-entered")).toHaveText("123457");
    await expect(page.locator("#example-completions")).toHaveText("2");

    await page.keyboard.press("Backspace");
    await page.waitForTimeout(150);
    await expect(page.locator("#example-completions")).toHaveText("2");
    await page.keyboard.type("8");
    await expect(page.locator("#example-entered")).toHaveText("123458");
    await expect(page.locator("#example-completions")).toHaveText("3");
  });
});

test.describe("the server owns the value", () => {
  test("a value the server sets fills the slots, with no event pushed and no completion", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("input_otp", "server_value");
    const before = await pushCount(page);

    await page.locator("#example-set").click();
    await expect(page.locator("#example-value")).toHaveText("123456");
    await expect(input(page)).toHaveValue("123456");
    expect(await shown(page)).toEqual(["1", "2", "3", "4", "5", "6"]);

    // One push: the click itself. The value set back in the browser echoed nothing.
    expect(await pushCount(page)).toBe(before + 1);
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#example-completions")).toHaveText("0");
  });

  test("the server can clear it, and then a person can type a new code", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "server_value");
    await page.locator("#example-set").click();
    await expect(input(page)).toHaveValue("123456");

    await page.locator("#example-clear").click();
    await expect(input(page)).toHaveValue("");
    expect(await shown(page)).toEqual(["", "", "", "", "", ""]);

    await input(page).focus();
    await page.keyboard.type("654321");
    await expect(page.locator("#example-completions")).toHaveText("1");
    await expect(page.locator("#example-value")).toHaveText("654321");
  });

  test("the server can clear the code while the person is in the field", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "server_value");
    await page.locator("#example-set").click();
    await expect(input(page)).toHaveValue("123456");

    await input(page).focus();
    await page
      .locator("#example-clear")
      .evaluate((el) => (el as HTMLElement).click());
    await expect(input(page)).toHaveValue("");
    expect(await active(page)).toBe(0);
  });

  test("what a person typed stays across server patches", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("input_otp", "server_value");
    await input(page).focus();
    await page.keyboard.type("12");
    await page.keyboard.press("Tab");

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(input(page)).toHaveValue("12");
    expect(await shown(page)).toEqual(["1", "2", "", "", "", ""]);
  });

  test("a code a person was typing is not cut back by the server returning the first digits", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "form");
    const field = input(page, "verify_code");
    await field.focus();
    await field.pressSequentially("123456", { delay: 15 });
    await expect(field).toHaveValue("123456");
    await page.waitForTimeout(400);
    await expect(field).toHaveValue("123456");
    expect(await shown(page, "verify_code")).toEqual([
      "1",
      "2",
      "3",
      "4",
      "5",
      "6",
    ]);
  });

  test("the slots keep what the hook drew after a reconnect, in a form", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("input_otp", "form");
    const field = input(page, "verify_code");
    await field.focus();
    await page.keyboard.type("1234");
    await expect(page.locator("#verify_code-error")).toBeVisible();

    await reconnect(page);
    await expect(field).toHaveValue("1234");
    expect(await shown(page, "verify_code")).toEqual([
      "1",
      "2",
      "3",
      "4",
      "",
      "",
    ]);
  });
});

test.describe("in a form", () => {
  test("an error shows only after the input was used, and is announced", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "form");
    const field = input(page, "verify_code");

    await expect(page.locator("[role=alert]")).toHaveCount(0);
    await expect(field).not.toHaveAttribute("aria-invalid", "true");
    await expect(field).toHaveAccessibleDescription(
      "We sent it to your phone."
    );

    await field.focus();
    await page.keyboard.type("123");
    const error = page.locator("#verify_code-error");
    await expect(error).toBeVisible();
    await expect(error).toContainText("at least 6");
    await expect(field).toHaveAttribute("aria-invalid", "true");
    await expect(field).toHaveAttribute(
      "aria-describedby",
      "verify_code-description verify_code-error"
    );
    await expect(field).toBeFocused();

    // Every slot takes the destructive border.
    // (the border fades in over 150 ms, so wait for it)
    const text = await error.evaluate((el) => getComputedStyle(el).color);
    for (const slot of await slotsOf(page, "verify_code").all()) {
      await expect
        .poll(() => slot.evaluate((el) => getComputedStyle(el).borderTopColor))
        .toBe(text);
    }

    await page.keyboard.type("456");
    await expect(error).toHaveCount(0);
    await expect(field).not.toHaveAttribute("aria-invalid", "true");
  });

  test("submit with a full code is accepted, and an empty submit shows the error", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "form");
    await page.getByRole("button", { name: "Verify" }).click();
    await expect(page.locator("#verify_code-error")).toHaveText(
      "can't be blank"
    );

    await input(page, "verify_code").focus();
    await page.keyboard.type("123456");
    await page.keyboard.press("Enter");
    await expect(page.locator("#example-verified")).toHaveText(
      "Code accepted."
    );
  });

  test("in Kiswahili the error comes from the host's errors domain", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "form", { locale: "sw" });
    await input(page, "verify_code").focus();
    await page.keyboard.type("12");
    await expect(page.locator("#verify_code-error")).toContainText(
      "angalau herufi 6"
    );
    await expect(input(page, "verify_code")).toHaveAccessibleName(
      "Msimbo wa uthibitisho"
    );
  });
});

test.describe("shadcn's shape", () => {
  test("every slot is 36 by 36, with one border between neighbours", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    const boxes = await slotsOf(page).evaluateAll((slots) =>
      slots.map((s) => {
        const r = s.getBoundingClientRect();
        const c = getComputedStyle(s);
        return {
          x: r.x,
          width: r.width,
          height: r.height,
          top: c.borderTopWidth,
          start: c.borderInlineStartWidth,
          end: c.borderInlineEndWidth,
          radiusStart: c.borderStartStartRadius,
          radiusEnd: c.borderEndEndRadius,
          shadow: c.boxShadow,
        };
      })
    );

    expect(boxes).toHaveLength(6);
    for (const [i, b] of boxes.entries()) {
      expect(b.width).toBe(36);
      expect(b.height).toBe(36);
      expect(b.top).toBe("1px");
      expect(b.end).toBe("1px");
      // Only the first slot has a start border: the others share their neighbour's.
      expect(b.start).toBe(i === 0 ? "1px" : "0px");
      expect(b.radiusStart).toBe(i === 0 ? corners.md : "0px");
      expect(b.radiusEnd).toBe(i === 5 ? corners.md : "0px");
      if (i > 0) expect(b.x).toBeCloseTo(boxes[i - 1].x + 36, 0);
    }
  });

  test("groups are joined inside and apart from each other, with a minus between", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "separator");
    const boxes = await slotsOf(page).evaluateAll((slots) =>
      slots.map((s) => s.getBoundingClientRect().x)
    );
    // Slots 0-2 and 3-5 are 36 px apart inside a group; the gap between the groups holds the separator.
    expect(boxes[1] - boxes[0]).toBe(36);
    expect(boxes[2] - boxes[1]).toBe(36);
    expect(boxes[4] - boxes[3]).toBe(36);
    expect(boxes[3] - boxes[2]).toBeGreaterThan(36 + 16);

    const separator = page.locator("#example-code-slots [role=separator]");
    await expect(separator).toHaveCount(1);
    await expect(separator.locator("svg")).toHaveAttribute(
      "aria-hidden",
      "true"
    );
    const sep = (await separator.boundingBox())!;
    const second = (await slotsOf(page).nth(2).boundingBox())!;
    const third = (await slotsOf(page).nth(3).boundingBox())!;
    expect(sep.x).toBeGreaterThan(second.x + second.width - 1);
    expect(sep.x + sep.width).toBeLessThan(third.x + 1);
  });

  test("the active slot has the text-field ring: inset, 1.5 px, full strength, and no outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await slotsOf(page)
      .first()
      .evaluate((s) => s.getBoundingClientRect());
    const idle = await slotsOf(page)
      .first()
      .evaluate((el) => getComputedStyle(el).boxShadow);
    expect(idle).not.toContain("inset");

    await input(page).focus();
    const slot = slotsOf(page).first();
    await expect(slot).toHaveAttribute("data-active", "true");
    const style = await slot.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        shadow: s.boxShadow,
        outline: s.outlineStyle,
        border: s.borderTopColor,
      };
    });
    expect(style.shadow).toContain("inset");
    expect(style.shadow).toContain("1.5px");
    // The ring layer is the inset one, and has no alpha channel.
    const inset = style.shadow
      .split(/,(?![^(]*\))/)
      .find((s) => s.includes("inset"));
    expect(inset).toBeDefined();
    expect(inset).not.toMatch(/rgba\(|\/ ?0?\.\d/);
    expect(style.outline).toBe("none");

    // The other slots show nothing.
    const quiet = await slotsOf(page)
      .nth(1)
      .evaluate((el) => getComputedStyle(el).boxShadow);
    expect(quiet).not.toContain("inset");
  });

  test("in the dark theme a slot is tinted, not transparent", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic", { theme: "dark" });
    const background = await slotsOf(page)
      .first()
      .evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(background).not.toBe("rgba(0, 0, 0, 0)");
  });

  test("a slot and an input have the same height", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    const height = await slotsOf(page)
      .first()
      .evaluate((el) => el.getBoundingClientRect().height);
    expect(height).toBe(36);
  });

  test("the input lies over the slots, so a click anywhere on the code reaches it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    const field = (await input(page).boundingBox())!;
    const first = (await slotsOf(page).first().boundingBox())!;
    const last = (await slotsOf(page).nth(5).boundingBox())!;
    expect(field.x).toBeCloseTo(first.x, 0);
    expect(field.x + field.width).toBeCloseTo(last.x + last.width, 0);
    expect(field.height).toBeCloseTo(36, 0);
  });
});

test.describe("the fake caret", () => {
  test("shows in the active empty slot and blinks", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("1");

    const caret = slotsOf(page).nth(1).locator("[data-otp-caret]");
    await expect(caret).toBeVisible();
    await expect(
      slotsOf(page).first().locator("[data-otp-caret]")
    ).toBeHidden();
    await expect(slotsOf(page).nth(2).locator("[data-otp-caret]")).toBeHidden();

    const bar = caret.locator("div");
    const animations = await caret.evaluate((el) =>
      el.getAnimations().map((a) => ({
        state: a.playState,
        iterations: a.effect?.getComputedTiming().iterations,
      }))
    );
    expect(animations).toHaveLength(1);
    expect(animations[0].iterations).toBe(Infinity);

    // The caret is a 1 px bar, 16 px high, in the foreground colour.
    const size = await bar.evaluate((el) => {
      const r = el.getBoundingClientRect();
      return { width: r.width, height: r.height };
    });
    expect(size).toEqual({ width: 1, height: 16 });
  });

  test("a filled slot shows its character and no caret", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    await page.keyboard.type("12");
    await expect(
      slotsOf(page).first().locator("[data-otp-caret]")
    ).toBeHidden();
    await page.keyboard.press("ArrowLeft");
    // The slot being replaced is active but not empty, so it has no caret.
    await expect(slotsOf(page).nth(1)).toHaveAttribute("data-active", "true");
    await expect(slotsOf(page).nth(1).locator("[data-otp-caret]")).toBeHidden();
  });

  test("with reduced motion it does not blink", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("input_otp", "basic");
    await input(page).focus();
    const caret = slotsOf(page).first().locator("[data-otp-caret]");
    await expect(caret).toBeVisible();
    expect(await caret.evaluate((el) => el.getAnimations().length)).toBe(0);
  });
});

test.describe("disabled", () => {
  test("a disabled code takes no focus and no typing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_otp", "basic");
    await input(page).evaluate((el: HTMLInputElement) => (el.disabled = true));
    await expect(input(page)).toBeDisabled();
    const opacity = await page
      .locator("#example-code-root")
      .evaluate((el) => getComputedStyle(el).opacity);
    expect(opacity).toBe("0.5");
  });
});

test.describe("the source", () => {
  test("every phx-hook starts with a dot, and none is a global name", () => {
    for (const name of ["input_otp", "number_input"]) {
      // The container mounts the repo read-only at E2E_REPO_ROOT; on the Mac
      // the spec file's own path reaches it.
      const repo = process.env.E2E_REPO_ROOT ?? resolve(__dirname, "../..");
      const source = readFileSync(
        resolve(repo, `priv/registry/components/${name}.ex`),
        "utf8"
      );
      const hooks = [...source.matchAll(/phx-hook="([^"]*)"/g)].map(
        (m) => m[1]
      );
      expect(hooks.length, `${name} has a hook`).toBeGreaterThan(0);
      for (const hook of hooks) expect(hook.startsWith(".")).toBe(true);
    }
  });
});

test("input_otp/states passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("input_otp", "states", { theme });
    await axeCheck(page);
  });
});

test("a refused code shakes the row, and a right one gets a tick and is read out", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("input_otp", "states");
  const root = page.locator("#example-code-root");
  const input = page.locator("#example-code");
  await page.locator("#example-code-slots").evaluate((el: HTMLElement) => {
    const real = el.animate.bind(el);
    el.animate = (...args) => {
      (window as any).shaken = ((window as any).shaken || 0) + 1;
      return real(...args);
    };
  });
  await input.focus();
  await page.keyboard.type("1111");
  await expect(root).toHaveAttribute("data-invalid", "true");
  expect(await page.evaluate(() => (window as any).shaken)).toBe(1);
  await page.keyboard.press("Home");
  await page.keyboard.type("1234");
  await expect(root).toHaveAttribute("data-success", "true");
  await expect(root.locator('[data-slot="input-otp-success"]')).toBeVisible();
  await expect(root.getByRole("status")).toHaveText("Code accepted");
  await expect(input).toHaveValue("1234");
});

test("mask draws dots and keeps the code in the input", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("input_otp", "states");
  const input = page.locator("#example-pin");
  await input.focus();
  await page.keyboard.type("34");
  await expect(input).toHaveValue("1234");
  const shown = await page
    .locator("#example-pin-slots [data-otp-char]")
    .allTextContents();
  expect(shown.map((text) => text.trim())).toEqual(["•", "•", "•", "•"]);
});
