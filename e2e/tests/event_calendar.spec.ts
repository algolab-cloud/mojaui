// Event calendar (class B): the views and their buttons, the free times as one tab stop,
// and an event moved by pointer and by keys, across patches and against a refusal.
import { test, expect, type Page, type Locator, still } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to buttons with Option+Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = [
  "basic",
  "team",
  "projects",
  "rooms",
  "appointments",
  "add",
  "week",
  "choose",
  "move",
  "refused",
  "agenda",
  "dots",
  "work_hours",
  "repeating",
  "lanes",
  "lanes_week",
  "time_zone",
  "loading",
  "live",
  "rtl",
];
const event = (page: Page, value: string) =>
  page.locator(`[id^='diary-'][id$='-event-${value}-0']`);
// A popup slides in; its place counts once it has arrived.
const settled = (popup: Locator) =>
  popup.evaluate((el) =>
    Promise.all(el.getAnimations().map((move) => move.finished)),
  );
const title = (page: Page) => page.locator("[data-slot=event-calendar-title]");
const status = (page: Page) => page.locator("[id^='diary-'][id$='-status']");
const middle = async (el: Locator) => {
  await still(el);
  const box = (await el.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2, box };
};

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

const choose = async (page: Page, view: string) => {
  await page.getByRole("button", { name: /^View:/ }).click();
  await page.getByRole("menuitemradio", { name: view, exact: true }).click();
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
      await gotoExample("event_calendar", example, { theme });
      await axeCheck(page);
    });
  });
}

test("the buttons change the month, the view and the day", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "basic");
  await expect(title(page)).toHaveText("March 2027");
  await page.getByRole("button", { name: "Next month" }).click();
  await expect(title(page)).toHaveText("April 2027");
  await page.getByRole("button", { name: "Today" }).click();
  await expect(title(page)).toHaveText("March 2027");
  await page.getByRole("button", { name: /^Wednesday 10 March/ }).click();
  await expect(title(page)).toHaveText("Wednesday 10 March 2027");
  await choose(page, "Week");
  await expect(title(page)).toHaveText("7 Mar to 13 Mar 2027");
  await expect(page.getByRole("button", { name: "View: Week" })).toBeFocused();
  // The hours begin near seven, not at midnight.
  const top = await page
    .locator("[data-scroll-to]")
    .evaluate((el) => el.scrollTop);
  expect(top).toBeGreaterThan(300);
});

test("a bar over several days covers them", async ({ page, gotoExample }) => {
  await gotoExample("event_calendar", "basic");
  const bar = (await event(page, "fair").boundingBox())!;
  const from = (await page
    .locator("[id^='diary-'][id$='-day-2027-03-09']")
    .boundingBox())!;
  const to = (await page
    .locator("[id^='diary-'][id$='-day-2027-03-11']")
    .boundingBox())!;
  expect(bar.x).toBeGreaterThanOrEqual(from.x);
  expect(Math.abs(bar.x + bar.width - (to.x + to.width))).toBeLessThan(8);
});

test("the title of every event that overlaps can be read", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "week");
  for (const [value, label] of [
    ["visit", "Visit the north farm"],
    ["call", "Call the bank"],
    ["stock", "Count the stock"],
  ]) {
    const title = event(page, value).getByText(label, { exact: true });
    const seen = await title.evaluate((el) => {
      const text = document.createRange();
      const words = el.textContent!.split(" ");
      let at = 0;
      // The words of which both ends can be seen, with nothing over them.
      return words.filter((word) => {
        text.setStart(el.firstChild!, at);
        text.setEnd(el.firstChild!, at + word.length);
        at += word.length + 1;
        const lines = [...text.getClientRects()];
        const { left, right, top, height } = lines[0];
        const own = el.closest("[data-event]");
        return (
          lines.length === 1 &&
          [left + 1, right - 1].every(
            (x) =>
              document
                .elementFromPoint(x, top + height / 2)
                ?.closest("[data-event]") === own,
          )
        );
      }).length;
    });
    expect(seen, label).toBeGreaterThanOrEqual(2);
  }
});

test("free times: one tab stop, arrows, Enter; and an event is chosen", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "choose");
  await expect(page.locator("[data-cell][tabindex='0']")).toHaveCount(1);
  await page.locator("[id^='diary-'][id$='-slot-2027-03-10-480']").focus();
  await page.keyboard.press("ArrowUp");
  await expect(
    page.locator("[id^='diary-'][id$='-slot-2027-03-10-450']"),
  ).toBeFocused();
  await expect(page.locator("[data-cell][tabindex='0']")).toHaveCount(1);
  await page.keyboard.press("Enter");
  await expect(page.getByText("A new event was added.")).toBeVisible();
  await expect(
    page.locator("[id^='diary-'][id$='-slot-2027-03-10-450']"),
  ).toBeFocused();
  await expect(event(page, "new-10")).toHaveAttribute(
    "data-start",
    "2027-03-10T07:30:00",
  );
  // Another event lies over its middle; its title is free.
  await event(page, "call").getByText("Call the bank", { exact: true }).click();
  await expect(page.getByText("Chosen: Call the bank")).toBeVisible();
});

test("an event goes to another time and day by pointer", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "move");
  const from = await middle(event(page, "order"));
  const day = (await page
    .locator("[id^='diary-'][id$='-time-2027-03-09']")
    .boundingBox())!;
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 10, from.y + 10, { steps: 3 });
  // One day on and an hour later.
  await page.mouse.move(day.x + day.width / 2, from.y + 64, { steps: 8 });
  await expect(page.locator("[data-ghost]")).toContainText("11:00 – 12:30");
  await page.mouse.up();
  await expect(event(page, "order")).toHaveAttribute(
    "data-start",
    "2027-03-09T11:00:00",
  );
  await expect(event(page, "order")).toHaveAttribute(
    "data-end",
    "2027-03-09T12:30:00",
  );
  await expect(status(page)).toHaveText(
    "Order the seed moved to Tuesday 9 March, 11:00 – 12:30.",
  );
  await expect(page.locator("[data-ghost], [data-spot]")).toHaveCount(0);

  // Into the row of whole days.
  const again = await middle(event(page, "order"));
  const whole = await middle(
    page.locator("[id^='diary-'][id$='-whole-2027-03-08']"),
  );
  await page.mouse.move(again.x, again.y);
  await page.mouse.down();
  await page.mouse.move(again.x, again.y - 20, { steps: 3 });
  await page.mouse.move(whole.x, whole.y, { steps: 8 });
  await page.mouse.up();
  await expect(event(page, "order")).toHaveAttribute(
    "data-start",
    "2027-03-08",
  );
});

test("Shift and the arrows move it, and it keeps the focus", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "move");
  await event(page, "order").focus();
  await page.keyboard.press("Shift+ArrowDown");
  await expect(event(page, "order")).toHaveAttribute(
    "data-start",
    "2027-03-08T10:15:00",
  );
  await page.keyboard.press("Shift+ArrowRight");
  await expect(event(page, "order")).toHaveAttribute(
    "data-start",
    "2027-03-09T10:15:00",
  );
  await expect(event(page, "order")).toBeFocused();
  await expect(status(page)).toHaveText(
    "Order the seed moved to Tuesday 9 March, 10:15 – 11:45.",
  );
});

test("a drop faster than a frame lands where it was let go", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "move");
  const from = await middle(event(page, "order"));
  const day = (await page
    .locator("[id^='diary-'][id$='-time-2027-03-09']")
    .boundingBox())!;
  await flick(event(page, "order"), {
    x: day.x + day.width / 2,
    y: from.y + 64,
  });
  await expect(event(page, "order")).toHaveAttribute(
    "data-start",
    "2027-03-09T11:00:00",
  );
});

test("a refused move goes back", async ({ page, gotoExample }) => {
  await gotoExample("event_calendar", "refused");
  const from = await middle(event(page, "order"));
  const sunday = await middle(
    page.locator("[id^='diary-'][id$='-day-2027-03-14']"),
  );
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 10, from.y, { steps: 3 });
  await page.mouse.move(sunday.x, sunday.y, { steps: 10 });
  await page.mouse.up();
  await expect(page.getByText("The office is closed on Sunday.")).toBeVisible();
  await expect(status(page)).toHaveText("Order the seed was not moved.");
  await expect(event(page, "order")).toHaveAttribute(
    "data-start",
    "2027-03-08T10:00:00",
  );
  await expect(page.locator("[data-ghost]")).toHaveCount(0);
  await expect(event(page, "order")).toHaveCSS("opacity", "1");
});

test("a drag survives patches of the server in the middle of it", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("event_calendar", "live");
  const from = await middle(event(page, "b"));
  const day = (await page
    .locator("[id^='diary-'][id$='-time-2027-03-11']")
    .boundingBox())!;
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 10, from.y + 5, { steps: 3 });
  await page.mouse.move(day.x + day.width / 2, from.y, { steps: 6 });
  const text = await event(page, "b").textContent();
  await serverTickWhileOpen(page, { ticks: 2 });
  expect(await event(page, "b").textContent()).not.toBe(text);
  await expect(page.locator("[data-ghost]")).toBeVisible();
  await expect(event(page, "b")).toHaveCSS("opacity", "0.35");
  await page.mouse.up();
  await expect(event(page, "b")).toHaveAttribute(
    "data-start",
    "2027-03-11T09:00:00",
  );
});

test("on a phone a day shows dots and opens", async ({ page, gotoExample }) => {
  test.slow();
  await page.setViewportSize({ width: 390, height: 800 });
  for (const example of [...EXAMPLES].reverse().concat("basic")) {
    await gotoExample("event_calendar", example);
    const width = await page.evaluate(
      () => document.documentElement.scrollWidth,
    );
    expect(width, example).toBeLessThanOrEqual(390);
  }
  await expect(event(page, "pay")).toBeHidden();
  await page.getByRole("button", { name: /^Monday 8 March/ }).click();
  await expect(title(page)).toHaveText("Monday 8 March 2027");
  await expect(event(page, "pay")).toBeVisible();
});

// -- The bar, the settings, and what a day has room for ---------------------------

test("a key chooses a view, and not while a person types", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "team");
  // Outside the calendar a key does nothing.
  await page.keyboard.press("w");
  await expect(title(page)).toHaveText("December 2026");
  await page.locator("#diary-team-today").focus();
  for (const [key, text] of [
    ["w", "27 Dec 2026 to 2 Jan 2027"],
    ["5", "29 Dec 2026 to 2 Jan 2027"],
    ["g", "Tuesday 29 December 2026"],
    ["a", "29 Dec 2026 to 27 Jan 2027"],
    ["m", "December 2026"],
  ]) {
    await page.keyboard.press(key);
    await expect(title(page)).toHaveText(text);
  }
  // From a day of the month, which the next view does not have.
  await page.locator("#diary-team-cell-2026-12-29").focus();
  await page.keyboard.press("d");
  await expect(title(page)).toHaveText("Tuesday 29 December 2026");
  await page.keyboard.press("m");
  await expect(title(page)).toHaveText("December 2026");
  await page.locator("#diary-team-settings").click();
  await page.locator("#diary-team-set-week_starts_on").focus();
  await page.keyboard.press("w");
  await page.keyboard.press("Escape");
  await expect(title(page)).toHaveText("December 2026");
});

test("the menu of views is under its button and goes by the arrows", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "team");
  const button = page.getByRole("button", { name: "View: Month" });
  await button.focus();
  await page.keyboard.press("Enter");
  const menu = page.getByRole("menu");
  await expect(menu).toBeVisible();
  await expect(page.getByRole("menuitemradio")).toHaveText([
    /Month\s+M/,
    /Week\s+W/,
    /Day\s+D/,
    /5 days\s+5/,
    /Agenda\s+A/,
    /Lanes\s+G/,
  ]);
  const month = page.getByRole("menuitemradio", { name: "Month" });
  await expect(month).toBeFocused();
  await expect(month).toHaveAttribute("aria-checked", "true");
  const at = (await button.boundingBox())!;
  await expect
    .poll(async () => {
      const box = (await menu.boundingBox())!;
      return [box.x - at.x, box.y - at.y - at.height].map(Math.round);
    })
    .toEqual([0, 4]);
  await page.keyboard.press("ArrowDown");
  await expect(page.getByRole("menuitemradio", { name: "Week" })).toBeFocused();
  await page.keyboard.press("End");
  await expect(
    page.getByRole("menuitemradio", { name: "Lanes" }),
  ).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(month).toBeFocused();
  await page.keyboard.press("Escape");
  await expect(menu).toBeHidden();
  await expect(button).toBeFocused();
});

test("a button that gets no focus from a press, as in Safari, has it afterwards", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "team");
  await page.evaluate(() =>
    document.addEventListener("mousedown", (e) => e.preventDefault()),
  );
  for (const button of [
    page.getByRole("button", { name: /^View:/ }),
    page.getByRole("button", { name: "Settings" }),
    title(page).getByRole("button"),
  ]) {
    await button.click();
    await expect(page.locator("[data-popup]:popover-open")).toHaveCount(1);
    await page.keyboard.press("Escape");
    await expect(page.locator("[data-popup]:popover-open")).toHaveCount(0);
    await expect(button).toBeFocused();
  }
});

test("the settings change one thing each, stay open, and can be reset", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "team");
  const weeks = page.locator("[data-week]");
  await page.getByRole("button", { name: "Settings" }).click();
  await page.getByRole("switch", { name: "Weekends" }).click();
  await expect(weeks.first().locator("[data-day]")).toHaveCount(5);
  await page.getByRole("switch", { name: "Week numbers" }).click();
  await expect(weeks.first()).toContainText("W49");
  await page.getByRole("switch", { name: "Weekends" }).click();
  await page.getByLabel("Week starts on").selectOption("Monday");
  await expect(weeks.first().locator("[data-day]").first()).toHaveAttribute(
    "data-day",
    "2026-11-30",
  );

  // The part of the settings stays the same when the server answers.
  await page.getByRole("tab", { name: "View" }).focus();
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("ArrowRight");
  const behaviour = page.getByRole("tab", { name: "Behaviour" });
  await expect(behaviour).toBeFocused();
  await expect(event(page, "meeting")).toHaveAttribute("data-movable", "");
  await page.getByRole("switch", { name: "Drag to move" }).click();
  await expect(event(page, "meeting")).not.toHaveAttribute("data-movable", "");
  await expect(behaviour).toHaveAttribute("aria-selected", "true");
  await expect(
    page.getByRole("switch", { name: "Drag to move" }),
  ).toBeVisible();

  await page.getByRole("tab", { name: "Region" }).click();
  await expect(event(page, "visit")).toContainText("3:00 PM");
  await page.getByLabel("Clock").selectOption("24 hours");
  await expect(event(page, "visit")).toContainText("15:00");
  await page.getByRole("button", { name: "Reset to defaults" }).click();
  await expect(weeks.first()).not.toContainText("W49");
  await expect(event(page, "meeting")).toHaveAttribute("data-movable", "");
  await page.keyboard.press("Escape");
  await expect(page.getByRole("button", { name: "Settings" })).toBeFocused();
});

test("a day shows what it has room for, and the rest opens beside it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "move");
  await choose(page, "Month");
  const more = page.locator("#diary-move-more-2027-03-10");
  const shown = page.locator("#diary-move-day-2027-03-10 li:not([hidden])");
  const count = async () => Number((await more.innerText()).match(/\d+/)?.[0]);
  await expect(more).toBeVisible();
  const before = await count();
  const lines = await shown.count();
  // Twice as high, all of them are there.
  await page
    .locator("#diary-move")
    .evaluate((el) => (el.style.height = "1400px"));
  await expect(more).toBeHidden();
  await expect(shown).toHaveCount(lines + before);
  await page.locator("#diary-move").evaluate((el) => (el.style.height = ""));
  await expect(more).toBeVisible();

  await more.click();
  const rest = page.getByRole("dialog", { name: "Wednesday 10 March" });
  await expect(rest.locator("[data-event]")).toHaveCount(before);
  // None of it is cut off by an event of the next days.
  await settled(rest);
  const box = (await more.boundingBox())!;
  const popup = (await rest.boundingBox())!;
  expect(Math.abs(popup.x - box.x)).toBeLessThan(2);

  // From there an event goes to another day.
  await drag(
    page,
    rest.locator("[data-event=stock]"),
    await middle(page.locator("#diary-move-day-2027-03-17")),
  );
  await expect(event(page, "stock")).toHaveAttribute(
    "data-start",
    "2027-03-17T10:30:00",
  );
  await expect(rest).toBeHidden();
  await expect(page.locator("[data-ghost], [data-spot]")).toHaveCount(0);
});

// -- Go to a date, hints, loading, hours ------------------------------------------

test("the title opens a month to go to a date from, by pointer and keys", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "team");
  const button = title(page).getByRole("button");
  const dates = page.getByRole("dialog", { name: "Go to a date" });
  await button.click();
  await expect(dates).toBeVisible();
  await settled(dates);
  const at = (await button.boundingBox())!;
  const box = (await dates.boundingBox())!;
  expect(Math.round(box.y - at.y - at.height)).toBe(4);
  await dates.getByRole("gridcell", { name: /December 14, 2026/ }).click();
  await expect(dates).toBeHidden();
  await expect(title(page)).toHaveText("December 2026");
  await expect(button).toBeFocused();

  // The view stays, and the chosen day is where the keys begin.
  await page.keyboard.press("d");
  await expect(title(page)).toHaveText("Monday 14 December 2026");
  await button.focus();
  await page.keyboard.press("Enter");
  await expect(dates).toBeVisible();
  await expect
    .poll(() => dates.evaluate((el) => el.contains(document.activeElement)))
    .toBe(true);
  await page.keyboard.press("PageDown");
  await page.keyboard.press("Enter");
  await expect(title(page)).toHaveText("Thursday 14 January 2027");
  await expect(dates).toBeHidden();

  // Escape leaves everything as it was.
  await button.click();
  await page.keyboard.press("Escape");
  await expect(dates).toBeHidden();
  await expect(title(page)).toHaveText("Thursday 14 January 2027");
});

test("a hint under the arrows, and under an event that is cut off", async ({
  page,
  browserName,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1100, height: 760 });
  await gotoExample("event_calendar", "team");
  const hint = page.locator("#diary-team-hint");
  await page.getByRole("button", { name: "Next month" }).hover();
  await expect(hint).toHaveText("Next month");
  await expect(hint).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(hint).toBeHidden();

  await event(page, "plans").hover();
  await expect(hint).toBeVisible();
  await expect(hint).toContainText("Review the plans");
  await expect(hint).toContainText("Tuesday 29 December, 11:00 AM");
  await settled(hint);
  const box = (await hint.boundingBox())!;
  const at = (await event(page, "plans").boundingBox())!;
  expect(box.y).toBeGreaterThanOrEqual(at.y + at.height);
  // It goes when the event is taken hold of.
  await page.mouse.down();
  await expect(hint).toBeHidden();
  await page.mouse.up();

  // Nothing is cut off here, so there is nothing to add.
  await page.mouse.move(0, 0);
  await event(page, "fair").hover();
  await page.waitForTimeout(900);
  await expect(hint).toBeHidden();

  // With keys it is there at once.
  await page.getByRole("button", { name: "Previous month" }).focus();
  await page.keyboard.press(tabKey(browserName));
  await expect(hint).toHaveText("Next month");
  await expect(hint).toBeVisible();
});

test("the place of the events is held while they load", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "loading");
  const calendar = page.locator("#diary-loading");
  await expect(calendar).not.toHaveAttribute("aria-busy");
  await expect(page.locator("[data-event=standup]").first()).toBeVisible();
  // At one moment, because the wait is short.
  const waiting = page.waitForFunction(() => {
    const calendar = document.querySelector("#diary-loading")!;
    return (
      calendar.getAttribute("aria-busy") === "true" &&
      calendar.querySelector("[data-slot=skeleton]")?.checkVisibility() &&
      document.querySelector("#diary-loading-loading")!.textContent!.trim() ===
        "Loading"
    );
  });
  await page.getByRole("button", { name: "Next month" }).click();
  await waiting;
  await expect(calendar).not.toHaveAttribute("aria-busy");
  await expect(calendar.locator("[data-slot=skeleton]")).toHaveCount(0);
  // The last day of April, which has no 31st.
  await expect(event(page, "pay")).toHaveCount(0);
  await expect(
    page.locator("#diary-loading-day-2027-04-30 [data-event=pay]"),
  ).toBeVisible();
});

test("the hours and the steps are settings", async ({ page, gotoExample }) => {
  await gotoExample("event_calendar", "team");
  await choose(page, "Day");
  const day = page.locator("[data-from][role=group]");
  await page.getByRole("button", { name: "Settings" }).click();
  await page.getByRole("tab", { name: "Hours" }).click();
  await page.getByLabel("Day begins at").selectOption("8:00 AM");
  await expect(day).toHaveAttribute("data-from", "480");
  await page.getByLabel("Day ends at").selectOption("6:00 PM");
  await expect(day).toHaveAttribute("data-to", "1080");
  await page.getByLabel("Length of a free time").selectOption("1 hour");
  await expect(page.locator("[data-cell]")).toHaveCount(10);
  await page.getByLabel("Moves in steps of").selectOption("30 minutes");
  await expect(page.locator("[data-step='30']").first()).toBeAttached();
  await page.keyboard.press("Escape");
  await event(page, "plans").focus();
  await page.keyboard.press("Shift+ArrowDown");
  await expect(event(page, "plans")).toHaveAttribute(
    "data-start",
    "2026-12-29T11:30:00",
  );
});

// -- Longer and shorter, and new ones by dragging ----------------------------------

const pull = async (page: Page, grip: Locator, x: number, y: number) => {
  await still(grip); // The hours slide in; a hover before that scrolls them.
  await grip.hover();
  const at = await middle(grip);
  await page.mouse.down();
  await page.mouse.move(at.x + x / 2, at.y + y / 2, { steps: 4 });
  await page.mouse.move(at.x + x, at.y + y, { steps: 6 });
};

test("both ends of an event are dragged", async ({ page, gotoExample }) => {
  await gotoExample("event_calendar", "move");
  const order = event(page, "order");
  await pull(page, order.locator("[data-resize=end]"), 0, 64);
  await expect(page.locator("[data-spot]")).toHaveText("10:00 – 12:30");
  await page.mouse.up();
  await expect(order).toHaveAttribute("data-end", "2027-03-08T12:30:00");
  await expect(order).toHaveAttribute("data-start", "2027-03-08T10:00:00");
  await expect(status(page)).toHaveText(
    "Order the seed is now Monday 8 March, 10:00 – 12:30.",
  );
  await pull(page, order.locator("[data-resize=start]"), 0, -64);
  await page.mouse.up();
  await expect(order).toHaveAttribute("data-start", "2027-03-08T09:00:00");
  // Never past its other end.
  await pull(page, order.locator("[data-resize=start]"), 0, 330);
  await page.mouse.up();
  await expect(order).toHaveAttribute("data-start", "2027-03-08T12:15:00");
  await expect(order).toHaveAttribute("data-end", "2027-03-08T12:30:00");
});

test("a bar of the month is stretched over more days, and Escape leaves it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "projects");
  const bar = event(page, "drawings");
  const day = (await page
    .locator("#diary-projects-day-2026-12-31")
    .boundingBox())!;
  await pull(page, bar.locator("[data-resize=end]"), day.width, 0);
  await page.keyboard.press("Escape");
  await expect(page.locator("[data-spot]")).toHaveCount(0);
  await page.mouse.up();
  await expect(bar).toHaveAttribute("data-end", "2026-12-31");
  await pull(page, bar.locator("[data-resize=end]"), day.width, 0);
  await page.mouse.up();
  await expect(bar).toHaveAttribute("data-end", "2027-01-01");
  await expect(bar).toHaveAttribute("data-start", "2026-12-29");
});

test("the ends move by keys too", async ({ page, gotoExample }) => {
  await gotoExample("event_calendar", "move");
  const order = event(page, "order");
  await order.focus();
  await page.keyboard.press("Alt+Shift+ArrowDown");
  await expect(order).toHaveAttribute("data-end", "2027-03-08T11:45:00");
  await page.keyboard.press("Control+Shift+ArrowUp");
  await expect(order).toHaveAttribute("data-start", "2027-03-08T09:45:00");
  await expect(order).toHaveAttribute("data-end", "2027-03-08T11:45:00");
  await expect(order).toBeFocused();
  const fair = event(page, "fair");
  await fair.focus();
  await page.keyboard.press("Alt+Shift+ArrowRight");
  await expect(fair).toHaveAttribute("data-end", "2027-03-12");
  await page.keyboard.press("Control+Shift+ArrowRight");
  await expect(fair).toHaveAttribute("data-start", "2027-03-10");
});

test("dragging over free time makes an event, and not over a taken one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "appointments");
  const slot = (minute: number) =>
    page.locator(`#diary-appointments-slot-2026-12-29-${minute}`);
  await slot(720).hover();
  await page.mouse.down();
  // Through three more quarters of an hour of 16 pixels.
  const at = await middle(slot(720));
  await page.mouse.move(at.x, at.y + 20, { steps: 3 });
  await page.mouse.move(at.x, at.y + 48, { steps: 3 });
  await expect(page.locator("[data-spot]")).toHaveText("12:00 PM – 1:00 PM");
  await page.mouse.up();
  await expect(event(page, "new-4")).toHaveAttribute(
    "data-start",
    "2026-12-29T12:00:00",
  );
  await expect(event(page, "new-4")).toHaveAttribute(
    "data-end",
    "2026-12-29T13:00:00",
  );

  await slot(795).hover();
  await page.mouse.down();
  await page.mouse.move(at.x, at.y + 100, { steps: 3 });
  await page.mouse.move(at.x, at.y + 150, { steps: 3 });
  await expect(page.locator("[data-spot]")).toHaveText("This time is taken");
  await page.mouse.up();
  await expect(status(page)).toHaveText("This time is taken");
  await expect(page.locator("[data-spot]")).toHaveCount(0);
  await expect(event(page, "new-5")).toHaveCount(0);
});

test("Shift and the arrows take several free times, and Enter sends them", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "appointments");
  await page.locator("#diary-appointments-slot-2026-12-29-720").focus();
  await page.keyboard.press("Shift+ArrowDown");
  await page.keyboard.press("Shift+ArrowDown");
  await expect(page.locator("[data-spot]")).toHaveText("12:00 PM – 12:45 PM");
  await expect(status(page)).toHaveText(/29 December, 12:00 PM – 12:45 PM$/);
  await page.keyboard.press("Escape");
  await expect(page.locator("[data-spot]")).toHaveCount(0);
  await page.keyboard.press("Shift+ArrowUp");
  await page.keyboard.press("Enter");
  await expect(event(page, "new-4")).toHaveAttribute(
    "data-start",
    "2026-12-29T12:15:00",
  );
  await expect(event(page, "new-4")).toHaveAttribute(
    "data-end",
    "2026-12-29T12:45:00",
  );
});

test("days of the month are dragged over, and the plus begins one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "team");
  const from = await middle(page.locator("#diary-team-day-2026-12-08"));
  const to = await middle(page.locator("#diary-team-day-2026-12-10"));
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(to.x, to.y, { steps: 8 });
  await page.mouse.up();
  await expect(event(page, "new-8")).toHaveAttribute(
    "data-start",
    "2026-12-08",
  );
  await expect(event(page, "new-8")).toHaveAttribute("data-end", "2026-12-10");

  await gotoExample("event_calendar", "add");
  await page.locator("#diary-add-day-2026-12-16").hover();
  await page
    .getByRole("button", { name: "Add an event on Wednesday 16 December" })
    .click();
  const dialog = page.getByRole("dialog", { name: "Add event" });
  await expect(dialog).toBeVisible();
  await expect(dialog.getByLabel("Day")).toHaveValue("2026-12-16");
  await dialog.getByLabel("Name").fill("Order the seed");
  await dialog.getByRole("button", { name: "Save" }).click();
  await expect(event(page, "new-6")).toHaveAttribute(
    "data-start",
    "2026-12-16T09:00:00",
  );
});

test("a time that is taken is refused, by pointer and by keys", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "rooms");
  const guest = event(page, "d");
  const other = await middle(page.locator("#diary-rooms-time-2026-12-29-102"));
  const from = await middle(guest);
  await drag(page, guest, { x: other.x, y: from.y }, false);
  await expect(page.locator("[data-ghost]")).toContainText(
    "This time is taken",
  );
  await page.mouse.up();
  await expect(guest).toHaveAttribute("data-lane", "101");
  await expect(status(page)).toHaveText("This time is taken");
  await expect(page.locator("[data-ghost]")).toHaveCount(0);
  await guest.focus();
  await page.keyboard.press("Shift+ArrowRight");
  await expect(guest).toHaveAttribute("data-lane", "101");
  await page.keyboard.press("Shift+ArrowDown");
  await expect(guest).toHaveAttribute("data-start", "2026-12-29T14:15:00");
});

// -- Events that repeat, lanes, time zones --------------------------------------

const series = (page: Page, value: string, day: string) =>
  page.locator(`#diary-repeating-event-${value}-${day}-0`);
const drag = async (
  page: Page,
  el: Locator,
  to: { x: number; y: number },
  drop = true,
) => {
  const from = await middle(el);
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + 10, from.y + 5, { steps: 3 });
  await page.mouse.move(to.x, to.y, { steps: 8 });
  if (drop) await page.mouse.up();
};
const lane = (page: Page, value: string) =>
  page.locator(`#diary-lanes-time-2027-03-10-${value}`);

test("a series is asked about: this one, or all", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "repeating");
  await expect(series(page, "standup", "2027-03-15")).toContainText("Repeats");
  await expect(
    series(page, "standup", "2027-03-15").locator("svg"),
  ).toBeVisible();
  await expect(series(page, "standup", "2027-03-18")).toHaveCount(0);

  // Another day of the same series does not move with it.
  const friday = page.locator("#diary-repeating-day-2027-03-12");
  await drag(page, series(page, "standup", "2027-03-11"), await middle(friday));
  await expect(
    page.getByRole("button", { name: "Only this one" }),
  ).toBeFocused();
  await expect(series(page, "standup", "2027-03-11")).toHaveAttribute(
    "data-start",
    "2027-03-11T08:30:00",
  );
  await expect(page.locator("[data-ghost]")).toHaveCount(0);
  await page.keyboard.press("Enter");
  await expect(series(page, "standup", "2027-03-11")).toHaveAttribute(
    "data-start",
    "2027-03-12T08:30:00",
  );
  await expect(series(page, "standup", "2027-03-25")).toHaveAttribute(
    "data-start",
    "2027-03-25T08:30:00",
  );

  // With keys, and all of them: the days have new names.
  await series(page, "standup", "2027-03-22").focus();
  await page.keyboard.press("Shift+ArrowRight");
  await page.getByRole("button", { name: "All of them" }).click();
  await expect(series(page, "standup", "2027-03-23")).toHaveAttribute(
    "data-start",
    "2027-03-23T08:30:00",
  );
  await expect(series(page, "standup", "2027-03-26")).toHaveCount(1);
  await expect(series(page, "standup", "2027-03-22")).toHaveCount(0);
});

test("an event goes to another lane by pointer, and a lane refuses", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "lanes");
  await expect(lane(page, "hall")).toHaveAccessibleName(
    "Hall, Wednesday 10 March",
  );
  const from = await middle(event(page, "standup"));
  const store = await middle(lane(page, "store"));
  await drag(page, event(page, "standup"), { x: store.x, y: from.y });
  await expect(event(page, "standup")).toHaveAttribute("data-lane", "store");
  await expect(event(page, "standup")).toHaveAttribute(
    "data-start",
    "2027-03-10T08:30:00",
  );
  await expect(status(page)).toHaveText(
    "Morning meeting moved to Store room, Wednesday 10 March, 08:30 – 09:00.",
  );

  const kitchen = await middle(lane(page, "kitchen"));
  await drag(page, event(page, "standup"), { x: kitchen.x, y: from.y });
  await expect(page.getByText("The kitchen is closed today.")).toBeVisible();
  await expect(status(page)).toHaveText("Morning meeting was not moved.");
  await expect(event(page, "standup")).toHaveAttribute("data-lane", "store");
  await expect(page.locator("[data-ghost]")).toHaveCount(0);
});

test("Shift and the arrows go from lane to lane, and stop at the edge", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await gotoExample("event_calendar", "lanes");
  const one = event(page, "standup");
  await one.focus();
  await page.keyboard.press("Shift+ArrowLeft");
  await expect(one).toHaveAttribute("data-lane", "hall");
  await page.keyboard.press("Shift+ArrowLeft");
  await expect(one).toHaveAttribute("data-lane", "hall");
  await expect(one).toHaveAttribute("data-start", "2027-03-10T08:30:00");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(one).toHaveAttribute("data-lane", "meeting");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(one).toHaveAttribute("data-lane", "store");
  await expect(one).toBeFocused();
  // The third lane was off the screen; now all of the event can be seen, beside the hours.
  const hours = (await page.locator("[data-scroll-to]").boundingBox())!;
  const gutter = (await page.locator("[data-gutter]").boundingBox())!;
  expect(Math.abs(gutter.x - hours.x)).toBeLessThan(3);
  await expect
    .poll(async () => {
      const box = (await one.boundingBox())!;
      return (
        box.x >= gutter.x + gutter.width - 1 &&
        box.x + box.width <= hours.x + hours.width + 1
      );
    })
    .toBe(true);
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(390);
});

test("a finger holds an event and takes it to another lane", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await gotoExample("event_calendar", "lanes");
  const one = event(page, "standup");
  await one.scrollIntoViewIfNeeded();
  const from = await middle(one);
  const hall = await middle(lane(page, "hall"));
  const touch = (type: string, x: number, y: number) =>
    one.evaluate(
      (el, [type, x, y]) =>
        el.dispatchEvent(
          new PointerEvent(type as string, {
            bubbles: true,
            cancelable: true,
            pointerId: 7,
            pointerType: "touch",
            isPrimary: true,
            button: type === "pointermove" ? -1 : 0,
            clientX: x as number,
            clientY: y as number,
          }),
        ),
      [type, x, y] as const,
    );
  await touch("pointerdown", from.x, from.y);
  await expect(page.locator("[data-ghost]")).toBeVisible();
  const to = Math.max(hall.box.x + hall.box.width - 20, 120);
  await touch("pointermove", to, from.y);
  await touch("pointerup", to, from.y);
  await expect(one).toHaveAttribute("data-lane", "hall");
});

test("free times go from lane to lane, and a new event is in the lane", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "lanes");
  await page.locator("#diary-lanes-slot-2027-03-10-hall-480").focus();
  await page.keyboard.press("ArrowRight");
  await expect(
    page.locator("#diary-lanes-slot-2027-03-10-meeting-480"),
  ).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(event(page, "new-5")).toHaveAttribute("data-lane", "meeting");
});

test("in a week the lanes go on into the next day", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "lanes_week");
  const visit = event(page, "visit");
  await visit.focus();
  await page.keyboard.press("Shift+ArrowRight");
  await expect(visit).toHaveAttribute("data-lane", "lorry");
  await expect(visit).toHaveAttribute("data-start", "2027-03-08T09:00:00");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(visit).toHaveAttribute("data-lane", "van");
  await expect(visit).toHaveAttribute("data-start", "2027-03-09T09:00:00");
});

test("the same moment has another time in another zone, and a move keeps it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("event_calendar", "time_zone");
  const call = event(page, "call");
  await expect(call).toHaveAttribute("data-start", "2027-03-10T11:00:00");
  await call.focus();
  await page.keyboard.press("Shift+ArrowDown");
  await expect(call).toHaveAttribute("data-start", "2027-03-10T11:15:00");
  await page.getByRole("button", { name: "Kolkata" }).click();
  await expect(call).toHaveAttribute("data-start", "2027-03-10T13:45:00");
  await expect(page.locator("[data-slot=event-calendar-zone]")).toHaveText(
    "IST",
  );
  await expect(
    page.locator("#diary-time-zone-event-standup-2027-03-08-0"),
  ).toHaveAttribute("data-start", "2027-03-08T11:00:00");
});
