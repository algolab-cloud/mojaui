// A long list: ten thousand rows of which the page has a few. What the browser decides:
// which rows are there while a person scrolls, that nothing jumps on a slow connection,
// and where the focus goes when its row leaves the page.
import {
  test,
  expect,
  pushCount,
  reconnect,
  type Page,
} from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to buttons with Option+Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const box = (page: Page) =>
  page.locator("#parcels [data-slot=table-container]");
const rows = (page: Page) => page.locator("#parcels-rows > tr");
const row = (page: Page, n: number) => page.locator(`#parcels-row-${n}`);
const scroll = (page: Page, y: number) =>
  box(page).evaluate((el, y) => void (el.scrollTop = y), y);
const latency = (page: Page, ms: number) =>
  page.evaluate((ms) => (window as any).liveSocket.enableLatencySim(ms), ms);
const seen = (page: Page) => page.locator("#parcels-seen");

// The first row under the heading, by its key.
const top = (page: Page) =>
  box(page).evaluate((el) => {
    const head = el.querySelector("th[data-col]")!;
    const stays = getComputedStyle(head).position === "sticky";
    const view = el.getBoundingClientRect();
    const start = stays ? head.getBoundingClientRect().bottom : view.top;
    const at = document.elementFromPoint(view.left + 200, start + 20);
    return Number((at?.closest("tr") as HTMLElement | null)?.dataset.key);
  });

// Rows that come after a scroll. A busy machine may take a while; a stall never ends.
const arrive = { timeout: 20_000 };

test.beforeEach(async ({ page }) =>
  page.setViewportSize({ width: 1100, height: 800 }),
);
test.afterEach(({ page }) =>
  page.evaluate(() => (window as any).liveSocket?.disableLatencySim()),
);

test("scrolls through ten thousand rows with a few in the page", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  await expect(rows(page)).toHaveCount(40);
  const shape = () =>
    box(page).evaluate((el) => ({
      height: el.scrollHeight,
      wide: el.scrollWidth - el.clientWidth,
      columns: [...el.querySelectorAll("th")].map((th) => th.offsetWidth),
    }));
  const before = await shape();
  expect(before.height).toBeGreaterThan(399_000);
  expect(before.wide).toBe(0);

  await scroll(page, 200 * 40);
  await expect(row(page, 201)).toHaveAttribute("aria-rowindex", "202");
  expect(await top(page)).toBe(201);
  await scroll(page, 1e9);
  await expect(row(page, 10_000)).toHaveAttribute("aria-rowindex", "10001");
  await expect(row(page, 10_000)).toBeInViewport();
  await expect(seen(page)).toContainText("10000 of 10000");
  expect(await rows(page).count()).toBeLessThanOrEqual(80);
  expect(await shape()).toEqual(before);
  await expect(page.getByRole("table")).toHaveAttribute(
    "aria-rowcount",
    "10001",
  );
});

test("small steps ask seldom, and the heading stays", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  const pushes = await pushCount(page);
  for (let i = 1; i <= 20; i++) {
    await scroll(page, i * 40);
    await page.waitForTimeout(20);
  }
  expect((await pushCount(page)) - pushes).toBeLessThanOrEqual(3);
  await expect.poll(() => top(page)).toBe(21);
  await expect(
    page.getByRole("columnheader", { name: "Town" }),
  ).toBeInViewport();
});

test("a slow connection shows bars and never jumps", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  await latency(page, 600);
  await scroll(page, 3000 * 40);
  await expect(seen(page)).toContainText("Showing 3001–");
  expect(await top(page)).toBeNaN();
  const bars = await page
    .locator("[data-space=after] div")
    .evaluate((el) => getComputedStyle(el).backgroundImage);
  expect(bars).toContain("linear-gradient");
  // where the scrolling goes on before the answer, the last place counts
  await scroll(page, 5000 * 40);
  await expect(row(page, 5001)).toBeAttached(arrive);
  expect(await box(page).evaluate((el) => el.scrollTop)).toBe(5000 * 40);
  expect(await top(page)).toBe(5001);
});

test("the focus waits in the box while its row is away, and goes back", async ({
  page,
  browserName,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  const check = page.locator("#parcels-row-3-select");
  await check.focus();
  await scroll(page, 1000 * 40);
  await expect(row(page, 3)).toHaveCount(0);
  await expect(box(page)).toBeFocused();
  await scroll(page, 0);
  await expect(check).toBeFocused();
  // Tab goes on from there, past the rows that were in the page at first
  const key = tabKey(browserName);
  for (let i = 0; i < 100; i++) await page.keyboard.press(key);
  await expect(page.locator("#parcels-row-53-select")).toBeFocused(arrive);
});

test("Tab held down waits for rows on a slow connection, both ways", async ({
  page,
  browserName,
  gotoExample,
}) => {
  test.slow();
  await gotoExample("data_table", "parcels");
  await latency(page, 400);
  await page.locator("#parcels-row-3-select").focus();
  const key = tabKey(browserName);
  for (let i = 0; i < 160; i++) await page.keyboard.press(key);
  await expect(page.locator("#parcels-row-83-select")).toBeFocused(arrive);
  for (let i = 0; i < 160; i++) await page.keyboard.press(`Shift+${key}`);
  await expect(page.locator("#parcels-row-3-select")).toBeFocused(arrive);
});

test("the server moves the table, and a sort goes to the top", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  await page.locator("#parcels-go").click();
  await expect.poll(() => top(page)).toBe(4999);
  await page.locator("#parcels-sort-weight").click();
  await expect.poll(() => box(page).evaluate((el) => el.scrollTop)).toBe(0);
  await expect(rows(page).first()).toContainText("0.5 kg");
});

test("a reconnect leaves the person where they were", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  // moved by the server once, which a new LiveView does not know of
  await page.locator("#parcels-go").click();
  await expect(row(page, 5000)).toBeAttached(arrive);
  await scroll(page, 700 * 40);
  await expect(row(page, 701)).toBeAttached(arrive);
  await reconnect(page);
  await expect(row(page, 701)).toBeInViewport();
  expect(await top(page)).toBe(701);
});

test("the box in the header chooses the whole list", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "parcels");
  await page.getByRole("checkbox", { name: "Select all rows" }).click();
  await expect(page.locator("#parcels-status")).toHaveText(
    "10000 rows selected",
  );
  await scroll(page, 6000 * 40);
  await expect(
    page.getByRole("checkbox", { name: "Select row P-06001" }),
  ).toBeChecked();
  await page.getByRole("checkbox", { name: "Select all rows" }).click();
  await expect(page.locator("#parcels-status")).toHaveText("");
});

test("a held row goes further than the window, with the keys and in the hand", async ({
  page,
  gotoExample,
}) => {
  test.slow();
  await gotoExample("data_table", "parcels");
  const status = page.locator("#parcels-move-status");
  await page.locator("#parcels-row-2-move").focus();
  await page.keyboard.press("Space");
  await expect(status).toHaveText("P-00002 picked up. Position 2 of 10000.");
  for (let i = 0; i < 60; i++) await page.keyboard.press("ArrowDown");
  await expect(status).toHaveText("Position 62 of 10000.");
  await page.keyboard.press("Space");
  await expect(status).toHaveText("P-00002 moved to position 62 of 10000.");
  await expect(row(page, 2)).toHaveAttribute("aria-rowindex", "63");
  await expect(page.locator("#parcels-row-2-move")).toBeFocused();

  // to the end, whose rows have to come first
  await page.keyboard.press("Space");
  await page.keyboard.press("End");
  await page.keyboard.press("Space");
  await expect(status).toHaveText("P-00002 moved to position 10000 of 10000.");
  await expect(row(page, 2)).toBeInViewport();

  await scroll(page, 0);
  const grip = (await page.locator("#parcels-row-4-move").boundingBox())!;
  const [x, y] = [grip.x + grip.width / 2, grip.y + grip.height / 2];
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 20, { steps: 3 });
  await page.mouse.wheel(0, 300 * 40);
  await expect(row(page, 4)).toHaveCount(0);
  await page.mouse.move(x, y + 80, { steps: 3 });
  await page.waitForTimeout(100);
  await page.mouse.up();
  await expect(status).toContainText("P-00004 moved to position 30");
  await expect(row(page, 4)).toBeInViewport();
  expect(await page.locator("[data-move-ghost]").count()).toBe(0);
});

test("on a phone the cards scroll in the box", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("data_table", "parcels");
  await scroll(page, 100_000);
  await expect.poll(() => top(page)).toBeGreaterThan(500);
  await page.waitForTimeout(200);
  const settled = await box(page).evaluate((el) => el.scrollTop);
  await page.waitForTimeout(200);
  expect(await box(page).evaluate((el) => el.scrollTop)).toBe(settled);
  expect(await rows(page).count()).toBeLessThanOrEqual(80);
});
