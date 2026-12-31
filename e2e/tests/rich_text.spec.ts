// The text editor: what is typed reaches the server as a document, the tools, the lists after
// "/" and "@", pictures, and that a person with only the keys gets in and out.
import { test, expect, type Page } from "../fixtures/moja";

const text = (page: Page) =>
  page.locator("[data-rich-text][role=textbox]").first();
const value = (page: Page) =>
  page
    .locator("input[data-value]")
    .first()
    .evaluate((input: HTMLInputElement) =>
      input.value ? JSON.parse(input.value) : null,
    );
const types = async (page: Page) =>
  ((await value(page))?.content ?? []).map((node: any) => node.type);
const mod = process.platform === "darwin" ? "Meta" : "Control";

// An editor whose text is empty, with the cursor in it.
const empty = async (page: Page) => {
  await text(page).click();
  await page.keyboard.press(`${mod}+a`);
  await page.keyboard.press("Delete");
  // the first line may still be a heading
  await page.keyboard.press("Backspace");
};

test("saves what is written, and the page shows it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  await expect(text(page)).toHaveAccessibleName("Note for the team");
  await empty(page);
  await page.keyboard.type("# Monday");
  await page.keyboard.press("Enter");
  await page.keyboard.type("Bring the **keys** early");
  await expect(text(page).locator("h1")).toHaveText("Monday");
  await expect(text(page).locator("strong")).toHaveText("keys");
  await page.getByRole("button", { name: "Save" }).click();
  const saved = page.locator("[data-slot=rich-text-content]");
  await expect(saved.locator("h1")).toHaveText("Monday");
  await expect(saved.locator("strong")).toHaveText("keys");
  // the answer of the server moved nothing
  await expect(text(page).locator("strong")).toHaveText("keys");
});

test("an answer of the server never takes a letter away", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  await empty(page);
  const words = "The quick brown fox jumps over the lazy dog and runs home.";
  // slower than the debounce at some letters, so answers come while the next are typed
  for (const [i, word] of words.split(" ").entries()) {
    await page.keyboard.type((i ? " " : "") + word, { delay: 15 });
    if (i % 3 === 0) await page.waitForTimeout(320);
  }
  await page.waitForTimeout(600);
  await expect(text(page)).toHaveText(words);
  expect(JSON.stringify(await value(page))).toContain(words);
});

test("the tools show what is on, and work with the keys alone", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  await empty(page);
  await page.keyboard.type("word");
  await page.keyboard.press(`${mod}+a`);
  const bold = page.getByRole("button", { name: "Bold", exact: true });
  await expect(bold).toHaveAttribute("aria-pressed", "false");
  await bold.click();
  await expect(bold).toHaveAttribute("aria-pressed", "true");
  await expect(text(page)).toBeFocused();

  // one stop in the toolbar; the arrows move in it, Escape goes back to the text
  await page.keyboard.press("Alt+F10");
  const first = page.getByRole("button", { name: "Undo" });
  await expect(page.locator("[data-tools] [tabindex='0']")).toHaveCount(1);
  await expect(page.locator("[data-tools]")).toContainText("");
  await page.keyboard.press("Home");
  await expect(first).toBeFocused();
  await page.keyboard.press("End");
  await expect(
    page.getByRole("button", { name: "Align to the end" }),
  ).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(text(page).locator("p")).toHaveCSS("text-align", "right");
  await page.keyboard.press("Escape");
  await expect(text(page)).toBeFocused();
});

test("the style of the text follows the cursor and changes the line", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  const style = page.getByRole("combobox", { name: "Text style" });
  await text(page).locator("h2").click();
  await expect(style).toHaveValue("h2");
  await style.selectOption("h3");
  await expect(text(page).locator("h3")).toHaveText("Before we open");
  await expect(text(page)).toBeFocused();
});

test("a / opens the parts, which a person types at, moves in and leaves", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  await empty(page);
  await page.keyboard.type("/");
  const list = page.getByRole("listbox", { name: "Parts" });
  await expect(list).toBeVisible();
  await expect(list.getByRole("option").first()).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(text(page)).toHaveAttribute(
    "aria-activedescendant",
    /-slash-paragraph$/,
  );
  await page.keyboard.type("list");
  await expect(list.getByRole("option")).toHaveCount(3);
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(list).toBeHidden();
  await page.keyboard.type("first");
  await expect(text(page).locator("ol li")).toHaveText("first");
  expect(await types(page)).toEqual(["orderedList"]);

  // Escape closes the list and leaves the letters
  await page.keyboard.press("Enter");
  await page.keyboard.press("Enter");
  await page.keyboard.type("/he");
  await expect(list).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(list).toBeHidden();
  await page.keyboard.type("y");
  await expect(list).toBeHidden();
  await expect(text(page)).toContainText("/hey");
});

test("a link is asked for, checked, changed and taken away", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  await empty(page);
  await page.keyboard.type("our page");
  await page.keyboard.press(`${mod}+a`);
  await page.keyboard.press(`${mod}+k`);
  const address = page.getByRole("textbox", { name: "Address" });
  await expect(address).toBeFocused();
  await address.fill("javascript:alert(1)");
  await page.keyboard.press("Enter");
  await expect(page.getByRole("alert")).toHaveText("This is not an address.");
  await expect(address).toHaveAttribute("aria-invalid", "true");
  await address.fill("example.org/shop");
  await page.keyboard.press("Enter");
  await expect(address).toBeHidden();
  await expect(text(page).locator("a")).toHaveAttribute(
    "href",
    "https://example.org/shop",
  );
  await expect(text(page)).toBeFocused();
  await page.keyboard.press(`${mod}+k`);
  await expect(address).toHaveValue("https://example.org/shop");
  await page.getByRole("button", { name: "Remove" }).click();
  await expect(text(page).locator("a")).toHaveCount(0);
  await expect(text(page)).toHaveText("our page");
});

test("a table grows and goes, and Escape lets Tab leave it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  await empty(page);
  await page.getByRole("button", { name: "Table", exact: true }).click();
  const table = text(page).locator("table");
  await expect(table.locator("tr")).toHaveCount(3);
  await page.getByRole("button", { name: "Add a row" }).click();
  await expect(table.locator("tr")).toHaveCount(4);
  await page.getByRole("button", { name: "Delete the column" }).click();
  await expect(table.locator("tr").first().locator("th")).toHaveCount(2);

  await page.keyboard.press("Tab");
  await expect(text(page)).toBeFocused();
  await page.keyboard.press("Escape");
  await page.keyboard.press("Tab");
  await expect(text(page)).not.toBeFocused();

  await table.locator("th").first().click();
  await page.getByRole("button", { name: "Delete the table" }).click();
  await expect(table).toHaveCount(0);
  await expect(page.getByRole("button", { name: "Add a row" })).toBeHidden();
});

test("a comment has only its tools and its limit, and empties once sent", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "comment");
  await text(page).click();
  // no headings here: the sign stays a sign
  await page.keyboard.type("# Thanks");
  await expect(text(page).locator("p")).toHaveText("# Thanks");
  const count = page.locator("[data-count]");
  await expect(count).toHaveText("8 / 200");
  await page.keyboard.insertText("x".repeat(180));
  await expect(count).toHaveAttribute("data-near", "");
  await page.keyboard.insertText("y".repeat(20));
  await expect(count).not.toHaveText(/20[1-9]/);
  await page.getByRole("button", { name: "Send" }).click();
  await expect(page.locator("#rich_text-comment-list li, ul li")).toHaveCount(
    2,
  );
  await expect(count).toHaveText("0 / 200");
  await expect(text(page).locator("p")).toHaveText("");
  expect(await value(page)).toBeNull();
});

test("@ asks the server for people, and it learns who was chosen", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "mentions");
  await text(page).click();
  await page.keyboard.type("Hello @");
  const list = page.getByRole("listbox", { name: "People" });
  await expect(list.getByRole("option")).toHaveCount(5);
  await page.keyboard.type("had");
  await expect(list.getByRole("option")).toHaveCount(1);
  await expect(list.getByRole("option")).toContainText("Hadija Rajabu");
  await page.keyboard.press("Enter");
  await expect(text(page).locator("[data-mention=hadija]")).toHaveText(
    "@Hadija Rajabu",
  );
  await expect(page.getByText("Will be told: Hadija Rajabu")).toBeVisible();
  await expect(list).toBeHidden();
});

test("the tools float over what is selected", async ({ page, gotoExample }) => {
  await gotoExample("rich_text", "floating");
  const tools = page.getByRole("toolbar");
  await expect(tools).toBeHidden();
  await text(page)
    .locator("p")
    .dblclick({ position: { x: 40, y: 10 } });
  await expect(tools).toBeVisible();
  const [bar, line] = await Promise.all([
    tools.boundingBox(),
    text(page).locator("p").boundingBox(),
  ]);
  expect(bar!.y + bar!.height).toBeLessThanOrEqual(line!.y + 4);
  await page.getByRole("button", { name: "Italic" }).click();
  await expect(text(page).locator("em")).toHaveCount(1);
  await expect(tools).toBeVisible();
  await page.keyboard.press("ArrowRight");
  await expect(tools).toBeHidden();
});

test("a chosen and a pasted picture are uploaded and stand in the text", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "pictures");
  await text(page).click();
  await page.keyboard.type("See:");
  const png = Buffer.from(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
    "base64",
  );
  await page.getByRole("button", { name: "Picture" }).click();
  await page
    .locator("input[type=file]")
    .setInputFiles({ name: "shop.png", mimeType: "image/png", buffer: png });
  const pictures = text(page).locator("img:not(.ProseMirror-separator)");
  await expect(pictures).toHaveCount(1);
  await expect(pictures).toHaveAttribute("alt", "shop.png");
  await expect
    .poll(() => pictures.evaluate((img: HTMLImageElement) => img.naturalWidth))
    .toBeGreaterThan(0);

  await text(page).evaluate(
    (el, bytes) => {
      const data = new DataTransfer();
      data.items.add(
        new File([new Uint8Array(bytes)], "stall.png", { type: "image/png" }),
      );
      const paste = new ClipboardEvent("paste", {
        bubbles: true,
        cancelable: true,
      });
      // Firefox gives a made event an empty clipboard of its own
      Object.defineProperty(paste, "clipboardData", { value: data });
      el.dispatchEvent(paste);
    },
    [...png],
  );
  await expect(pictures).toHaveCount(2);
});

test("pasted HTML brings no script, no style and no part that is not allowed", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "comment");
  await text(page).click();
  await text(page).evaluate((el) => {
    const data = new DataTransfer();
    data.setData(
      "text/html",
      `<h1 style="color:red" onclick="x()">Big</h1><p><b>bold</b> <a href="javascript:alert(1)">bad</a></p><img src=x onerror="window.bad=1"><script>window.bad=1</script>`,
    );
    const paste = new ClipboardEvent("paste", {
      bubbles: true,
      cancelable: true,
    });
    // Firefox gives a made event an empty clipboard of its own
    Object.defineProperty(paste, "clipboardData", { value: data });
    el.dispatchEvent(paste);
  });
  await expect(text(page).locator("strong")).toHaveText("bold");
  await expect(text(page).locator("h1, a, img, script, [style]")).toHaveCount(
    0,
  );
  expect(await page.evaluate(() => (window as any).bad)).toBeUndefined();
});

test("a page without an editor does not download it", async ({
  page,
  gotoExample,
}) => {
  const got: string[] = [];
  page.on("request", (r) => /rich_text/.test(r.url()) && got.push(r.url()));
  await gotoExample("rich_text", "show");
  await expect(
    page.locator("[data-slot=rich-text-content] table"),
  ).toBeVisible();
  expect(got.filter((url) => url.endsWith(".js"))).toEqual([]);
});

for (const example of [
  "basic",
  "mentions",
  "floating",
  "pictures",
  "comment",
  "looks",
  "show",
])
  test(`axe: ${example}`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("rich_text", example, { theme });
      if (example !== "show") await expect(text(page)).toBeVisible();
      await axeCheck(page);
    });
  });

test("a phone in Kiswahili: nothing runs off the screen", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await gotoExample("rich_text", "basic", { locale: "sw" });
  await empty(page);
  await page.keyboard.type("/");
  await expect(page.getByRole("listbox", { name: "Sehemu" })).toBeVisible();
  await axeCheck(page);
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(390);
});

test("the box of a task stands on the line of its text", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("rich_text", "basic");
  const task = text(page).locator("li[data-checked]").first();
  const [box, line] = await Promise.all([
    task.locator("input").boundingBox(),
    task.locator("p").boundingBox(),
  ]);
  const middle = (b: typeof box) => b!.y + b!.height / 2;
  expect(Math.abs(middle(box) - middle(line))).toBeLessThanOrEqual(1);
});
