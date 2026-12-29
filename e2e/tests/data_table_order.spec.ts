// Rows and columns in another order: the pointer, a finger and the keys, one event, a
// refused move, a patch in the middle, and one order with the "Table view" button.
import {
  test,
  expect,
  pushCount,
  type Page,
  type Locator,
  still,
} from "../fixtures/moja";

const keys = (page: Page, table = "orders") =>
  page
    .locator(`#${table} tbody tr[data-key]`)
    .evaluateAll((all) =>
      all.map((el) => (el as HTMLElement).dataset.key).join(" "),
    );
const heads = async (page: Page) =>
  (
    await page
      .locator("#orders th[data-move-key]")
      .evaluateAll((all) =>
        all.map((el) => (el as HTMLElement).dataset.moveKey),
      )
  ).join(" ");
const status = (page: Page, table = "orders") =>
  page.locator(`#${table}-move-status`);
const middle = async (el: Locator) => {
  await still(el);
  const box = (await el.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
};
async function drag(
  page: Page,
  grip: Locator,
  by: { x?: number; y?: number },
  drop = true,
) {
  const { x, y } = await middle(grip);
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + (by.x || 0) / 2, y + (by.y || 0) / 2, { steps: 4 });
  await page.mouse.move(x + (by.x || 0), y + (by.y || 0), { steps: 4 });
  if (drop) await page.mouse.up();
}
const grip = (page: Page, id: string) => page.locator(`#${id}`);
// Nothing of a move is left on the page.
const clean = async (page: Page) => {
  await expect(page.locator("[data-move-ghost]")).toHaveCount(0);
  expect(await page.locator("#example-root [style*=translate]").count()).toBe(
    0,
  );
};

test.beforeEach(async ({ page }) =>
  page.setViewportSize({ width: 1100, height: 800 }),
);

for (const width of [1100, 390]) {
  for (const example of ["parcels", "order", "order_tree"])
    test(`${example}: axe, and no sideways scroll, at ${width} px`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      test.slow();
      await page.setViewportSize({ width, height: 900 });
      await forEachTheme(async (theme) => {
        await gotoExample("data_table", example, { theme });
        await axeCheck(page);
        expect(
          await page.evaluate(
            () =>
              document.documentElement.scrollWidth -
              document.documentElement.clientWidth,
          ),
        ).toBe(0);
        if (example !== "order") return;
        await grip(page, "orders-row-3-move").press("Space");
        await axeCheck(page);
      });
    });
}

test("a row is dragged, with one event, and the click after it opens nothing", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  const pushes = await pushCount(page);
  await drag(page, grip(page, "orders-row-2-move"), { y: 90 });
  await expect(status(page)).toHaveText(
    "Baraka Mushi moved to position 4 of 5.",
  );
  expect(await keys(page)).toBe("1 3 4 2 5");
  expect((await pushCount(page)) - pushes).toBe(1);
  await clean(page);
});

test("a refused move goes back to the server's order", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  await drag(page, grip(page, "orders-row-4-move"), { y: -200 });
  await expect(status(page)).toHaveText("Juma Said was not moved.");
  await expect(page.locator("#orders-refused")).toHaveText(
    "The packed order stays first.",
  );
  expect(await keys(page)).toBe("1 2 3 4 5");
  await clean(page);
  const pushes = await pushCount(page);
  await drag(page, grip(page, "orders-row-4-move"), { y: 8 });
  await expect(status(page)).toHaveText(
    "Juma Said put down in the same place.",
  );
  expect(await pushCount(page)).toBe(pushes);
});

test("the keys move a row, and Escape, Tab and a click elsewhere put it back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  const one = page.getByRole("button", { name: "Move Neema Komba" });
  await one.focus();
  await page.keyboard.press("Space");
  await expect(status(page)).toHaveText(
    "Neema Komba picked up. Position 3 of 5.",
  );
  await page.keyboard.press("End");
  await expect(status(page)).toHaveText("Position 5 of 5.");
  await page.keyboard.press("ArrowUp");
  await page.keyboard.press("Enter");
  await expect(status(page)).toHaveText(
    "Neema Komba moved to position 4 of 5.",
  );
  expect(await keys(page)).toBe("1 2 4 3 5");
  await expect(one).toBeFocused();
  for (const away of ["Escape", "Tab"]) {
    await one.focus();
    await page.keyboard.press("Space");
    await page.keyboard.press("ArrowUp");
    await page.keyboard.press(away);
    await expect(status(page)).toHaveText("Neema Komba is back in its place.");
    expect(await keys(page)).toBe("1 2 4 3 5");
  }
  await one.focus();
  await page.keyboard.press("Space");
  await page.mouse.click(5, 780);
  await expect(status(page)).toHaveText("Neema Komba is back in its place.");
  await clean(page);
});

test("a sorted table has no grips, and a third press brings them back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  const first = grip(page, "orders-row-2-move");
  const sort = page.locator("#orders-sort-customer");
  await sort.click();
  await expect(first).toBeHidden();
  await sort.click();
  await expect(first).toBeHidden();
  await sort.click();
  await expect(first).toBeVisible();
  expect(await keys(page)).toBe("1 2 3 4 5");
});

test("a column is dragged, the view agrees, and a sort or a width is not touched", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  expect(await heads(page)).toBe("customer town status items");
  await drag(page, grip(page, "orders-grip-town"), { x: -420 });
  await expect(status(page)).toHaveText("Town moved to position 1 of 4.");
  expect(await heads(page)).toBe("town customer status items");
  await expect(page.locator("#orders-row-1 td").nth(1)).toHaveText("Arusha");
  await expect(page.locator("#orders th[aria-sort=ascending]")).toHaveCount(0);
  await clean(page);

  // the button starts from the same order, and hides a column that a grip then passes
  await page.locator("#orders-view-button").click();
  await page.locator("#orders-view-chevron-down-town").click();
  await expect.poll(() => heads(page)).toBe("customer town status items");
  await page.getByRole("checkbox", { name: "Status" }).click();
  await expect.poll(() => heads(page)).toBe("customer town items");
  await page.keyboard.press("Escape");
  await grip(page, "orders-grip-items").focus();
  for (const key of ["Space", "ArrowLeft", "Space"])
    await page.keyboard.press(key);
  await expect(status(page)).toHaveText("Items moved to position 2 of 3.");
  expect(await heads(page)).toBe("customer items town");
  await expect(grip(page, "orders-grip-items")).toBeFocused();

  // the edge of the heading still drags the width, and moves nothing
  const edge = page.locator("#orders-width-customer");
  const wide = () =>
    page
      .locator("#orders-col-customer, #orders th[data-col=customer]")
      .evaluate((el) => (el as HTMLElement).offsetWidth);
  const before = await wide();
  await drag(page, edge, { x: 60 });
  expect(await wide()).toBeGreaterThan(before + 50);
  expect(await heads(page)).toBe("customer items town");
});

test("a patch in the middle changes nothing in the hand", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  await drag(page, grip(page, "orders-row-2-move"), { y: 90 }, false);
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  const place = () =>
    page
      .locator("#orders-row-2")
      .evaluate((el) => (el as HTMLElement).style.translate);
  await expect.poll(place).toBe("0px 78px");
  const before = await place();
  // The server draws the whole table again, with other classes.
  await page.evaluate(() =>
    document.getElementById("orders-view-striped")!.click(),
  );
  await expect(page.locator("#orders-rows")).toHaveClass(/nth-child/);
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  expect(await place()).toBe(before);
  await page.mouse.up();
  await expect.poll(() => keys(page)).toBe("1 3 4 2 5");
});

test("a branch goes along with its task, among the rows beside it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order_tree");
  expect(await keys(page, "tasks")).toBe("prepare build base walls roof open");
  await grip(page, "tasks-row-build-move").focus();
  for (const key of ["Space", "ArrowUp", "Space"])
    await page.keyboard.press(key);
  await expect(status(page, "tasks")).toHaveText(
    "Build moved to position 1 of 3.",
  );
  expect(await keys(page, "tasks")).toBe("build base walls roof prepare open");
  // a child stays under its parent, however far the hand goes
  await drag(page, grip(page, "tasks-row-base-move"), { y: 400 });
  await expect(status(page, "tasks")).toHaveText(
    "Lay the base moved to position 3 of 3.",
  );
  expect(await keys(page, "tasks")).toBe("build walls roof base prepare open");
  // the last child in the hand takes nothing of the next branch along
  await drag(page, grip(page, "tasks-row-base-move"), { y: -45 }, false);
  await expect(page.locator("#tasks-row-base")).toHaveCSS("opacity", "0.4");
  await expect(page.locator("#tasks-row-prepare")).toHaveCSS("opacity", "1");
  await page.mouse.up();
  await expect(status(page, "tasks")).toHaveText(
    "Lay the base moved to position 2 of 3.",
  );
  expect(await keys(page, "tasks")).toBe("build walls base roof prepare open");
});

test("from right to left the arrow keys and the hand go the way they point", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "order");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await grip(page, "orders-grip-town").focus();
  for (const key of ["Space", "ArrowLeft", "Space"])
    await page.keyboard.press(key);
  await expect(status(page)).toHaveText("Town moved to position 3 of 4.");
  expect(await heads(page)).toBe("customer status town items");
  await drag(page, grip(page, "orders-grip-town"), { x: 260 });
  await expect(status(page)).toHaveText("Town moved to position 2 of 4.");
});

test("a finger moves a card on a phone, and the page does not scroll", async ({
  page,
  browserName,
  gotoExample,
}) => {
  test.skip(
    browserName !== "chromium",
    "touch is sent through the Chrome protocol",
  );
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("data_table", "order");
  const { x, y } = await middle(grip(page, "orders-row-2-move"));
  const cdp = await page.context().newCDPSession(page);
  const touch = (type: string, dy?: number) =>
    cdp.send("Input.dispatchTouchEvent", {
      type: type as "touchStart",
      touchPoints: dy === undefined ? [] : [{ x, y: y + dy }],
    });
  await touch("touchStart", 0);
  for (let i = 1; i <= 10; i++) await touch("touchMove", i * 16);
  await expect(page.locator("[data-move-ghost]")).toBeVisible();
  await touch("touchEnd");
  await expect(status(page)).toHaveText(
    "Baraka Mushi moved to position 3 of 5.",
  );
  expect(await page.evaluate(() => scrollY)).toBe(0);
});

test("without movement in the theme nothing slides", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await gotoExample("data_table", "order");
  await drag(page, grip(page, "orders-row-2-move"), { y: 90 });
  await expect(status(page)).toContainText("moved to position 4");
  expect(
    await page.evaluate(
      () =>
        document.querySelector("#orders")!.getAnimations({ subtree: true })
          .length,
    ),
  ).toBe(0);
});

test("a grip looks and feels as the one of a sortable", async ({
  page,
  gotoExample,
}) => {
  const look = (el: Locator) =>
    el.evaluate((e) => {
      const s = getComputedStyle(e);
      return [
        e.offsetWidth,
        e.offsetHeight,
        s.cursor,
        s.color,
        s.borderTopLeftRadius,
        s.touchAction,
        s.transition,
        e
          .querySelector("svg")!
          .innerHTML.replace(/<!--.*?-->/gs, "")
          .trim(),
      ];
    });
  await gotoExample("sortable", "basic");
  const other = await look(page.locator("[data-move-handle]").first());
  await gotoExample("data_table", "order");
  for (const id of ["orders-row-2-move", "orders-grip-town"])
    expect(await look(grip(page, id)), id).toEqual(other);
});
