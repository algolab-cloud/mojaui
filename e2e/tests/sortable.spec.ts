// Sortable (class B): the pointer, a finger and the keys move an item, one event is
// sent, a patch in the middle of it changes nothing in the hand, and a refused change
// goes back.
import { test, expect, type Page, type Locator, still } from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "grid",
  "nested",
  "looks",
  "whole_item",
  "refused",
  "live",
  "rtl",
];
const item = (page: Page, id: string) => page.locator(`[id="${id}"]`);
const order = (page: Page, list: string) =>
  page
    .locator(`#${list}-list > [data-move-item]`)
    .evaluateAll((els) => els.map((el) => el.getAttribute("data-move-item")));
const status = (page: Page, id: string) => page.locator(`#${id}-status`);
const grip = (page: Page, name: string, list = "#steps") =>
  page.locator(list).getByRole("button", { name: `Move ${name}` });
const pushes = (page: Page) =>
  page.evaluate(() => (window as any).__mojaPushes as number);
const middle = async (el: Locator) => {
  await still(el);
  const box = (await el.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
};

async function pick(page: Page, el: Locator) {
  const at = await middle(el);
  await page.mouse.move(at.x, at.y);
  await page.mouse.down();
  await page.mouse.move(at.x + 4, at.y + 8, { steps: 3 });
  return at;
}

// Press, move and release in one task, so that no frame is drawn in between.
const flick = (el: Locator, to: { x: number; y: number }) =>
  el.evaluate((el, to) => {
    const box = el.getBoundingClientRect();
    const from = { x: box.x + box.width / 2, y: box.y + box.height / 2 };
    const send = (type: string, at: { x: number; y: number }) =>
      el.dispatchEvent(
        new PointerEvent(type, {
          bubbles: true,
          cancelable: true,
          pointerId: 1,
          pointerType: "mouse",
          isPrimary: true,
          button: type === "pointermove" ? -1 : 0,
          clientX: at.x,
          clientY: at.y,
        }),
      );
    send("pointerdown", from);
    send("pointermove", { x: from.x, y: from.y + 8 });
    send("pointermove", to);
    send("pointerup", to);
  }, to);

test("no serious or critical finding, at rest and held", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  test.slow();
  await forEachTheme(async (theme) => {
    for (const example of EXAMPLES) {
      await gotoExample("sortable", example, { theme });
      await axeCheck(page);
    }
    await gotoExample("sortable", "basic", { theme });
    await grip(page, "Welcome message").focus();
    await page.keyboard.press("Space");
    await axeCheck(page);
  });
});

test("dragged by its grip: one event, the new order, and the place is said", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "basic");
  const before = await pushes(page);
  await pick(page, grip(page, "Welcome message"));
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  const to = await middle(item(page, "steps-item-call"));
  await page.mouse.move(to.x, to.y + 10, { steps: 8 });
  // Nothing in the page itself has changed place while it is held.
  expect(await order(page, "steps")).toEqual([
    "welcome",
    "papers",
    "call",
    "contract",
  ]);
  expect(await pushes(page)).toBe(before);
  await page.mouse.up();
  await expect
    .poll(() => order(page, "steps"))
    .toEqual(["papers", "call", "welcome", "contract"]);
  expect(await pushes(page)).toBe(before + 1);
  await expect(status(page, "steps")).toHaveText(
    "Welcome message moved to position 3 of 4.",
  );
  await expect(
    page.locator("[data-move-ghost], [data-move-stand]"),
  ).toHaveCount(0);
  await expect(item(page, "steps-item-welcome")).toBeVisible();
  await expect(item(page, "steps-item-welcome")).not.toHaveAttribute(
    "style",
    /opacity/,
  );
});

test("a drop faster than a frame lands where it was let go", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "basic");
  const to = await middle(item(page, "steps-item-call"));
  await flick(grip(page, "Welcome message"), { x: to.x, y: to.y + 10 });
  await expect
    .poll(() => order(page, "steps"))
    .toEqual(["papers", "call", "welcome", "contract"]);
  await expect(
    page.locator("[data-move-ghost], [data-move-stand]"),
  ).toHaveCount(0);
});

test("an item is picked up while the one before still glides to its place", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "basic");
  // A slow glide, so that the second press comes in the middle of it.
  await page.addStyleTag({
    content: "* { --motion-base: 1500ms !important; }",
  });
  const to = await middle(item(page, "steps-item-call"));
  await pick(page, grip(page, "Welcome message"));
  await page.mouse.move(to.x, to.y + 10, { steps: 8 });
  await page.mouse.up();
  await expect
    .poll(() => order(page, "steps"))
    .toEqual(["papers", "call", "welcome", "contract"]);
  await expect(page.locator("[data-move-ghost]")).toHaveCount(1);
  await pick(page, grip(page, "Welcome message"));
  await page.waitForTimeout(1800);
  await expect(page.locator("[data-move-ghost]")).toHaveCount(1);
  await page.mouse.move(to.x, 4, { steps: 8 });
  await page.mouse.up();
  await expect
    .poll(() => order(page, "steps"))
    .toEqual(["welcome", "papers", "call", "contract"]);
});

test("held still, the place stays the same while the others slide", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "basic");
  const to = await middle(item(page, "steps-item-call"));
  await pick(page, grip(page, "Welcome message"));
  await page.mouse.move(to.x, to.y + 10, { steps: 8 });
  const stand = page.locator("#steps-list > [data-move-stand]");
  await expect
    .poll(() =>
      stand.evaluate((el) => [...el.parentElement!.children].indexOf(el)),
    )
    .toBe(3);
  const places = await page.evaluate(async () => {
    const seen = new Set<number>();
    for (let i = 0; i < 40; i++) {
      await new Promise(requestAnimationFrame);
      const el = document.querySelector("#steps-list > [data-move-stand]")!;
      seen.add([...el.parentElement!.children].indexOf(el));
    }
    return [...seen];
  });
  expect(places).toEqual([3]);
  await page.mouse.up();
  await expect
    .poll(() => order(page, "steps"))
    .toEqual(["papers", "call", "welcome", "contract"]);
});

test("Escape and the same place send nothing", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "basic");
  const before = await pushes(page);
  await pick(page, grip(page, "Welcome message"));
  await page.mouse.move(300, 400, { steps: 5 });
  await page.keyboard.press("Escape");
  await expect(status(page, "steps")).toHaveText(
    "Welcome message is back in its place.",
  );
  await page.mouse.up();
  await pick(page, grip(page, "Welcome message"));
  await page.mouse.up();
  await expect(status(page, "steps")).toHaveText(
    "Welcome message put down in the same place.",
  );
  expect(await order(page, "steps")).toEqual([
    "welcome",
    "papers",
    "call",
    "contract",
  ]);
  expect(await pushes(page)).toBe(before);
});

test("keys: Space, arrows, Home, End, Escape, and the focus stays on the grip", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "basic");
  const first = grip(page, "Welcome message");
  await first.focus();
  await page.keyboard.press("Space");
  await expect(status(page, "steps")).toHaveText(
    "Welcome message picked up. Position 1 of 4.",
  );
  await page.keyboard.press("ArrowDown");
  await expect(status(page, "steps")).toHaveText("Position 2 of 4.");
  await page.keyboard.press("End");
  await expect(status(page, "steps")).toHaveText("Position 4 of 4.");
  await page.keyboard.press("Escape");
  expect(await order(page, "steps")).toEqual([
    "welcome",
    "papers",
    "call",
    "contract",
  ]);
  await expect(first).toBeFocused();
  await page.keyboard.press("Enter");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect
    .poll(() => order(page, "steps"))
    .toEqual(["papers", "welcome", "call", "contract"]);
  await expect(first).toBeFocused();
  // Leaving it puts it back.
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Tab");
  await expect(page.locator("[data-move-stand]")).toHaveCount(0);
  expect(await order(page, "steps")).toEqual([
    "papers",
    "welcome",
    "call",
    "contract",
  ]);
});

test("a drag survives patches of the server in the middle of it", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("sortable", "live");
  const row = item(page, "queue-item-1");
  await pick(page, grip(page, "Ticket 1", "#queue"));
  const to = await middle(item(page, "queue-item-3"));
  await page.mouse.move(to.x, to.y + 10, { steps: 8 });
  const stand = page.locator("#queue-list > [data-move-stand]");
  const text = await stand.textContent();
  const index = () =>
    stand.evaluate((el) => [...el.parentElement!.children].indexOf(el));
  await expect.poll(index).toBe(3);
  const at = await index();
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  await expect(stand).toHaveCount(1);
  expect(await index()).toBe(at);
  // The patch did arrive: the copy in the list has the new number of seconds.
  expect(await stand.textContent()).not.toBe(text);
  await expect(row).toHaveCSS("opacity", "0");
  await page.mouse.up();
  await expect
    .poll(() => order(page, "queue"))
    .toEqual(["2", "3", "1", "4", "5"]);
});

test("a move by keys survives patches too, and keeps the focus", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("sortable", "live");
  const handle = grip(page, "Ticket 2", "#queue");
  await handle.focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowDown");
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(handle).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Space");
  await expect
    .poll(() => order(page, "queue"))
    .toEqual(["1", "3", "4", "2", "5"]);
});

test("a refused order goes back to the server's", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "refused");
  const handle = grip(page, "Delivery", "#rules");
  await handle.focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowUp");
  await page.keyboard.press("Space");
  await expect(page.getByText("Payment comes before delivery.")).toBeVisible();
  await expect(status(page, "rules")).toHaveText("Delivery was not moved.");
  expect(await order(page, "rules")).toEqual(["order", "payment", "delivery"]);
  await expect(
    page.locator("[data-move-stand], [data-move-ghost]"),
  ).toHaveCount(0);
  await expect(handle).toBeFocused();
});

test("nested: a page takes what is under it along, and goes deeper sideways", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "nested");
  await grip(page, "Products", "#pages").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowRight");
  await expect(status(page, "pages")).toHaveText("Position 2 of 4, level 2.");
  await page.keyboard.press("Space");
  const depths = () =>
    page
      .locator("#pages-list > [data-move-item]")
      .evaluateAll((els) =>
        els.map(
          (el) =>
            `${el.getAttribute("data-move-item")}${el.getAttribute("data-move-depth")}`,
        ),
      );
  await expect
    .poll(depths)
    .toEqual([
      "home0",
      "products1",
      "solar2",
      "batteries2",
      "help0",
      "contact1",
    ]);

  // By pointer: to the start, and out again.
  await pick(page, grip(page, "Help", "#pages"));
  const home = (await item(page, "pages-item-home").boundingBox())!;
  await page.mouse.move(home.x + 14, home.y + 2, { steps: 10 });
  await page.mouse.up();
  await expect
    .poll(depths)
    .toEqual([
      "help0",
      "contact1",
      "home0",
      "products1",
      "solar2",
      "batteries2",
    ]);
});

test("tiles of different sizes: by pointer and by row", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "grid");
  const at = await middle(item(page, "tiles-item-people"));
  await pick(page, item(page, "tiles-item-files"));
  await page.mouse.move(at.x, at.y, { steps: 8 });
  await page.mouse.up();
  await expect
    .poll(() => order(page, "tiles"))
    .toEqual(["sales", "orders", "files", "people", "messages", "stock"]);
  // A wide tile over the first one, and back over the last by keys.
  const first = await middle(item(page, "tiles-item-sales"));
  await pick(page, item(page, "tiles-item-stock"));
  await page.mouse.move(first.x, first.y, { steps: 8 });
  await page.mouse.up();
  await expect.poll(async () => (await order(page, "tiles"))[0]).toBe("stock");
  await grip(page, "Stock", "#tiles").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("End");
  await page.keyboard.press("Space");
  await expect.poll(async () => (await order(page, "tiles"))[5]).toBe("stock");
});

test("the whole row is the grip, its button still works, a fixed row stays", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "whole_item");
  await pick(page, page.getByText("Opening words"));
  await expect(page.locator("[data-move-ghost]")).toHaveCount(0);
  await page.mouse.up();
  await pick(page, page.getByText("Morning song"));
  const to = await middle(item(page, "songs-item-3"));
  await page.mouse.move(to.x, to.y + 12, { steps: 6 });
  await page.mouse.up();
  await expect.poll(() => order(page, "songs")).toEqual(["1", "3", "2", "4"]);
  await page.getByRole("button", { name: "Remove News in brief" }).click();
  await expect.poll(() => order(page, "songs")).toEqual(["1", "2", "4"]);
});

test("the line shows the place and moves nothing", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "looks");
  await pick(page, grip(page, "Name", "#lines"));
  const to = await middle(item(page, "lines-item-town"));
  await page.mouse.move(to.x, to.y + 10, { steps: 6 });
  await expect(page.locator("[data-move-line]")).toBeVisible();
  await expect(page.locator("[data-move-stand]")).toHaveCount(0);
  // While the pointer stands still, so does the line.
  const places = await page.locator("[data-move-line]").evaluate(async (el) => {
    const seen = new Set<number>();
    for (let i = 0; i < 20; i++) {
      await new Promise(requestAnimationFrame);
      seen.add(Math.round(el.getBoundingClientRect().top));
    }
    return seen.size;
  });
  expect(places).toBe(1);
  await page.mouse.up();
  await expect
    .poll(() => order(page, "lines"))
    .toEqual(["phone", "town", "name", "balance"]);
});

test("right to left: the arrow to the left goes deeper", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sortable", "rtl");
  await grip(page, "Ask for the papers", "#steps-rtl").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowLeft");
  await expect(status(page, "steps-rtl")).toHaveText(
    "Position 2 of 4, level 2.",
  );
  await page.keyboard.press("Space");
  await expect(item(page, "steps-rtl-item-papers")).toHaveAttribute(
    "data-move-depth",
    "1",
  );
});

test("a finger: a short press lifts the row, a swipe scrolls the page", async ({
  page,
  gotoExample,
  browserName,
}) => {
  test.skip(
    browserName !== "chromium",
    "touch is sent through the browser's own protocol",
  );
  await page.setViewportSize({ width: 390, height: 700 });
  await gotoExample("sortable", "whole_item");
  const cdp = await page.context().newCDPSession(page);
  const touch = (type: string, x?: number, y?: number) =>
    cdp.send("Input.dispatchTouchEvent", {
      type: type as "touchStart",
      touchPoints: x === undefined ? [] : [{ x, y: y! }],
    });
  const from = await middle(page.getByText("Morning song"));
  const to = await middle(item(page, "songs-item-3"));
  await touch("touchStart", from.x, from.y);
  await touch("touchMove", from.x, from.y + 30);
  await page.waitForTimeout(350);
  await expect(page.locator("[data-move-ghost]")).toHaveCount(0);
  await touch("touchEnd");

  await touch("touchStart", from.x, from.y);
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  for (let i = 1; i <= 6; i++)
    await touch("touchMove", from.x, from.y + ((to.y + 12 - from.y) * i) / 6);
  await touch("touchEnd");
  await expect.poll(() => order(page, "songs")).toEqual(["1", "3", "2", "4"]);
});
