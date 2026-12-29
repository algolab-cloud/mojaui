// Tags input, class B: Enter, comma, a pasted list, click and Backspace, the
// limit, duplicates, suggestions, the list the form sends, patches, a
// reconnect, and axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "limit",
  "suggestions",
  "form",
  "server_value",
] as const;

const field = (page: Page, id: string) => page.locator(`#${id}`);
const tags = (page: Page, id: string) =>
  page.locator(`#${id}-list [data-tag-text]`);
const status = (page: Page, id: string) => page.locator(`#${id}-status`);
const remove = (page: Page, id: string, tag: string) =>
  page
    .locator(`#${id}-root`)
    .getByRole("button", { name: `Remove ${tag}`, exact: true });

async function add(page: Page, id: string, ...words: string[]) {
  for (const word of words) {
    await field(page, id).fill(word);
    await field(page, id).press("Enter");
  }
}

async function paste(page: Page, id: string, text: string) {
  await field(page, id).evaluate((el, value) => {
    const data = new DataTransfer();
    data.setData("text", value);
    const event = new ClipboardEvent("paste", {
      bubbles: true,
      cancelable: true,
    });
    // Firefox ignores clipboardData in the ClipboardEvent init dict.
    Object.defineProperty(event, "clipboardData", { value: data });
    el.dispatchEvent(event);
  }, text);
}

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`tags_input/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("tags_input", example, { theme });
        await expect(page.locator("#example-root input").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("added tags, a refusal and an error pass axe", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("tags_input", "form", { theme });
      await add(page, "post_tags", "Water", "water");
      await expect(status(page, "post_tags")).toContainText("already");
      await axeCheck(page);
    });
  });
});

test.describe("adding and removing", () => {
  test("Enter and a comma add, and the field empties", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "limit");
    await add(page, "example-days", "Monday");
    await field(page, "example-days").pressSequentially("Friday,");
    await expect(tags(page, "example-days")).toHaveText(["Monday", "Friday"]);
    await expect(field(page, "example-days")).toHaveValue("");
    await expect(status(page, "example-days")).toHaveText("Friday added");
  });

  test("leaving the field adds what is typed", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "limit");
    await field(page, "example-days").fill("Monday");
    await field(page, "example-days").blur();
    await expect(tags(page, "example-days")).toHaveText(["Monday"]);
  });

  test("a pasted list is split, and stops at the limit", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "limit");
    await field(page, "example-days").focus();
    await paste(page, "example-days", "Monday, Tuesday\nmonday;Friday\tSunday");
    await expect(tags(page, "example-days")).toHaveText([
      "Monday",
      "Tuesday",
      "Friday",
    ]);
    await expect(status(page, "example-days")).toHaveText(
      "No more than 3 tags",
    );
    await expect(field(page, "example-days")).toHaveValue("Sunday");
  });

  test("a word already there is refused, in any letter case", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "basic");
    await add(page, "example-topics", "water");
    await expect(tags(page, "example-topics")).toHaveText(["Water", "Roads"]);
    await expect(status(page, "example-topics")).toHaveText(
      "Water is already added",
    );
    await expect(status(page, "example-topics")).toBeVisible();
  });

  test("Backspace in the empty field removes the last one", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "basic");
    await field(page, "example-topics").focus();
    await page.keyboard.press("Backspace");
    await expect(tags(page, "example-topics")).toHaveText(["Water"]);
  });

  test("a click removes one, and so do the keys on its button", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "basic");
    await add(page, "example-topics", "Health", "Power");
    await remove(page, "example-topics", "Roads").click();
    await expect(tags(page, "example-topics")).toHaveText([
      "Water",
      "Health",
      "Power",
    ]);
    await remove(page, "example-topics", "Water").focus();
    await page.keyboard.press("Delete");
    await expect(remove(page, "example-topics", "Health")).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(tags(page, "example-topics")).toHaveText(["Power"]);
    await expect(remove(page, "example-topics", "Power")).toBeFocused();
    await page.keyboard.press("Space");
    await expect(field(page, "example-topics")).toBeFocused();
    await expect(tags(page, "example-topics")).toHaveCount(0);
  });

  test("a disabled one cannot be changed", async ({ page, gotoExample }) => {
    await gotoExample("tags_input", "basic");
    await expect(field(page, "example-off")).toBeDisabled();
    await expect(remove(page, "example-off", "Schools")).toBeDisabled();
  });

  test("Kiswahili names and messages", async ({ page, gotoExample }) => {
    await gotoExample("tags_input", "basic", { locale: "sw" });
    await expect(
      page.getByRole("button", { name: "Ondoa Maji" }),
    ).toBeVisible();
    await add(page, "example-topics", "Umeme");
    await expect(
      page.getByRole("button", { name: "Ondoa Umeme" }),
    ).toBeVisible();
    await expect(status(page, "example-topics")).toHaveText("Umeme imeongezwa");
  });
});

test.describe("suggestions", () => {
  test("a press adds one and hides it; typing asks the server", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "suggestions");
    await page.getByRole("button", { name: "Add Rice" }).click();
    await expect(tags(page, "example-crops")).toHaveText(["Rice"]);
    await expect(page.getByRole("button", { name: "Add Rice" })).toBeHidden();
    await field(page, "example-crops").pressSequentially("ca");
    await expect(page.locator("[data-suggestion]")).toHaveText(["Cassava"]);
    await remove(page, "example-crops", "Rice").click();
    await expect(tags(page, "example-crops")).toHaveCount(0);
  });
});

test.describe("the form and the server", () => {
  test("the server receives an ordinary list", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "server_value");
    const value = page.locator("#example-value");
    await add(page, "example-topics", "one", "two");
    await expect(value).toHaveText("one, two");
    await remove(page, "example-topics", "one").click();
    await expect(value).toHaveText("two");
    await remove(page, "example-topics", "two").click();
    await expect(value).toHaveText("");
  });

  test("a list the server sets is drawn, and sends nothing back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("tags_input", "server_value");
    await page.locator("#example-set").click();
    await expect(tags(page, "example-topics")).toHaveText(["A", "B"]);
    const pushes = await pushCount(page);
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(pushes);
    await expect(page.locator("#example-changes")).toHaveText("0");
    await page.locator("#example-clear").click();
    await expect(tags(page, "example-topics")).toHaveCount(0);
  });

  test("tags stay across patches and a reconnect", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("tags_input", "server_value");
    await add(page, "example-topics", "one", "two");
    await serverTickWhileOpen(page);
    await expect(tags(page, "example-topics")).toHaveText(["one", "two"]);
    await reconnect(page);
    await expect(tags(page, "example-topics")).toHaveText(["one", "two"]);
    await expect(page.locator("#example-value")).toHaveText("one, two");
  });

  test("an empty list shows the error, and a submit saves the list", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tags_input", "form");
    await add(page, "post_tags", "Water");
    await remove(page, "post_tags", "Water").click();
    await expect(page.locator("#post_tags-error")).toBeVisible();
    await expect(field(page, "post_tags")).toHaveAttribute(
      "aria-invalid",
      "true",
    );
    await add(page, "post_tags", "Water", "Roads");
    await expect(page.locator("#post_tags-error")).toHaveCount(0);
    // Enter in the empty field submits.
    await field(page, "post_tags").press("Enter");
    await expect(page.locator("#example-saved")).toContainText("Water, Roads");
  });
});

test("tags_input/looks passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("tags_input", "looks", { theme });
    await axeCheck(page);
  });
});

test("tags move into place when asked, and not when movement is off", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("tags_input", "looks");
  await page.evaluate(() => {
    const real = Element.prototype.animate;
    (window as any).moves = 0;
    Element.prototype.animate = function (...args) {
      if (this.matches('[data-slot="tags-input-tag"]')) (window as any).moves++;
      return real.apply(this, args);
    };
  });
  const moves = () => page.evaluate(() => (window as any).moves);
  await add(page, "example-filled", "Health");
  await expect(tags(page, "example-filled")).toHaveText([
    "Water",
    "Roads",
    "Schools",
    "Health",
  ]);
  expect(await moves()).toBe(1);
  await remove(page, "example-filled", "Water").click();
  await expect(tags(page, "example-filled")).toHaveCount(3);
  expect(await moves()).toBeGreaterThan(1);
  const before = await moves();
  await page.addStyleTag({ content: "html:root { --motion: 0 }" });
  await add(page, "example-filled", "Parks");
  await expect(tags(page, "example-filled")).toHaveCount(4);
  expect(await moves()).toBe(before);
});

test("a second row does not move the first", async ({ page, gotoExample }) => {
  await gotoExample("tags_input", "looks");
  const first = tags(page, "example-filled").first();
  const box = page.locator('#example-filled-root [data-slot="tags-input-box"]');
  const top = (await first.boundingBox())!.y;
  const height = (await box.boundingBox())!.height;
  expect(height).toBe(36);
  await add(page, "example-filled", "Health", "Parks", "Markets", "Transport");
  expect((await box.boundingBox())!.height).toBeGreaterThan(height);
  expect((await first.boundingBox())!.y).toBe(top);
});
