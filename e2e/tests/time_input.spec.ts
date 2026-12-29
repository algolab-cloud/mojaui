// Time input, class B: parts typed one at a time on a 24 or 12 hour clock, the
// minute step, min and max, the value reaching the form, a value the server
// sets, patches, a reconnect, and axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "twelve_hour",
  "bounds",
  "form",
  "server_value",
] as const;

const part = (page: Page, id: string, name = "hour") =>
  page.locator(name === "hour" ? `#${id}` : `#${id}-${name}`);
const value = (page: Page, id: string) => page.locator(`#${id}-value`);

// The room on each side of every separator: from the text (or placeholder) of
// the part before it to the mark, and from the mark to the next part's text.
const gaps = (page: Page, id: string) =>
  page.locator(`#${id}-root [data-segments-box]`).evaluate((box) => {
    const ink = (input: HTMLInputElement) => {
      const style = getComputedStyle(input);
      const context = document.createElement("canvas").getContext("2d")!;
      context.font = `${style.fontSize} ${style.fontFamily}`;
      const probe = document.createElement("span");
      probe.textContent = input.value || input.placeholder;
      probe.style.cssText = `position:absolute;visibility:hidden;white-space:pre;font:${style.font};font-variant-numeric:${style.fontVariantNumeric}`;
      document.body.append(probe);
      const width = probe.getBoundingClientRect().width;
      probe.remove();
      const r = input.getBoundingClientRect();
      const middle = r.left + r.width / 2;
      return { left: middle - width / 2, right: middle + width / 2 };
    };
    const inputs = [...box.querySelectorAll<HTMLInputElement>("[data-part]")];
    return [...box.querySelectorAll("[data-separator]")].map((mark, i) => {
      const range = document.createRange();
      range.selectNodeContents(mark.firstChild!);
      const text = mark.textContent!;
      range.setStart(mark.firstChild!, text.indexOf(text.trim()));
      range.setEnd(mark.firstChild!, text.indexOf(text.trim()) + 1);
      const glyph = range.getBoundingClientRect();
      return {
        before: glyph.left - ink(inputs[i]).right,
        after: ink(inputs[i + 1]).left - glyph.right,
      };
    });
  });

// Records each submit the browser fires, with what the form would send.
const watchSubmits = (page: Page, name: string) =>
  page.evaluate((name) => {
    const w = window as unknown as { __submits: string[] };
    w.__submits = [];
    window.addEventListener(
      "submit",
      (e) => {
        const form = new FormData(e.target as HTMLFormElement);
        w.__submits.push(String(form.get(name)));
      },
      true,
    );
  }, name);
const submits = (page: Page) =>
  page.evaluate(() => (window as unknown as { __submits: string[] }).__submits);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`time_input/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("time_input", example, { theme });
        await expect(page.locator("#example-root input").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test("the parts are spin buttons in a named group, in both languages", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_input", "basic");
  await expect(page.getByRole("group", { name: "Start time" })).toBeVisible();
  const hour = part(page, "example-start");
  await expect(hour).toHaveRole("spinbutton");
  await expect(hour).toHaveAccessibleName("Hour");
  await expect(hour).toHaveAttribute("aria-valuenow", "9");
  await gotoExample("time_input", "basic", { locale: "sw" });
  await expect(part(page, "example-start", "minute")).toHaveAccessibleName(
    "Dakika",
  );
});

test("typing moves along the parts and fills the value", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_input", "basic");
  await part(page, "example-end").click();
  await page.keyboard.type("1745");
  await expect(part(page, "example-end")).toHaveValue("17");
  await expect(part(page, "example-end", "minute")).toHaveValue("45");
  await expect(value(page, "example-end")).toHaveValue("17:45");
  // 3 cannot start another hour, so one digit completes it.
  await part(page, "example-end").click();
  await page.keyboard.type("3");
  await expect(part(page, "example-end", "minute")).toBeFocused();
  await expect(value(page, "example-end")).toHaveValue("03:45");
});

test("arrows, Home, End, Backspace and Delete", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_input", "basic");
  const hour = part(page, "example-start");
  const minute = part(page, "example-start", "minute");
  await hour.focus();
  await page.keyboard.press("ArrowUp");
  await expect(hour).toHaveValue("10");
  await page.keyboard.press("End");
  await expect(hour).toHaveValue("23");
  await page.keyboard.press("ArrowUp");
  await expect(hour).toHaveValue("00");
  await page.keyboard.press("ArrowRight");
  await expect(minute).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(minute).toHaveValue("29");
  await page.keyboard.press("Delete");
  await expect(minute).toHaveValue("");
  await expect(value(page, "example-start")).toHaveValue("");
  await page.keyboard.press("Backspace");
  await expect(hour).toBeFocused();
});

test("an unfinished time says so once the field is left", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_input", "basic");
  await part(page, "example-end").click();
  await page.keyboard.type("14");
  await expect(page.locator("#example-end-problem")).toBeHidden();
  await part(page, "example-start").focus();
  await expect(page.locator("#example-end-problem")).toHaveText(
    "Finish the time.",
  );
  await expect(part(page, "example-end")).toHaveAttribute(
    "aria-invalid",
    "true",
  );
});

test("12 hour clock: A and P, sent as 24 hours", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_input", "twelve_hour");
  await expect(part(page, "example-call")).toHaveValue("04");
  await expect(part(page, "example-call", "period")).toHaveValue("PM");
  await part(page, "example-call").click();
  await page.keyboard.type("1200a");
  await expect(value(page, "example-call")).toHaveValue("00:00");
  await part(page, "example-call", "period").focus();
  await page.keyboard.press("ArrowUp");
  await expect(value(page, "example-call")).toHaveValue("12:00");
});

test("the minute step and the bounds", async ({ page, gotoExample }) => {
  await gotoExample("time_input", "bounds");
  const minute = part(page, "example-visit", "minute");
  await part(page, "example-visit").click();
  await page.keyboard.type("0807");
  await part(page, "example-visit").focus();
  await expect(minute).toHaveValue("00");
  await page.keyboard.press("ArrowDown");
  await expect(value(page, "example-visit")).toHaveValue("");
  await expect(page.locator("#example-visit-problem")).toHaveText(
    "Choose 08:00 or later.",
  );
  await minute.focus();
  await page.keyboard.press("ArrowUp");
  await expect(minute).toHaveValue("15");
});

test("a pasted time fills the parts", async ({ page, gotoExample }) => {
  await gotoExample("time_input", "basic");
  await part(page, "example-end").focus();
  await page.evaluate(() => {
    const data = new DataTransfer();
    data.setData("text", "18:05");
    const event = new ClipboardEvent("paste", { bubbles: true });
    // Firefox ignores clipboardData in the ClipboardEvent init dict.
    Object.defineProperty(event, "clipboardData", { value: data });
    document.activeElement!.dispatchEvent(event);
  });
  await expect(value(page, "example-end")).toHaveValue("18:05");
});

test("the server owns the value; typed parts stay across patches", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
  pushCount,
}) => {
  await gotoExample("time_input", "server_value");
  await part(page, "example-time").click();
  await page.keyboard.type("0915");
  await expect(page.locator("#example-value")).toHaveText("09:15");
  await serverTickWhileOpen(page);
  await expect(part(page, "example-time", "minute")).toHaveValue("15");

  const before = await pushCount(page);
  await page.locator("#example-set").click();
  await expect(part(page, "example-time")).toHaveValue("14");
  await expect(part(page, "example-time", "minute")).toHaveValue("30");
  await page.waitForTimeout(300);
  expect(await pushCount(page)).toBe(before + 1);
  await page.locator("#example-clear").click();
  await expect(part(page, "example-time")).toHaveValue("");
});

test("form: errors, submit and a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("time_input", "form");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_at-error")).toBeVisible();
  await expect(part(page, "booking_at")).toHaveAttribute(
    "aria-invalid",
    "true",
  );
  await part(page, "booking_at").click();
  await page.keyboard.type("1030");
  await expect(page.locator("#booking_at-error")).toHaveCount(0);
  await reconnect(page);
  await expect(part(page, "booking_at")).toHaveValue("10");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#example-saved")).toContainText("10:30");
});

for (const width of [1280, 390]) {
  test(`the same room on both sides of every separator at ${width}`, async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width, height: 800 });
    await gotoExample("time_input", "basic");
    for (const filled of [false, true]) {
      if (filled) {
        await page.locator("#example-end").click();
        await page.keyboard.type("0930");
      }
      const found = await gaps(page, "example-end");
      expect(found).toHaveLength(1);
      for (const gap of found) {
        expect(Math.abs(gap.before - gap.after)).toBeLessThan(1.5);
        expect(Math.abs(gap.before - found[0].before)).toBeLessThan(1.5);
      }
    }
  });
}

for (const width of [1280, 390]) {
  test(`the same room on both sides of every separator at ${width} on a 12 hour clock`, async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width, height: 800 });
    await gotoExample("time_input", "twelve_hour");
    for (const filled of [false, true]) {
      if (filled) {
        await page.locator("#example-call").click();
        await page.keyboard.type("0445p");
      }
      const found = await gaps(page, "example-call");
      expect(found).toHaveLength(1);
      for (const gap of found) {
        expect(Math.abs(gap.before - gap.after)).toBeLessThan(1.5);
        expect(Math.abs(gap.before - found[0].before)).toBeLessThan(1.5);
      }
    }
  });
}

test("Save is stopped while the box holds half a time", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("time_input", "form");
  await watchSubmits(page, "booking[at]");
  await page.locator("#booking_at").click();
  await page.keyboard.type("10");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_at-problem")).toHaveText(
    "Finish the time.",
  );
  await expect(page.locator("#booking_at")).toBeFocused();
  expect(await submits(page)).toEqual([]);
  // Enter inside the box does not submit it either.
  await page.keyboard.press("Enter");
  expect(await submits(page)).toEqual([]);
});

test("an emptied box is submitted as empty", async ({ page, gotoExample }) => {
  await gotoExample("time_input", "form");
  await watchSubmits(page, "booking[at]");
  await page.locator("#booking_at").click();
  await page.keyboard.type("1030");
  await part(page, "booking_at", "minute").press("Delete");
  await part(page, "booking_at").press("Delete");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_at-error")).toBeVisible();
  expect(await submits(page)).toEqual([""]);
});
