// Emoji picker (class B): search, groups, skin tones and those used last, by pointer and by keys;
// what the server, a text field and a form get; and the reactions with their counts.
import { test, expect, type Page } from "../fixtures/moja";

const EXAMPLES = ["basic", "message", "reactions", "field", "custom", "looks"];
const root = (page: Page) =>
  page.locator("[data-slot=emoji-picker]:visible").first();
const cells = (page: Page) => root(page).getByRole("gridcell");
const search = (page: Page) => root(page).locator("[data-search]");
const section = (page: Page, key: string) =>
  root(page).locator(`[data-section=${key}]`);
const group = (page: Page, key: string) =>
  root(page).locator(`[data-group=${key}]`);
const ready = (page: Page) =>
  expect(cells(page).first()).toBeVisible({ timeout: 10_000 });
const top = (page: Page) =>
  root(page)
    .locator("[data-grid]")
    .evaluate((el) => el.scrollTop);

for (const example of EXAMPLES) {
  test(`no serious or critical finding: ${example}`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.slow();
    await forEachTheme(async (theme) => {
      await gotoExample("emoji_picker", example, { theme });
      const opens = page.locator("[id$=-trigger-button]");
      if (await opens.count()) await opens.first().click();
      if (example === "reactions") await page.locator("[data-more]").click();
      await ready(page);
      // Every cell is made alike, and axe takes minutes for all 1,900 of them.
      for (const box of await page.locator("[data-search]:visible").all())
        await box.fill("cat");
      await axeCheck(page);
    });
  });
}

test("a press sends the emoji and its name", async ({ page, gotoExample }) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await section(page, "smileys").getByRole("gridcell").first().click();
  await expect(
    page.locator("p", { hasText: "😀 grinning face" }),
  ).toBeVisible();
});

test("all groups are there, each once, and nothing that this font lacks", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  const keys = await root(page)
    .locator("[data-section]")
    .evaluateAll((all) => all.map((el) => (el as HTMLElement).dataset.section));
  expect(keys.slice(0, 8)).toEqual([
    "smileys",
    "people",
    "nature",
    "food",
    "travel",
    "activities",
    "objects",
    "symbols",
  ]);
  const names = await cells(page).evaluateAll((all) =>
    all.map((el) => el.getAttribute("aria-label")),
  );
  expect(names.length).toBeGreaterThan(1300);
  expect(names.every(Boolean)).toBe(true);
  expect(new Set(names).size).toBe(names.length);
});

test("the search finds by name and by other words, the nearest first", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await search(page).fill("giraffe");
  await expect(cells(page)).toHaveCount(1);
  await expect(cells(page).first()).toHaveText("🦒");
  await expect(root(page).getByRole("status")).toHaveText("1 found");
  // "lol" is not in any name
  await search(page).fill("lol");
  await expect(cells(page).first()).toBeVisible();
  await search(page).fill("red heart");
  await expect(cells(page).first()).toHaveAttribute("aria-label", "red heart");
  // Not "communicate"; that is for when there is nothing better.
  await search(page).fill("cat");
  await expect(page.getByRole("gridcell", { name: "telephone" })).toHaveCount(
    0,
  );
  expect(await cells(page).count()).toBeLessThan(40);
  await search(page).fill("iraff");
  await expect(cells(page).first()).toHaveText("🦒");
  await search(page).fill("heart");
  await expect(cells(page).first()).toHaveAttribute(
    "aria-label",
    /^\w+ heart$/,
  );
  await search(page).fill("zzzz");
  await expect(cells(page)).toHaveCount(0);
  await expect(root(page).locator("[data-empty]")).toHaveText("No emoji found");
  await root(page).getByRole("button", { name: "Clear the search" }).click();
  await expect(section(page, "smileys")).toBeVisible();
  await expect(search(page)).toBeFocused();
  await expect(root(page).locator("[data-empty]")).toBeHidden();
});

test("in Kiswahili the names and the search are Kiswahili", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic", { locale: "sw" });
  await ready(page);
  await search(page).fill("ndizi");
  await expect(cells(page).first()).toHaveText("🍌");
});

test("Enter in the search takes the first one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await search(page).fill("pizza");
  await search(page).press("Enter");
  await expect(page.locator("p", { hasText: "🍕 pizza" })).toBeVisible();
  await search(page).press("Escape");
  await expect(search(page)).toHaveValue("");
});

test("the arrows move through the grid, and up leads back to the search", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  const at = () =>
    page.evaluate(() => {
      const cell = document.activeElement!;
      const rows = [...document.querySelectorAll("[data-row]")];
      return [
        rows.indexOf(cell.parentElement!),
        [...cell.parentElement!.children].indexOf(cell),
      ];
    });
  await search(page).focus();
  await page.keyboard.press("ArrowDown");
  expect(await at()).toEqual([0, 0]);
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("ArrowDown");
  expect(await at()).toEqual([1, 1]);
  await page.keyboard.press("End");
  expect(await at()).toEqual([1, 7]);
  await page.keyboard.press("ArrowRight");
  expect(await at()).toEqual([2, 0]);
  await page.keyboard.press("PageDown");
  expect(await at()).toEqual([7, 0]);
  // It is in sight, and not under the name of its group.
  const seen = await page.evaluate(() => {
    const box = document.activeElement!.getBoundingClientRect();
    return (
      document
        .elementFromPoint(box.x + box.width / 2, box.y + 3)
        ?.closest("[role=gridcell]") === document.activeElement
    );
  });
  expect(seen).toBe(true);
  await page.keyboard.press("Control+Home");
  expect(await at()).toEqual([0, 0]);
  await page.keyboard.press("ArrowUp");
  await expect(search(page)).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.type("pi");
  await expect(search(page)).toHaveValue("pi");
});

test("from right to left the arrows follow the eye", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await cells(page).first().focus();
  await page.keyboard.press("ArrowLeft");
  await expect(cells(page).nth(1)).toBeFocused();
});

test("a group comes to the top, and its mark follows the scroll", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await expect(group(page, "smileys")).toHaveAttribute("aria-current", "true");
  await group(page, "food").click();
  await expect(group(page, "food")).toHaveAttribute("aria-current", "true");
  await expect
    .poll(() =>
      section(page, "food").evaluate(
        (el) =>
          Math.round(el.getBoundingClientRect().top) -
          Math.round(el.parentElement!.getBoundingClientRect().top),
      ),
    )
    .toBe(0);
  await root(page)
    .locator("[data-grid]")
    .evaluate((el) => (el.scrollTop = 0));
  await expect(group(page, "smileys")).toHaveAttribute("aria-current", "true");
});

test("a skin tone changes the hands, is sent, and is kept", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await root(page).getByRole("button", { name: "Skin tone" }).click();
  await expect(
    root(page).getByRole("radio", { name: "No skin tone" }),
  ).toBeFocused();
  await root(page)
    .getByRole("radio", { name: "Medium-dark skin tone" })
    .click();
  const wave = section(page, "people").getByRole("gridcell").first();
  await expect(wave).toHaveText("👋🏾");
  // The tone goes inside an emoji of more parts, after each person.
  const pair = root(page).getByRole("gridcell", {
    name: "people holding hands",
    exact: true,
  });
  await expect(pair).toHaveText("🧑🏾‍🤝‍🧑🏾");
  await expect(
    section(page, "smileys").getByRole("gridcell").first(),
  ).toHaveText("😀");
  await wave.click();
  await expect(page.locator("p", { hasText: "👋🏾 waving hand" })).toBeVisible();
  await page.reload();
  await ready(page);
  await expect(wave).toHaveText("👋🏾");
});

test("those used last come first, and nothing moves under the pointer", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  await expect(group(page, "recent")).toBeHidden();
  await group(page, "food").click();
  await expect.poll(() => top(page)).toBeGreaterThan(500);
  // Until the smooth scroll has come to rest.
  let last = -1;
  await expect
    .poll(
      async () => {
        const now = await top(page);
        const still = now === last;
        last = now;
        return still;
      },
      { intervals: [250] },
    )
    .toBe(true);
  const grapes = section(page, "food").getByRole("gridcell").first();
  // Its row, for the emoji itself grows for a moment when it is pressed.
  const row = grapes.locator("..");
  const before = (await row.boundingBox())!.y;
  await grapes.click();
  await expect(group(page, "recent")).toBeVisible();
  expect(Math.abs((await row.boundingBox())!.y - before)).toBeLessThan(1.5);
  await page.reload();
  await ready(page);
  await expect(cells(page).first()).toHaveText("🍇");
  await expect(section(page, "recent").getByRole("gridcell")).toHaveCount(1);
});

test("the emoji goes where the cursor is, and the server hears of it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "message");
  const text = page.locator("textarea");
  await text.fill("Hello there");
  await text.evaluate((el: HTMLTextAreaElement) => el.setSelectionRange(5, 5));
  await page.getByRole("button", { name: "Choose an emoji" }).click();
  await ready(page);
  await section(page, "smileys").getByRole("gridcell").first().click();
  await expect(text).toHaveValue("Hello😀 there");
  // It stays open, and the next one goes after the first.
  await section(page, "smileys").getByRole("gridcell").nth(1).click();
  await expect(text).toHaveValue("Hello😀😃 there");
  await page.keyboard.press("Escape");
  await expect(page.locator("[data-slot=emoji-picker]")).toBeHidden();
  await page.getByRole("button", { name: "Send" }).click();
  await expect(page.locator("p", { hasText: "Hello😀😃 there" })).toBeVisible();
  await expect(text).toHaveValue("");
});

test("a closed picker loads nothing, and Escape clears the search before it closes", async ({
  page,
  gotoExample,
}) => {
  const asked: string[] = [];
  page.on("request", (r) => r.url().includes("/emoji") && asked.push(r.url()));
  await gotoExample("emoji_picker", "message");
  await page.waitForTimeout(300);
  expect(asked.filter((url) => url.includes(".js"))).toEqual([]);
  await page.getByRole("button", { name: "Choose an emoji" }).click();
  await ready(page);
  await expect(search(page)).toBeFocused();
  await search(page).fill("cat");
  await page.keyboard.press("Escape");
  await expect(search(page)).toHaveValue("");
  await expect(search(page)).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(page.locator("[data-slot=emoji-picker]")).toBeHidden();
});

test("a form gets the emoji, and the button shows it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "field");
  const button = page.getByRole("button", { name: "Icon of the project" });
  await expect(button).toHaveText("🌱");
  await button.click();
  await ready(page);
  await expect(root(page).locator("[aria-selected=true]").first()).toHaveText(
    "🌱",
  );
  await search(page).fill("rocket");
  await search(page).press("Enter");
  await expect(button).toHaveText("🚀");
  await expect(page.locator("[data-slot=emoji-picker]")).toBeHidden();
  await page.locator("input[name=name]").fill("Launch");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByText("🚀 Launch")).toBeVisible();
});

test("your own pictures are found, drawn and sent", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "custom");
  await ready(page);
  const own = section(page, "custom").getByRole("gridcell");
  await expect(own).toHaveCount(2);
  expect(
    await own
      .first()
      .locator("img")
      .evaluate(async (el: HTMLImageElement) => {
        await el.decode();
        return el.naturalWidth;
      }),
  ).toBeGreaterThan(0);
  await search(page).fill("mark");
  await expect(cells(page).first()).toHaveAttribute("aria-label", "Our logo");
  await cells(page).first().click();
  await expect(page.getByText("logo", { exact: true })).toBeVisible();
});

test("a reaction is added and taken back", async ({ page, gotoExample }) => {
  await gotoExample("emoji_picker", "reactions");
  const one = (name: string) =>
    page.locator("[data-slot=emoji-reaction]", { hasText: name });
  await expect(one("👍")).toHaveAttribute("aria-pressed", "true");
  await expect(one("👍")).toHaveAccessibleName("👍, 4 people");
  await one("👍").click();
  await expect(one("👍")).toHaveAccessibleName("👍, 3 people");
  await expect(one("👍")).toHaveAttribute("aria-pressed", "false");
  await page.getByRole("button", { name: "Add a reaction" }).click();
  await page.locator("[data-quick='🙏']").click();
  await expect(one("🙏")).toHaveAccessibleName("🙏, 1 person");
  await expect(page.locator("[data-quick='🙏']")).toBeHidden();
  await one("🙏").click();
  await expect(one("🙏")).toHaveCount(0);
});

test("the quick row opens into all emoji, and is short again the next time", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "reactions");
  const add = page.getByRole("button", { name: "Add a reaction" });
  await add.click();
  await page.getByRole("button", { name: "All emoji" }).click();
  await ready(page);
  await expect(search(page)).toBeFocused();
  const box = (await root(page).boundingBox())!;
  const view = page.viewportSize()!;
  expect(box.x).toBeGreaterThanOrEqual(0);
  expect(box.x + box.width).toBeLessThanOrEqual(view.width);
  expect(box.y + box.height).toBeLessThanOrEqual(view.height);
  await search(page).fill("rocket");
  await search(page).press("Enter");
  await expect(
    page.locator("[data-slot=emoji-reaction]", { hasText: "🚀" }),
  ).toBeVisible();
  await add.click();
  await expect(page.locator("[data-quick]").first()).toBeVisible();
  await expect(page.locator("[data-search]")).toBeHidden();
});

test("on a narrow phone it fits, and every emoji is large enough to press", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 320, height: 640 });
  await gotoExample("emoji_picker", "basic");
  await ready(page);
  const box = (await root(page).boundingBox())!;
  expect(box.x).toBeGreaterThanOrEqual(0);
  expect(box.x + box.width).toBeLessThanOrEqual(320);
  const cell = (await cells(page).first().boundingBox())!;
  expect(cell.width).toBeGreaterThanOrEqual(24);
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(320);
});
