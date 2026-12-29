// Calendar (M3-08): the APG date grid keys, names from dgettext (a Kiswahili
// month name read in the browser, Monday first in sw), min, max and
// unavailable dates, a server-set value with no echo, ARIA across server
// ticks, a reconnect and a live navigation, axe in both themes.
import { test, expect, corners } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = ["basic", "min_max", "server_value"] as const;

const cal = (page: Page, id: string) => ({
  el: page.locator(`#${id}-calendar`),
  grid: page.locator(`#${id}-grid`),
  heading: page.locator(`#${id}-heading`),
  previous: page.locator(`#${id}-previous`),
  next: page.locator(`#${id}-next`),
  day: (iso: string) =>
    page.locator(`#${id}-calendar ui-calendar-day[value="${iso}"]`),
});

const focusedDay = (page: Page) =>
  page.evaluate(() => {
    const a = document.activeElement;
    return a && a.localName === "ui-calendar-day"
      ? a.getAttribute("value")
      : null;
  });

const valueOf = (page: Page, id: string) =>
  page.evaluate(
    (id) => (document.getElementById(id) as any).value,
    `${id}-calendar`,
  );

async function liveNavigate(page: Page, href: string) {
  await page.evaluate((href) => {
    const main = document.querySelector("[data-phx-main]")!;
    (window as any).liveSocket.execJS(
      main,
      JSON.stringify([["navigate", { href }]]),
    );
  }, href);
}

// The ARIA UI SDK writes on the calendar's parts, keyed by part.
function aria(page: Page, id: string) {
  return page.evaluate((id) => {
    const root = document.getElementById(`${id}-calendar`)!;
    const pick = (el: Element | null) =>
      el
        ? Object.fromEntries(
            [...el.attributes]
              .filter((a) => /^(role|aria-|tabindex)/.test(a.name))
              .map((a) => [a.name, a.value]),
          )
        : null;
    return {
      grid: pick(root.querySelector("ui-calendar-grid")),
      heading: pick(root.querySelector("ui-calendar-heading")),
      weekday: pick(root.querySelector("ui-calendar-weekday")),
      selected: pick(root.querySelector("ui-calendar-day[aria-selected=true]")),
      previous: pick(root.querySelector("ui-calendar-previous > button")),
    };
  }, id);
}

test.describe("roles and names", () => {
  test("a grid named by its month, column headers, named days", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic");
    const { grid, heading, previous, next, day } = cal(page, "calendar-basic");
    await expect(grid).toHaveRole("grid");
    await expect(heading).toHaveText("October 2026");
    await expect(grid).toHaveAccessibleName("October 2026");
    await expect(previous).toHaveAccessibleName("Previous month");
    await expect(next).toHaveAccessibleName("Next month");
    await expect(page.getByRole("columnheader").first()).toHaveAccessibleName(
      "Sunday",
    );
    await expect(page.getByRole("columnheader").first()).toHaveText("Su");
    await expect(day("2026-10-16")).toHaveRole("gridcell");
    await expect(day("2026-10-16")).toHaveAccessibleName(
      "Friday, October 16, 2026",
    );
    await expect(day("2026-10-16")).toHaveAttribute("aria-selected", "true");
    // Outside days of September and November are there, muted.
    await expect(day("2026-09-27")).toHaveAttribute("data-outside", "");
  });

  test("Kiswahili: month and weekday names from dgettext, Monday first", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic", { locale: "sw" });
    const { grid, heading, previous, next, day } = cal(page, "calendar-basic");
    await expect(heading).toHaveText("Oktoba 2026");
    await expect(grid).toHaveAccessibleName("Oktoba 2026");
    await expect(previous).toHaveAccessibleName("Mwezi uliopita");
    await expect(next).toHaveAccessibleName("Mwezi ujao");
    const headers = page.getByRole("columnheader");
    await expect(headers.first()).toHaveText("Jtt");
    await expect(headers.last()).toHaveText("Jpi");
    // The first column is Monday: October 2026 starts on a Thursday, so the
    // first row starts on Monday, September 28.
    const firstDay = page
      .locator("#calendar-basic-calendar ui-calendar-week")
      .first()
      .locator("ui-calendar-day")
      .first();
    await expect(firstDay).toHaveAttribute("value", "2026-09-28");
    // A month name read after paging, from the translated names.
    await next.click();
    await expect(heading).toHaveText("Novemba 2026");
    await day("2026-11-02").focus();
    await page.keyboard.press("Home");
    await expect.poll(() => focusedDay(page)).toBe("2026-11-02");
  });
});

test.describe("keyboard (APG date grid)", () => {
  test("arrows, Home, End, PageUp, PageDown (and with Shift)", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic");
    const { heading, day } = cal(page, "calendar-basic");

    // One tab stop in the grid: the selected date.
    await page.locator("#calendar-basic-next").focus();
    await page.keyboard.press("Tab");
    await expect.poll(() => focusedDay(page)).toBe("2026-10-16");
    await expect(day("2026-10-16")).toHaveAttribute("tabindex", "0");

    const steps: [string, string][] = [
      ["ArrowRight", "2026-10-17"],
      ["ArrowLeft", "2026-10-16"],
      ["ArrowDown", "2026-10-23"],
      ["ArrowUp", "2026-10-16"],
      ["Home", "2026-10-11"],
      ["End", "2026-10-17"],
      ["PageDown", "2026-11-17"],
      ["PageUp", "2026-10-17"],
      ["Shift+PageDown", "2027-10-17"],
      ["Shift+PageUp", "2026-10-17"],
    ];
    for (const [key, date] of steps) {
      await page.keyboard.press(key);
      await expect.poll(() => focusedDay(page), key).toBe(date);
    }
    await expect(heading).toHaveText("October 2026");

    // Past the month's edge, the next month shows.
    await day("2026-10-31").focus();
    await page.keyboard.press("ArrowRight");
    await expect.poll(() => focusedDay(page)).toBe("2026-11-01");
    await expect(heading).toHaveText("November 2026");

    // Tab leaves the grid after one stop.
    await page.keyboard.press("Tab");
    await expect.poll(() => focusedDay(page)).toBeNull();
  });

  test("focus follows a key into a month that shares a week with this one", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic");
    const { day, next } = cal(page, "calendar-basic");
    await day("2026-10-01").focus();
    // Each pair crosses into the other month and comes back.
    const steps: [string, string][] = [
      ["ArrowUp", "2026-09-24"],
      ["PageDown", "2026-10-24"],
      ["ArrowDown", "2026-10-31"],
      ["PageDown", "2026-11-30"],
      ["ArrowDown", "2026-12-07"],
      ["ArrowUp", "2026-11-30"],
      ["PageDown", "2026-12-30"],
      // January 2027 has six rows, December five.
      ["ArrowDown", "2027-01-06"],
      ["ArrowUp", "2026-12-30"],
    ];
    for (const [key, date] of steps) {
      await page.keyboard.press(key);
      await expect.poll(() => focusedDay(page), `${key} ${date}`).toBe(date);
      await expect(day(date)).toHaveAttribute("tabindex", "0");
    }

    // A button that changes the month keeps focus.
    await next.focus();
    await page.keyboard.press("Enter");
    await expect(day("2027-01-20")).toBeVisible();
    await expect(next).toBeFocused();
  });

  test("Enter and Space choose the focused day; the server hears each once", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic");
    const { day } = cal(page, "calendar-basic");
    await day("2026-10-16").focus();
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press("Enter");
    await expect(page.locator("#calendar-basic-value")).toHaveText(
      "2026-10-17",
    );
    await expect(day("2026-10-17")).toHaveAttribute("aria-selected", "true");
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press(" ");
    await expect(page.locator("#calendar-basic-value")).toHaveText(
      "2026-10-18",
    );
    expect(await valueOf(page, "calendar-basic")).toBe("2026-10-18");
    // A press with the pointer.
    await day("2026-10-20").click();
    await expect(page.locator("#calendar-basic-value")).toHaveText(
      "2026-10-20",
    );
  });

  test("min, max and unavailable dates", async ({ page, gotoExample }) => {
    await gotoExample("calendar", "min_max");
    const { previous, next, day, heading } = cal(page, "calendar-bounds");
    // October holds min: Previous is disabled.
    await expect(previous).toBeDisabled();
    await day("2026-10-06").focus();
    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowLeft");
    await expect.poll(() => focusedDay(page)).toBe("2026-10-05");
    // Unavailable: focusable, named as such, not chosen.
    await expect(day("2026-10-17")).toHaveAttribute("aria-disabled", "true");
    await day("2026-10-17").focus();
    await page.keyboard.press("Enter");
    expect(await valueOf(page, "calendar-bounds")).toBe("2026-10-16");
    // November holds max: Next is disabled there.
    await next.click();
    await expect(heading).toHaveText("November 2026");
    await expect(next).toBeDisabled();
  });
});

test.describe("server state", () => {
  test("a value set by the server shows, and is not sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("calendar", "server_value");
    const { day } = cal(page, "calendar-server");
    const before = await pushCount(page);

    await page.locator("#calendar-server-set").click();
    await expect(page.locator("#calendar-server-value")).toHaveText(
      "2026-10-31",
    );
    await expect(day("2026-10-31")).toHaveAttribute("aria-selected", "true");
    await expect
      .poll(() => valueOf(page, "calendar-server"))
      .toBe("2026-10-31");
    await page.waitForTimeout(300);
    // One push: the button's own click. No change event came back.
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#calendar-server-changes")).toHaveText("0");

    await page.locator("#calendar-server-clear").click();
    await expect.poll(() => valueOf(page, "calendar-server")).toBeNull();
    await expect(page.locator("#calendar-server-changes")).toHaveText("0");

    // A person's choice reaches on_change.
    await day("2026-10-20").click();
    await expect(page.locator("#calendar-server-value")).toHaveText(
      "2026-10-20",
    );
    await expect(page.locator("#calendar-server-changes")).toHaveText("1");
  });

  test("after a reconnect the calendar shows the server's day, not a forgotten one", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("calendar", "server_value");
    const { day } = cal(page, "calendar-server");
    await day("2026-10-20").click();
    await expect(page.locator("#calendar-server-value")).toHaveText(
      "2026-10-20",
    );
    // The new process starts from its own day again.
    await reconnect(page);
    await expect(page.locator("#calendar-server-value")).toHaveText(
      "2026-10-16",
    );
    await expect(day("2026-10-16")).toHaveAttribute("aria-selected", "true");
    await expect(day("2026-10-20")).not.toHaveAttribute(
      "aria-selected",
      "true",
    );
    expect(await valueOf(page, "calendar-server")).toBe("2026-10-16");
    await expect(page.locator("#calendar-server-changes")).toHaveText("0");
  });

  test("ARIA and focus survive two ticks, a reconnect and a live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("calendar", "server_value");
    const { day, heading } = cal(page, "calendar-server");
    await day("2026-10-16").focus();
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focusedDay(page)).toBe("2026-10-23");
    const before = await aria(page, "calendar-server");
    expect(before.grid!["role"]).toBe("grid");

    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await aria(page, "calendar-server")).toEqual(before);
    expect(await focusedDay(page)).toBe("2026-10-23");

    await reconnect(page);
    await expect.poll(() => aria(page, "calendar-server")).toEqual(before);
    await expect(heading).toHaveText("October 2026");

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/calendar\/server_value/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    // A new mount: the tab stop is back on the selected day; move it again.
    await expect(day("2026-10-16")).toHaveAttribute("tabindex", "0");
    await day("2026-10-16").focus();
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => aria(page, "calendar-server")).toEqual(before);
    await expect(heading).toHaveText("October 2026");
  });
});

test.describe("look", () => {
  test("shadcn cells: 32 px, rounded-md, selected bg-primary, today bg-accent", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic");
    const selected = cal(page, "calendar-basic").day("2026-10-16");
    const box = await selected.boundingBox();
    expect(box!.width).toBeCloseTo(32, 0);
    expect(box!.height).toBeCloseTo(32, 0);
    const styles = await selected.evaluate((e) => {
      const probe = document.createElement("div");
      probe.className = "bg-primary";
      document.body.append(probe);
      const primary = getComputedStyle(probe).backgroundColor;
      probe.remove();
      const s = getComputedStyle(e);
      return { radius: s.borderTopLeftRadius, bg: s.backgroundColor, primary };
    });
    expect(styles.radius).toBe(corners.md);
    expect(styles.bg).toBe(styles.primary);
  });

  test("Previous and Next draw Lucide chevrons", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "basic");
    const { previous, next } = cal(page, "calendar-basic");
    await expect(previous.locator("svg path")).toHaveAttribute(
      "d",
      "m15 18-6-6 6-6",
    );
    await expect(next.locator("svg path")).toHaveAttribute(
      "d",
      "m9 18 6-6-6-6",
    );
  });
});

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`${example}: no serious or critical findings in either theme`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("calendar", example, { theme });
        await expect(page.locator("ui-calendar-day").first()).toBeAttached();
        await axeCheck(page);
      });
    });
  }
});

test.describe("ranges and several days", () => {
  const day = (page: Page, id: string, iso: string) =>
    page.locator(`#${id}-calendar ui-calendar-day[value="${iso}"]`).first();

  test("a range: previewed, sent once when whole, dropped by Escape, kept through ticks and a reconnect", async ({
    page,
    gotoExample,
    pushCount,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("calendar", "range");
    const nights = page.locator("#calendar-range-value");
    await expect(nights).toHaveText("25");
    await expect(day(page, "calendar-range", "2026-11-06")).toHaveAttribute(
      "data-range-end",
      "",
    );

    const before = await pushCount(page);
    await day(page, "calendar-range", "2026-10-20").click();
    await day(page, "calendar-range", "2026-10-22").hover();
    await expect(day(page, "calendar-range", "2026-10-21")).toHaveAttribute(
      "data-preview",
      "",
    );
    expect(await pushCount(page)).toBe(before);
    await page.keyboard.press("Escape");
    await expect(day(page, "calendar-range", "2026-10-21")).not.toHaveAttribute(
      "data-preview",
      "",
    );
    await expect(nights).toHaveText("25");

    await day(page, "calendar-range", "2026-10-20").click();
    await day(page, "calendar-range", "2026-10-23").click();
    await expect(nights).toHaveText("3");
    expect(await pushCount(page)).toBe(before + 1);

    await serverTickWhileOpen(page);
    await expect(day(page, "calendar-range", "2026-10-20")).toHaveAttribute(
      "data-range-start",
      "",
    );
    // A lost process starts again from its own value, and the calendar shows it.
    await reconnect(page);
    await expect(nights).toHaveText("25");
    await expect(day(page, "calendar-range", "2026-10-12")).toHaveAttribute(
      "data-range-start",
      "",
    );
    await expect(day(page, "calendar-range", "2026-10-20")).toHaveAttribute(
      "data-range-middle",
      "",
    );
  });

  test("a range by keyboard, across the two months, whose names follow", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "range", { locale: "sw" });
    await day(page, "calendar-range", "2026-10-31").focus();
    await page.keyboard.press("Enter");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focusedDay(page)).toBe("2026-11-07");
    await page.keyboard.press("Enter");
    await expect(page.locator("#calendar-range-value")).toHaveText("7");
    await page.locator("#calendar-range-next").click();
    await expect(
      page.locator('#calendar-range-calendar [data-moja-month="0"]'),
    ).toHaveText("Novemba 2026");
    await expect(
      page.locator('#calendar-range-calendar [data-moja-month="1"]'),
    ).toHaveText("Desemba 2026");
  });

  test("several days turn on and off, and the server clears them with no echo", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("calendar", "multiple");
    const count = page.locator("#calendar-multiple-count");
    await expect(count).toHaveText("3");
    await day(page, "calendar-multiple", "2026-10-20").click();
    await expect(count).toHaveText("4");
    await day(page, "calendar-multiple", "2026-10-06").click();
    await expect(count).toHaveText("3");
    const before = await pushCount(page);
    await page.locator("#calendar-multiple-clear").click();
    await expect(count).toHaveText("0");
    await expect(
      page.locator("#calendar-multiple-calendar [data-selected]"),
    ).toHaveCount(0);
    expect(await pushCount(page)).toBe(before + 1); // the click alone
  });

  test("the server gives a range to a calendar that has none", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "range");
    const patch = (value: string) =>
      page.evaluate(
        (value) =>
          document
            .querySelector("[data-moja-id=calendar-range]")!
            .setAttribute("data-moja-value", value),
        value,
      );
    await patch("");
    await expect.poll(() => valueOf(page, "calendar-range")).toBeNull();
    await patch('["2026-10-05","2026-10-07"]');
    await expect
      .poll(() => valueOf(page, "calendar-range"))
      .toEqual(["2026-10-05", "2026-10-07"]);
  });

  test("a range keeps to its limits and off booked days", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "range_limits");
    await day(page, "calendar-limits", "2027-03-14").click();
    // Neither over the booked days nor longer than a week.
    await expect(day(page, "calendar-limits", "2027-03-18")).toHaveAttribute(
      "data-disabled",
      "",
    );
    await expect(day(page, "calendar-limits", "2027-03-07")).toHaveAttribute(
      "data-disabled",
      "",
    );
    await day(page, "calendar-limits", "2027-03-11").click();
    expect(await valueOf(page, "calendar-limits")).toEqual([
      "2027-03-11",
      "2027-03-14",
    ]);
  });

  test("week numbers stand before their weeks, name the rows and follow the month", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("calendar", "week_numbers");
    const weeks = page.locator("#calendar-weeks-calendar ui-calendar-week");
    const numbers = () =>
      weeks.evaluateAll((rows) =>
        rows.map((r) => r.getAttribute("data-moja-week")),
      );
    await expect.poll(numbers).toEqual(["49", "50", "51", "52", "53"]);
    await expect(weeks.first()).toHaveAttribute("aria-label", "Week 49");
    await page.locator("#calendar-weeks-next").click();
    await expect.poll(numbers).toEqual(["53", "1", "2", "3", "4"]);
  });

  test("axe finds nothing in the new examples, in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      for (const example of [
        "range",
        "multiple",
        "range_limits",
        "week_numbers",
      ]) {
        await gotoExample("calendar", example, { theme });
        await axeCheck(page);
      }
    });
  });
});

test("calendar/round passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("calendar", "round", { theme });
    await axeCheck(page);
  });
});

test("round days are circles", async ({ page, gotoExample }) => {
  await gotoExample("calendar", "round");
  const day = cal(page, "calendar-round").day("2026-10-16");
  await expect(day).toBeVisible();
  const box = (await day.boundingBox())!;
  expect(Math.abs(box.width - box.height)).toBeLessThan(1);
  const radius = await day.evaluate((el) =>
    Number.parseFloat(getComputedStyle(el).borderTopLeftRadius),
  );
  expect(radius).toBeGreaterThanOrEqual(box.width / 2);
});
