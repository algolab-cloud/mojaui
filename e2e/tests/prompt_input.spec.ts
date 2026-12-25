// Prompt input: the keys, who owns the text, and the button that sends and stops.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const open = async (page: Page, gotoExample: any, example: string) => {
  await gotoExample("prompt_input", example, { locale: "en" });
  return {
    field: page.locator("[data-slot=prompt-input] textarea").first(),
    button: page.locator("[data-slot=prompt-input] button[data-state]").first(),
  };
};

for (const example of ["demo", "files", "edit", "form", "states", "rtl"])
  test(`${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("prompt_input", example, {
        theme,
        locale: theme === "dark" ? "sw" : "en",
      });
      await axeCheck(page);
    });
  });

test("Enter sends and empties, Shift+Enter is a line, blank is not sent", async ({
  page,
  gotoExample,
}) => {
  const { field, button } = await open(page, gotoExample, "demo");
  await field.focus();
  await page.keyboard.press("Enter");
  await page.keyboard.type("   ");
  await page.keyboard.press("Enter");
  await expect(field).toHaveValue("   ");
  await expect(button).toHaveAttribute("data-state", "send");
  await field.fill("");
  await page.keyboard.type("one");
  await page.keyboard.press("Shift+Enter");
  await page.keyboard.type("two");
  await expect(field).toHaveValue("one\ntwo");
  await page.keyboard.press("Enter");
  await expect(field).toHaveValue("");
  await expect(field).toBeFocused();
  await expect(button).toHaveAttribute("data-state", "stop");
});

test("Enter that ends a composed word does not send", async ({
  page,
  gotoExample,
}) => {
  const { field, button } = await open(page, gotoExample, "demo");
  await field.fill("にほん");
  await field.evaluate((el) =>
    el.dispatchEvent(
      new KeyboardEvent("keydown", {
        key: "Enter",
        isComposing: true,
        bubbles: true,
        cancelable: true,
      }),
    ),
  );
  await page.waitForTimeout(150);
  await expect(field).toHaveValue("にほん");
  await expect(button).toHaveAttribute("data-state", "send");
});

test("while the answer comes: the same button stops, and the next text is kept", async ({
  page,
  gotoExample,
}) => {
  const { field, button } = await open(page, gotoExample, "demo");
  await field.fill("first");
  await button.focus();
  await page.keyboard.press("Enter");
  await expect(button).toHaveAttribute("data-state", "stop");
  await expect(button).toHaveAccessibleName("Stop");
  await field.fill("second");
  await field.press("Enter");
  await expect(field).toHaveValue("second");
  await button.focus();
  await page.keyboard.press("Enter");
  await expect(button).toHaveAttribute("data-state", "send");
  await expect(button).toBeFocused();
  await expect(field).toHaveValue("second");
});

test("the draft and the caret live through a lost connection, and nothing is sent without one", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  const { field, button } = await open(page, gotoExample, "demo");
  await field.fill("a draft");
  await field.evaluate((el: HTMLTextAreaElement) => el.setSelectionRange(2, 2));
  await page.evaluate(() => (window as any).liveSocket.disconnect());
  await field.press("Enter");
  await expect(field).toHaveValue("a draft");
  await reconnect(page);
  await expect(field).toHaveValue("a draft");
  await expect(button).toHaveAttribute("data-state", "send");
  expect(
    await field.evaluate((el: HTMLTextAreaElement) => el.selectionStart),
  ).toBe(2);
});

test("`value` puts a text in the field; typing over it is the person's", async ({
  page,
  gotoExample,
}) => {
  const { field } = await open(page, gotoExample, "edit");
  await page.getByRole("button", { name: "Change this message" }).click();
  await expect(field).toHaveValue("Order 20 bags of cement");
  await field.fill("Order 25 bags");
  await field.press("Enter");
  await expect(field).toHaveValue("");
});

test("the server counts while one types fast, and the text is not touched", async ({
  page,
  gotoExample,
}) => {
  const { field } = await open(page, gotoExample, "form");
  const text =
    "The quick brown fox jumps over the lazy dog, and then it goes home to sleep for a week.";
  await field.pressSequentially(text, { delay: 4 });
  await expect(field).toHaveValue(text);
  await expect(page.getByRole("status")).toContainText(
    `Too long by ${text.length - 80}`,
  );
  await expect(field).toHaveAttribute("aria-invalid", "true");
});

test("a file can be sent without a text", async ({ page, gotoExample }) => {
  const { button } = await open(page, gotoExample, "files");
  await page.locator("input[type=file]").setInputFiles({
    name: "note.txt",
    mimeType: "text/plain",
    buffer: Buffer.from("hello"),
  });
  await expect(page.getByText("note.txt").first()).toBeVisible();
  await button.click();
  await expect(page.getByText("Sent with note.txt.")).toBeVisible();
});

test("it grows with the text, up to a limit", async ({ page, gotoExample }) => {
  const { field } = await open(page, gotoExample, "demo");
  const height = async () => (await field.boundingBox())!.height;
  const before = await height();
  await field.fill("line\n".repeat(5));
  expect(await height()).toBeGreaterThan(before);
  await field.fill("line\n".repeat(60));
  expect(await height()).toBeLessThanOrEqual(192);
});
