// Phone input: +255 first, the number shown in groups and sent as E.164, the
// country list with search, an impossible length, a value the server sets,
// patches, a reconnect, and axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = ["basic", "countries", "form", "server_value"] as const;

const number = (page: Page, id: string) => page.locator(`#${id}`);
const value = (page: Page, id: string) => page.locator(`#${id}-value`);
const code = (page: Page, id: string) =>
  page.locator(`#${id}-root`).getByRole("button", { name: /^Country code/ });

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
    test(`phone_input/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("phone_input", example, { theme });
        await expect(
          page.locator("#example-root input[type=tel]").first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("the open list passes axe", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("phone_input", "basic", { theme });
      await code(page, "example-phone").click();
      await expect(page.getByRole("option", { name: /Kenya/ })).toBeVisible();
      await expect(page.locator("#example-phone-country-content")).toHaveCSS(
        "opacity",
        "1",
      );
      await axeCheck(page);
    });
  });
});

test("shown in groups, sent as E.164", async ({ page, gotoExample }) => {
  await gotoExample("phone_input", "basic");
  await expect(number(page, "example-phone")).toHaveValue("712 345 678");
  await expect(number(page, "example-phone")).toHaveAccessibleName(
    "Phone number",
  );
  await expect(code(page, "example-phone")).toHaveAccessibleName(
    /Country code \+255 Tanzania/,
  );
  await number(page, "example-other").pressSequentially("0754000111");
  await expect(number(page, "example-other")).toHaveValue("0754 000 111");
  await expect(value(page, "example-other")).toHaveValue("+255754000111");
});

test("a pasted international number picks its country", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("phone_input", "basic");
  await number(page, "example-other").fill("+254 712 000 111");
  await expect(number(page, "example-other")).toHaveValue("712 000 111");
  await expect(value(page, "example-other")).toHaveValue("+254712000111");
  await expect(code(page, "example-other")).toContainText("+254");
  await number(page, "example-other").fill("+999123456");
  await expect(value(page, "example-other")).toHaveValue("");
});

test("an impossible length is said plainly", async ({ page, gotoExample }) => {
  await gotoExample("phone_input", "basic");
  const other = number(page, "example-other");
  const problem = page.locator("#example-other-problem");
  await other.pressSequentially("71234");
  await expect(problem).toBeHidden();
  await other.press("Tab");
  await code(page, "example-phone").focus();
  await expect(problem).toHaveText("Numbers in Tanzania have 9 digits.");
  await expect(other).toHaveAttribute("aria-invalid", "true");
  await other.fill("7123456789");
  await expect(problem).toBeVisible();
  await other.fill("712345678");
  await expect(problem).toBeHidden();
});

test("search the countries with the keyboard", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("phone_input", "basic");
  await code(page, "example-phone").press("Enter");
  const search = page.getByRole("combobox", { name: "Search countries" });
  await expect(search).toBeFocused();
  await search.pressSequentially("kenya");
  await expect(page.getByRole("option")).toHaveCount(1);
  await search.press("Enter");
  await expect(search).toBeHidden();
  await expect(code(page, "example-phone")).toContainText("+254");
  await expect(value(page, "example-phone")).toHaveValue("+254712345678");
  await expect(number(page, "example-phone")).toBeFocused();
});

test("a short list, another first", async ({ page, gotoExample }) => {
  await gotoExample("phone_input", "countries");
  await expect(code(page, "example-mobile")).toContainText("+254");
  await code(page, "example-mobile").click();
  await expect(page.getByRole("option")).toHaveCount(4);
});

test("the server owns the value; typed text stays across patches", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("phone_input", "server_value");
  await number(page, "example-number").pressSequentially("754000111");
  await expect(page.locator("#example-value")).toHaveText("+255754000111");
  await serverTickWhileOpen(page);
  await expect(number(page, "example-number")).toHaveValue("754 000 111");
  await page.locator("#example-set").click();
  await expect(number(page, "example-number")).toHaveValue("712 000 111");
  await expect(code(page, "example-number")).toContainText("+254");
  await page.locator("#example-clear").click();
  await expect(number(page, "example-number")).toHaveValue("");
});

test("form: errors, submit and a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("phone_input", "form");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_phone-error")).toBeVisible();
  await number(page, "booking_phone").pressSequentially("712345678");
  await expect(page.locator("#booking_phone-error")).toHaveCount(0);
  await reconnect(page);
  await expect(number(page, "booking_phone")).toHaveValue("712 345 678");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#example-saved")).toContainText("+255712345678");
});

test("Save is stopped while the box holds half a number", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("phone_input", "form");
  await watchSubmits(page, "booking[phone]");
  await number(page, "booking_phone").pressSequentially("7123");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_phone-problem")).toHaveText(
    "Numbers in Tanzania have 9 digits.",
  );
  await expect(page.locator("#booking_phone")).toBeFocused();
  expect(await submits(page)).toEqual([]);
  // Enter inside the box does not submit it either.
  await page.keyboard.press("Enter");
  expect(await submits(page)).toEqual([]);
});

test("an emptied box is submitted as empty", async ({ page, gotoExample }) => {
  await gotoExample("phone_input", "form");
  await watchSubmits(page, "booking[phone]");
  await number(page, "booking_phone").pressSequentially("712345678");
  await number(page, "booking_phone").fill("");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#booking_phone-error")).toBeVisible();
  expect(await submits(page)).toEqual([""]);
});

test("a box with no digits stops Save", async ({ page, gotoExample }) => {
  await gotoExample("phone_input", "form");
  await watchSubmits(page, "booking[phone]");
  await number(page, "booking_phone").pressSequentially("+");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(number(page, "booking_phone")).toBeFocused();
  expect(await submits(page)).toEqual([]);
});

const WAYS = [
  ["0712 345 678", "+255712345678", "+255"],
  ["+255712345678", "+255712345678", "+255"],
  ["255 712 345 678", "+255712345678", "+255"],
  ["+254 712 345 678", "+254712345678", "+254"],
  ["+254 0712 345 678", "+254712345678", "+254"],
] as const;

for (const [text, e164, dial] of WAYS) {
  for (const way of ["typed", "pasted"]) {
    test(`${way} ${text} is sent as ${e164}`, async ({ page, gotoExample }) => {
      await gotoExample("phone_input", "basic");
      const other = number(page, "example-other");
      if (way === "typed") await other.pressSequentially(text);
      else await other.fill(text);
      await expect(value(page, "example-other")).toHaveValue(e164);
      await expect(code(page, "example-other")).toContainText(dial);
    });
  }
}

test("phone_input/looks passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("phone_input", "looks", { theme });
    await axeCheck(page);
  });
});
