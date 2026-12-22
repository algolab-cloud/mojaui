// Date input: day, month and year typed by parts, a date that does not exist,
// min and max, the calendar beside it, the value reaching the form, a value
// the server sets, patches, a reconnect, and axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "calendar",
  "bounds",
  "form",
  "server_value",
] as const;

const part = (page: Page, id: string, name = "day") =>
  page.locator(name === "day" ? `#${id}` : `#${id}-${name}`);
const value = (page: Page, id: string) => page.locator(`#${id}-value`);
const opener = (page: Page, id: string) =>
  page.locator(`#${id}-root`).getByRole("button", { name: "Choose a date" });
const day = (page: Page, iso: string) =>
  page.locator(`ui-calendar-day[value="${iso}"]`);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`date_input/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("date_input", example, { theme });
        await expect(page.locator("#example-root input").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("the open calendar passes axe", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("date_input", "calendar", { theme });
      await opener(page, "example-travel").click();
      await expect(page.locator("ui-calendar-day").first()).toBeVisible();
      await expect(page.locator("ui-popover-content")).toHaveCSS(
        "opacity",
        "1",
      );
      await axeCheck(page);
    });
  });
});

test("day first, month and year, typed in one run", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_input", "basic");
  await expect(
    page.getByRole("group", { name: "Date of issue" }),
  ).toBeVisible();
  await part(page, "example-issued").click();
  await page.keyboard.type("5/3/2024");
  await expect(part(page, "example-issued")).toHaveValue("05");
  await expect(part(page, "example-issued", "month")).toHaveValue("03");
  await expect(value(page, "example-issued")).toHaveValue("2024-03-05");
});

test("a date that does not exist is named, and not sent", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_input", "basic");
  await part(page, "example-issued").click();
  await page.keyboard.type("31022025");
  await expect(value(page, "example-issued")).toHaveValue("");
  await expect(page.locator("#example-issued-problem")).toHaveText(
    "That date does not exist.",
  );
  await part(page, "example-issued", "month").focus();
  await page.keyboard.press("ArrowUp");
  await expect(value(page, "example-issued")).toHaveValue("2025-03-31");
  await expect(page.locator("#example-issued-problem")).toBeHidden();
});

test("outside min and max", async ({ page, gotoExample }) => {
  await gotoExample("date_input", "bounds");
  await part(page, "example-delivery").click();
  await page.keyboard.type("01012027");
  await expect(page.locator("#example-delivery-problem")).toHaveText(
    "Choose 04/01/2027 or later.",
  );
  await expect(value(page, "example-delivery")).toHaveValue("");
});

test("a pasted ISO date fills the parts", async ({ page, gotoExample }) => {
  await gotoExample("date_input", "basic");
  await part(page, "example-issued").focus();
  await page.evaluate(() => {
    const data = new DataTransfer();
    data.setData("text", "2025-11-30");
    document.activeElement!.dispatchEvent(
      new ClipboardEvent("paste", { clipboardData: data, bubbles: true }),
    );
  });
  await expect(value(page, "example-issued")).toHaveValue("2025-11-30");
  await expect(part(page, "example-issued")).toHaveValue("30");
});

test("the calendar beside it: keys choose, the parts follow", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_input", "calendar");
  await opener(page, "example-travel").press("Enter");
  await expect(day(page, "2026-12-22")).toBeFocused();
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Enter");
  await expect(value(page, "example-travel")).toHaveValue("2026-12-23");
  await expect(part(page, "example-travel")).toHaveValue("23");
  await expect(day(page, "2026-12-23")).toBeHidden();
  await expect(opener(page, "example-travel")).toBeFocused();
  // What is typed shows when it opens again.
  await part(page, "example-travel").click();
  await page.keyboard.type("10");
  await opener(page, "example-travel").click();
  await expect(day(page, "2026-12-10")).toHaveAttribute("data-selected", "");
  await page.keyboard.press("Escape");
  await expect(day(page, "2026-12-10")).toBeHidden();
});

test("the server owns the value; typed parts stay across patches", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("date_input", "server_value");
  await part(page, "example-date").click();
  await page.keyboard.type("01022027");
  await expect(page.locator("#example-value")).toHaveText("2027-02-01");
  await serverTickWhileOpen(page);
  await expect(part(page, "example-date", "year")).toHaveValue("2027");
  await page.locator("#example-set").click();
  await expect(part(page, "example-date")).toHaveValue("15");
  await page.locator("#example-clear").click();
  await expect(part(page, "example-date")).toHaveValue("");
});

test("form: errors, submit and a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("date_input", "form");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_on-error")).toBeVisible();
  await part(page, "booking_on").click();
  await page.keyboard.type("07012027");
  await expect(page.locator("#booking_on-error")).toHaveCount(0);
  await reconnect(page);
  await expect(part(page, "booking_on", "year")).toHaveValue("2027");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#example-saved")).toContainText("2027-01-07");
});
