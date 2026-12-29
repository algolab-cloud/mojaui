// Kanban (class B): cards within and between columns, the limit, folded columns, columns
// in another order, a refused move, and a drag across patches. It is the script of
// `sortable`; what a list does by itself is in sortable.spec.ts.
import { test, expect, type Page, type Locator, still } from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "limits",
  "columns",
  "compact",
  "refused",
  "live",
  "rtl",
];
const cards = (page: Page, board: string, column: string) =>
  page
    .locator(`[id="${board}-column-item-${column}-cards"] > [data-move-item]`)
    .evaluateAll((els) => els.map((el) => el.getAttribute("data-move-item")));
const card = (page: Page, board: string, value: string) =>
  page.locator(`[id="${board}-item-${value}"]`);
const status = (page: Page, board: string) => page.locator(`#${board}-status`);
const grip = (page: Page, name: string) =>
  page.getByRole("button", { name: `Move ${name}` });
const middle = async (el: Locator) => {
  await still(el);
  const box = (await el.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
};

async function drag(
  page: Page,
  from: Locator,
  to: Locator,
  { drop = true, dy = 0 } = {},
) {
  const a = await middle(from);
  const b = await middle(to);
  await page.mouse.move(a.x, a.y);
  await page.mouse.down();
  await page.mouse.move(a.x + 10, a.y + 6, { steps: 3 });
  await page.mouse.move(b.x, b.y + dy, { steps: 10 });
  await page.waitForTimeout(100);
  if (drop) await page.mouse.up();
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

test("a card and a column let go faster than a frame land where they were let go", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "basic");
  await flick(
    page.getByText("Measure the roof"),
    await middle(card(page, "board", "cables")),
  );
  await expect
    .poll(() => cards(page, "board", "todo"))
    .toEqual(["quote", "permit"]);
  expect(await cards(page, "board", "doing")).toContain("roof");

  await gotoExample("kanban", "columns");
  await flick(grip(page, "Quoted"), await middle(grip(page, "Called")));
  await expect
    .poll(() =>
      page
        .locator("#sales-columns > [data-move-item]")
        .evaluateAll((els) =>
          els.map((el) => el.getAttribute("data-move-item")),
        ),
    )
    .toEqual(["new", "quoted", "called", "lost"]);
});

test("no serious or critical finding, at rest and held", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  test.slow();
  await forEachTheme(async (theme) => {
    for (const example of EXAMPLES) {
      await gotoExample("kanban", example, { theme });
      await axeCheck(page);
    }
    await gotoExample("kanban", "basic", { theme });
    await grip(page, "Send the quote").focus();
    await page.keyboard.press("Space");
    await page.keyboard.press("ArrowRight");
    await axeCheck(page);
  });
});

test("a card goes to another column by pointer", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "basic");
  await drag(
    page,
    page.getByText("Measure the roof"),
    card(page, "board", "cables"),
  );
  await expect
    .poll(() => cards(page, "board", "todo"))
    .toEqual(["quote", "permit"]);
  expect(await cards(page, "board", "doing")).toContain("roof");
  await expect(status(page, "board")).toHaveText(
    /^Measure the roof moved to In progress, position \d of 3\.$/,
  );
  await expect(
    page.locator("[data-move-ghost], [data-move-stand]"),
  ).toHaveCount(0);
});

test("a card that passes over a column does not scroll it sideways", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "basic");
  await page.evaluate(() => {
    (window as any).sideways = 0;
    document.addEventListener(
      "scroll",
      (e) => {
        const el = e.target as Element;
        (window as any).sideways = Math.max(
          (window as any).sideways,
          Math.abs(el.scrollLeft || 0),
        );
      },
      { capture: true },
    );
  });
  const from = await middle(page.getByText("First visit"));
  const to = await middle(card(page, "board", "quote"));
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  for (let i = 1; i <= 40; i++) {
    await page.mouse.move(from.x + ((to.x - from.x) * i) / 40, from.y);
    await page.waitForTimeout(20);
  }
  await page.mouse.up();
  await expect.poll(() => cards(page, "board", "done")).toEqual([]);
  expect(await page.evaluate(() => (window as any).sideways)).toBe(0);
});

test("a card goes by keys, across and down, and keeps the focus", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "basic");
  await grip(page, "Send the quote").focus();
  await page.keyboard.press("Space");
  await expect(status(page, "board")).toHaveText(
    "Send the quote picked up. To do, position 2 of 3.",
  );
  await page.keyboard.press("ArrowRight");
  await expect(status(page, "board")).toHaveText(
    "In progress, position 2 of 3.",
  );
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Home");
  await page.keyboard.press("Space");
  await expect
    .poll(() => cards(page, "board", "done"))
    .toEqual(["quote", "visit"]);
  await expect(grip(page, "Send the quote")).toBeFocused();
});

test("a full column takes no card, by pointer or by keys, and an empty one does", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "limits");
  await drag(page, card(page, "limits", "1"), card(page, "limits", "5"), {
    drop: false,
  });
  await expect(page.locator("[data-move-ghost]")).toHaveAttribute(
    "data-blocked",
    "",
  );
  await expect(status(page, "limits")).toHaveText("In progress is full.");
  await page.mouse.up();
  await expect(status(page, "limits")).toHaveText(
    "Ticket 1 put down in the same place.",
  );
  expect(await cards(page, "limits", "doing")).toEqual(["4", "5"]);
  expect(await cards(page, "limits", "todo")).toEqual(["1", "2", "3"]);

  await grip(page, "Ticket 2").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowRight");
  await expect(status(page, "limits")).toHaveText("Done, position 1 of 1.");
  await page.keyboard.press("Space");
  await expect.poll(() => cards(page, "limits", "done")).toEqual(["2"]);
  // Within the full column a card still moves.
  await grip(page, "Ticket 4").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Space");
  await expect.poll(() => cards(page, "limits", "doing")).toEqual(["5", "4"]);
});

test("columns move by their grip, and take their cards along", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "columns");
  const columns = () =>
    page
      .locator("#sales-columns > [data-move-item]")
      .evaluateAll((els) => els.map((el) => el.getAttribute("data-move-item")));
  await grip(page, "New").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Space");
  await expect.poll(columns).toEqual(["called", "new", "quoted", "lost"]);
  // The columns glide to their places first.
  await page
    .locator("#sales-columns")
    .evaluate((el) =>
      Promise.allSettled(
        el.getAnimations({ subtree: true }).map((a) => a.finished),
      ),
    );
  await drag(page, grip(page, "Quoted"), grip(page, "Called"));
  await expect.poll(columns).toEqual(["quoted", "called", "new", "lost"]);
  expect(await cards(page, "sales", "quoted")).toEqual(["4"]);
});

test("a folded column takes a card; opened, it shows it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "columns");
  await drag(
    page,
    card(page, "sales", "1"),
    page.locator("#sales-column-item-lost"),
  );
  await expect.poll(() => cards(page, "sales", "new")).toEqual(["2"]);
  await expect(status(page, "sales")).toHaveText(
    "Customer 1 moved to Lost, position 2 of 2.",
  );
  const toggle = page.getByRole("button", { name: "Open Lost" });
  await toggle.focus();
  await page.keyboard.press("Enter");
  await expect(page.getByRole("button", { name: "Fold Lost" })).toBeFocused();
  expect(await cards(page, "sales", "lost")).toEqual(["5", "1"]);
});

test("a refused card goes back to its column", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "refused");
  await drag(
    page,
    card(page, "sending", "b"),
    page.locator("#sending-column-item-sent-cards"),
  );
  await expect(page.getByText("Order 22 is not paid yet.")).toBeVisible();
  await expect(status(page, "sending")).toHaveText("Order 22 was not moved.");
  expect(await cards(page, "sending", "ready")).toEqual(["a", "b"]);
  await expect(
    page.locator("[data-move-ghost], [data-move-stand]"),
  ).toHaveCount(0);
  await expect(card(page, "sending", "b")).toHaveCSS("opacity", "1");
  await drag(
    page,
    card(page, "sending", "a"),
    page.locator("#sending-column-item-sent-cards"),
  );
  await expect.poll(() => cards(page, "sending", "sent")).toEqual(["a"]);
});

test("a card stays in the hand while the server changes the board", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("kanban", "live");
  await drag(page, card(page, "desk", "1"), card(page, "desk", "6"), {
    drop: false,
    dy: 14,
  });
  const list = page.locator('[id="desk-column-item-talking-cards"]');
  await expect(list.locator("> [data-move-stand]")).toHaveCount(1);
  await serverTickWhileOpen(page, { ticks: 2 });
  // Another card comes in above it at the same time.
  await page.evaluate(() =>
    [...document.querySelectorAll("button")]
      .find((el) => el.textContent!.includes("A colleague"))!
      .dispatchEvent(new MouseEvent("click", { bubbles: true, detail: 1 })),
  );
  await expect
    .poll(() => cards(page, "desk", "talking"))
    .toEqual(["4", "5", "6"]);
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  await expect(list.locator("> [data-move-stand]")).toHaveCount(1);
  await page.keyboard.press("Escape");
  await page.mouse.up();
  expect(await cards(page, "desk", "waiting")).toEqual(["1", "2", "3"]);
});

test("a long column scrolls while a card is held at its edge", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "compact");
  const list = page.locator('[id="invoices-column-item-open-cards"]');
  const box = (await list.boundingBox())!;
  const from = await middle(grip(page, "Invoice 101"));
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 20, from.y + 10, { steps: 3 });
  await page.mouse.move(box.x + 60, box.y + box.height - 6, { steps: 6 });
  await expect
    .poll(() =>
      list.evaluate(
        (el) => el.scrollTop + el.clientHeight >= el.scrollHeight - 2,
      ),
    )
    .toBe(true);
  await page.mouse.up();
  await expect
    .poll(async () => (await cards(page, "invoices", "open")).indexOf("1"))
    .toBeGreaterThan(8);
});

test("right to left: the next column is to the left", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "rtl");
  await grip(page, "Ticket 1").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowLeft");
  await page.keyboard.press("Space");
  await expect.poll(() => cards(page, "board-rtl", "b")).toEqual(["1", "4"]);
});

test("at 390 px a column fits and the page does not scroll sideways", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await gotoExample("kanban", "basic");
  const width = await page.evaluate(() => document.documentElement.scrollWidth);
  expect(width).toBeLessThanOrEqual(390);
  const box = (await page.locator("#board-column-item-todo").boundingBox())!;
  expect(box.width).toBeGreaterThan(260);
  expect(box.width).toBeLessThan(342);
});

test("the focus stays with a card that somebody else moves", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kanban", "live");
  await grip(page, "Customer 4").focus();
  await page.evaluate(() =>
    [...document.querySelectorAll("button")]
      .find((el) => el.textContent!.includes("A colleague"))!
      .dispatchEvent(new MouseEvent("click", { bubbles: true, detail: 1 })),
  );
  await expect
    .poll(() => cards(page, "desk", "talking"))
    .toEqual(["4", "5", "6"]);
  await expect(grip(page, "Customer 4")).toBeFocused();
});
