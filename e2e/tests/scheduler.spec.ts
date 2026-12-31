// Scheduler (class B): bookings moved, stretched, drawn and planned from the list, by pointer,
// touch and keys, against a refusal, and the list and the free times as one tab stop each.
import { test, expect, type Page, type Locator, still } from "../fixtures/moja";

const EXAMPLES = ["crew", "rooms", "month", "refused", "looks", "readonly"];
const event = (page: Page, value: string) =>
  page.locator(`[data-event="${value}"]`);
const waits = (page: Page, value: string) =>
  page.locator(`[data-wait="${value}"]`);
const track = (page: Page, row: string) =>
  page.locator(`[data-row="${row}"] [data-track]`);
const status = (page: Page) => page.locator("[id$='-board-status']");
const box = (page: Page) => page.locator("[data-box]");

const middle = async (el: Locator) => {
  await still(el);
  const b = (await el.boundingBox())!;
  return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
};

// A place in a row, as a share of the time it shows.
const spot = async (page: Page, row: string, share: number) => {
  const b = (await track(page, row).boundingBox())!;
  return { x: b.x + b.width * share, y: b.y + b.height / 2 };
};

type Point = { x: number; y: number };
const lift = async (page: Page, from: Point, to: Point) => {
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 6, from.y);
  await page.mouse.move(to.x, to.y, { steps: 4 });
};
const drag = async (page: Page, from: Point, to: Point) => {
  await lift(page, from, to);
  await page.mouse.up();
};

for (const example of EXAMPLES) {
  test(`no serious or critical finding: ${example}`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.slow();
    await forEachTheme(async (theme) => {
      await gotoExample("scheduler", example, { theme });
      await axeCheck(page);
    });
  });
}

test("a booking is dragged to another time and row, and keeps its length", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "rooms");
  const from = await middle(event(page, "c"));
  const hour = (await track(page, "blue").boundingBox())!.width / 10;
  const to = await spot(page, "green", 0);
  await lift(page, from, { x: from.x + hour * 6, y: to.y });
  await expect(box(page)).toContainText("14:30 – 16:00");
  await expect(event(page, "c")).toHaveCSS("opacity", "0.35");
  await page.mouse.up();
  await expect(event(page, "c")).toHaveAttribute("data-resource", "green");
  await expect(event(page, "c")).toHaveAttribute(
    "data-start",
    "2026-12-29T14:30:00",
  );
  await expect(event(page, "c")).toHaveAttribute(
    "data-end",
    "2026-12-29T16:00:00",
  );
  await expect(status(page)).toHaveText(
    "Team meeting moved: Green room, Tuesday 29 December, 14:30 – 16:00",
  );
  await expect(box(page)).toHaveCount(0);
  await expect(event(page, "c")).toHaveCSS("opacity", "1");
});

test("a time that is taken or closed is refused before the server is asked", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("scheduler", "rooms");
  const from = await middle(event(page, "c"));
  const pushes = await pushCount(page);
  const studio = await spot(page, "studio", 0.42);
  await lift(page, from, studio);
  await expect(box(page)).toHaveAttribute("data-bad", "");
  await expect(box(page)).toContainText("Studio is taken at that time.");
  await page.mouse.up();
  await expect(status(page)).toHaveText("Studio is taken at that time.");

  // The green room is cleaned from 12 to 14.
  const cleaning = await spot(page, "green", 0.5);
  await drag(page, from, cleaning);
  await expect(status(page)).toHaveText(
    "Green room cannot be booked at that time.",
  );
  await expect(event(page, "c")).toHaveAttribute("data-resource", "blue");
  expect(await pushCount(page)).toBe(pushes);

  // The hall takes two at a time: a second one at one o'clock is fine.
  await drag(page, from, await spot(page, "hall", 0.35));
  await expect(status(page)).toHaveText("Hall is taken at that time.");
  await drag(page, from, await spot(page, "hall", 0.6));
  await expect(event(page, "c")).toHaveAttribute("data-resource", "hall");
});

test("the ends are stretched", async ({ page, gotoExample }) => {
  await gotoExample("scheduler", "rooms");
  const one = event(page, "e");
  await one.hover();
  const hour = (await track(page, "green").boundingBox())!.width / 10;
  const end = await middle(one.locator("[data-resize=end]"));
  await drag(page, end, { x: end.x + hour / 2, y: end.y + 60 });
  await expect(one).toHaveAttribute("data-end", "2026-12-29T11:30:00");
  await expect(one).toHaveAttribute("data-start", "2026-12-29T09:00:00");
  await expect(one).toHaveAttribute("data-resource", "green");
  const start = await middle(one.locator("[data-resize=start]"));
  // Not past its end: a step is left.
  await drag(page, start, { x: start.x + hour * 5, y: start.y });
  await expect(one).toHaveAttribute("data-start", "2026-12-29T11:15:00");
});

test("a free time is pressed or drawn over for a new booking", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "rooms");
  const at = await spot(page, "blue", 0.72);
  await page.mouse.click(at.x, at.y);
  await expect(event(page, "new-1")).toHaveAttribute(
    "data-start",
    "2026-12-29T15:00:00",
  );
  await drag(
    page,
    await spot(page, "blue", 0.32),
    await spot(page, "blue", 0.42),
  );
  await expect(event(page, "new-2")).toHaveAttribute(
    "data-start",
    "2026-12-29T11:00:00",
  );
  await expect(event(page, "new-2")).toHaveAttribute(
    "data-end",
    "2026-12-29T13:00:00",
  );
  // One gesture makes one booking.
  await expect(page.locator("[data-event^=new]")).toHaveCount(2);
});

test("a job goes from the list into a row and back", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1500, height: 800 });
  await gotoExample("scheduler", "crew");
  const to = await spot(page, "eshe", 0.5);
  await drag(page, await middle(waits(page, "k")), to);
  await expect(waits(page, "k")).toHaveCount(0);
  await expect(event(page, "k")).toHaveAttribute("data-resource", "eshe");
  const minutes = await event(page, "k").evaluate(
    (el) =>
      (Date.parse(el.dataset.end!) - Date.parse(el.dataset.start!)) / 60000,
  );
  expect(minutes).toBe(240);

  await lift(
    page,
    await middle(event(page, "k")),
    await middle(waits(page, "l")),
  );
  await expect(page.locator("[data-tray]")).toHaveAttribute("data-over", "");
  await page.mouse.up();
  await expect(event(page, "k")).toHaveCount(0);
  await expect(waits(page, "k")).toHaveAttribute("data-minutes", "240");
  await expect(status(page)).toHaveText("Broken socket: Back to the list");
  await expect(page.locator("[data-tray]")).not.toHaveAttribute("data-over");
});

test("the keys move, stretch, put back and plan", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "crew");
  const one = event(page, "c");
  await one.focus();
  await page.keyboard.press("Shift+ArrowRight");
  await expect(one).toHaveAttribute("data-start", "2026-12-28T09:30:00");
  await expect(one).toBeFocused();
  await page.keyboard.press("Alt+Shift+ArrowLeft");
  await expect(one).toHaveAttribute("data-end", "2026-12-28T17:00:00");
  await expect(one).toHaveAttribute("data-start", "2026-12-28T09:30:00");
  await page.keyboard.press("Shift+ArrowDown");
  await expect(one).toHaveAttribute("data-resource", "eshe");
  await expect(one).toBeFocused();
  // Over the head of a group into the next one.
  await page.keyboard.press("Shift+ArrowDown");
  await expect(one).toHaveAttribute("data-resource", "daudi");
  await page.keyboard.press("Shift+Delete");
  await expect(waits(page, "c")).toBeFocused();
  await page.keyboard.press("Shift+ArrowDown");
  await expect(one).toBeFocused();
  // The first time at which somebody has room.
  await expect(one).toHaveAttribute("data-resource", "baraka");
  await expect(one).toHaveAttribute("data-start", "2026-12-28T08:00:00");
});

test("the bookings are one tab stop, and the arrow keys walk", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "rooms");
  await expect(page.locator("[data-event][tabindex='0']")).toHaveCount(1);
  await event(page, "a").focus();
  await page.keyboard.press("ArrowRight");
  await expect(event(page, "b")).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(event(page, "c")).toBeFocused();
  await page.keyboard.press("End");
  await expect(event(page, "d")).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(event(page, "e")).toBeFocused();
  await expect(page.locator("[data-event][tabindex='0']")).toHaveCount(1);
});

test("the keys book a free time", async ({ page, gotoExample }) => {
  await gotoExample("scheduler", "rooms");
  const stop = page.locator("[data-free][tabindex='0']");
  await expect(stop).toHaveCount(1);
  await event(page, "a").focus();
  await page.keyboard.press("ArrowRight");
  await page.locator("[data-row=blue] [data-free]").focus();
  // It begins at the present time.
  await expect(status(page)).toHaveText(
    "Blue room, Tuesday 29 December, 10:00 – 11:00",
  );
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(box(page)).toContainText("11:00 – 13:00");
  await page.keyboard.press("Enter");
  await expect(event(page, "new-1")).toHaveAttribute(
    "data-start",
    "2026-12-29T11:00:00",
  );
  await expect(event(page, "new-1")).toHaveAttribute(
    "data-end",
    "2026-12-29T13:00:00",
  );
  await page.keyboard.press("ArrowDown");
  await expect(page.locator("[data-row=green] [data-free]")).toBeFocused();
  await event(page, "a").focus();
  await expect(box(page)).toHaveCount(0);
});

test("what the server refuses goes back, and it is said", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "refused");
  const from = await middle(event(page, "a"));
  await drag(page, from, { x: from.x, y: (await spot(page, "2", 0)).y });
  await expect(status(page)).toHaveText("Asha, 4 was not moved.");
  await expect(event(page, "a")).toHaveAttribute("data-resource", "1");
  await expect(event(page, "a")).toHaveCSS("opacity", "1");
  await expect(box(page)).toHaveCount(0);
  // One that is fixed stays.
  const fixed = await middle(event(page, "d"));
  await lift(page, fixed, { x: fixed.x + 200, y: fixed.y });
  await expect(box(page)).toHaveCount(0);
  await page.mouse.up();
});

test("Escape ends a drag, and nothing is sent", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("scheduler", "rooms");
  const pushes = await pushCount(page);
  const from = await middle(event(page, "d"));
  await lift(page, from, { x: from.x + 200, y: from.y });
  await expect(box(page)).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(box(page)).toHaveCount(0);
  await page.mouse.up();
  await expect(event(page, "d")).toHaveCSS("opacity", "1");
  expect(await pushCount(page)).toBe(pushes);
});

test("whole days move by days", async ({ page, gotoExample }) => {
  await gotoExample("scheduler", "month");
  const day = (await track(page, "s1").boundingBox())!.width / 31;
  // Near its top: Safari shows the board's scroll bar over the last row for a moment.
  const bar = (await event(page, "k").boundingBox())!;
  const from = { x: bar.x + bar.width / 2, y: bar.y + 5 };
  await drag(page, from, { x: from.x + day * 2, y: from.y });
  await expect(event(page, "k")).toHaveAttribute("data-start", "2026-12-17");
  await expect(event(page, "k")).toHaveAttribute("data-end", "2026-12-31");
  await event(page, "k").focus();
  await page.keyboard.press("Shift+ArrowLeft");
  await expect(event(page, "k")).toHaveAttribute("data-start", "2026-12-16");
  await page.keyboard.press("Alt+Shift+ArrowLeft");
  await expect(event(page, "k")).toHaveAttribute("data-end", "2026-12-29");
});

test("the buttons change the period and the view", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "crew");
  const title = page.locator("[id$='-board-title']");
  await expect(title).toHaveText("28 December 2026 to 3 January 2027");
  await page.getByRole("button", { name: "Next" }).click();
  await expect(title).toHaveText("4 January to 10 January 2027");
  await expect(page.locator("[data-now-line]")).toHaveCount(0);
  await page.getByRole("button", { name: "Today" }).click();
  await page.getByRole("button", { name: "Month", exact: true }).click();
  await expect(title).toHaveText("December 2026");
  await expect(
    page.getByRole("button", { name: "Month", exact: true }),
  ).toHaveAttribute("aria-pressed", "true");
  await page.getByRole("button", { name: "Day", exact: true }).click();
  await expect(title).toHaveText("Tuesday 29 December 2026");
  // The present time is in sight.
  await expect(page.locator("[data-now-line]")).toBeInViewport();
});

test("a group folds, and stays so when something moves", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "crew");
  const fold = page.getByRole("button", { name: /^Electricity/ });
  await fold.click();
  await expect(fold).toHaveAttribute("aria-expanded", "false");
  await expect(event(page, "a")).toBeHidden();
  await event(page, "g").focus();
  await page.keyboard.press("Shift+ArrowRight");
  await expect(event(page, "g")).toHaveAttribute(
    "data-start",
    "2026-12-28T08:30:00",
  );
  await expect(event(page, "a")).toBeHidden();
  await fold.click();
  await expect(event(page, "a")).toBeVisible();
});

test("near the edge the board scrolls along", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 800, height: 700 });
  await gotoExample("scheduler", "crew");
  const board = page.locator("[data-scroll]");
  const before = await board.evaluate((el) => el.scrollLeft);
  const frame = (await board.boundingBox())!;
  const from = await middle(event(page, "i"));
  await lift(page, from, { x: frame.x + frame.width - 12, y: from.y });
  await expect
    .poll(() => board.evaluate((el) => el.scrollLeft))
    .toBeGreaterThan(before + 200);
  await page.keyboard.press("Escape");
  await page.mouse.up();
});

test("the names stay, and the name of a long booking too", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 700, height: 600 });
  await gotoExample("scheduler", "month");
  const board = page.locator("[data-scroll]");
  await board.evaluate((el) => el.scrollTo(400, 0));
  const frame = (await board.boundingBox())!;
  const name = (await page.locator("[data-row=v1] [data-name]").boundingBox())!;
  expect(Math.abs(name.x - frame.x)).toBeLessThan(2);
  const label = (await event(page, "h")
    .getByText("Eshe O.", { exact: true })
    .boundingBox())!;
  expect(label.x).toBeGreaterThan(name.x + name.width);
});

test("from the right to the left it is the other way round", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "rooms");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  const one = event(page, "d");
  const hour = (await track(page, "blue").boundingBox())!.width / 10;
  const from = await middle(one);
  await drag(page, from, { x: from.x - hour, y: from.y });
  await expect(one).toHaveAttribute("data-start", "2026-12-29T14:00:00");
  await one.focus();
  await page.keyboard.press("Shift+ArrowRight");
  await expect(one).toHaveAttribute("data-start", "2026-12-29T13:45:00");
});

test("a finger holds before it drags, and scrolls when it does not", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scheduler", "rooms");
  const one = event(page, "d");
  const from = await middle(one);
  const touch = (type: string, x: number, y: number) =>
    page.evaluate(
      ([type, x, y]) =>
        document.elementFromPoint(x as number, y as number)!.dispatchEvent(
          new PointerEvent(type as string, {
            bubbles: true,
            cancelable: true,
            pointerId: 7,
            pointerType: "touch",
            isPrimary: true,
            clientX: x as number,
            clientY: y as number,
          }),
        ),
      [type, x, y],
    );
  await touch("pointerdown", from.x, from.y);
  await touch("pointermove", from.x + 40, from.y);
  await touch("pointermove", from.x + 80, from.y);
  await expect(box(page)).toHaveCount(0);
  await touch("pointerup", from.x + 80, from.y);

  await touch("pointerdown", from.x, from.y);
  await expect(box(page)).toBeVisible();
  const hour = (await track(page, "blue").boundingBox())!.width / 10;
  await touch("pointermove", from.x + hour, from.y);
  await touch("pointerup", from.x + hour, from.y);
  await expect(one).toHaveAttribute("data-start", "2026-12-29T14:00:00");
});

test("on a phone in Kiswahili nothing is wider than the page", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await gotoExample("scheduler", "crew", { locale: "sw" });
  const wide = await page.evaluate(
    () => document.documentElement.scrollWidth - innerWidth,
  );
  expect(wide).toBeLessThanOrEqual(0);
  const name = (await page
    .locator("[data-row=amina] [data-name]")
    .boundingBox())!;
  expect(name.width).toBeLessThan(130);
  await expect(page.locator("[data-tray]")).toContainText("Za kupangwa");
});

test("only to look at: nothing to press", async ({ page, gotoExample }) => {
  await gotoExample("scheduler", "readonly");
  await expect(page.locator("[data-scroll] button")).toHaveCount(0);
  await expect(page.locator("[data-conflict]")).toHaveCount(2);
  await expect(event(page, "b")).toContainText("Does not fit here");
});
