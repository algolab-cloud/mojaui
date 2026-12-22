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
    document.activeElement!.dispatchEvent(
      new ClipboardEvent("paste", { clipboardData: data, bubbles: true }),
    );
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
