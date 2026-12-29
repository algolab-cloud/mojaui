// Date picker (M3-08): the APG date picker dialog (Enter and Space on the
// trigger, the grid keys inside, Escape, focus return), the form wiring (the
// hidden input, phx-change, errors after used_input?), presets, a server-set
// value with no echo, open across server patches, ARIA across a reconnect and
// a live navigation, Kiswahili, shadcn's geometry (the trigger is an input's
// box; the popup start-aligned 4 px below it), axe open and closed in both
// themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = ["basic", "form", "presets", "server_value"] as const;

const dp = (page: Page, id: string) => ({
  trigger: page.locator(`button#${id}`),
  label: page.locator(`button#${id} [data-moja-date-label]`),
  content: page.locator(`#${id}-content`),
  input: page.locator(`#${id}-input`),
  heading: page.locator(`#${id}-heading`),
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

// Dates in the browser's time zone, as the calendar sees them.
const todayPlus = (page: Page, days: number) =>
  page.evaluate((days) => {
    const d = new Date();
    d.setDate(d.getDate() + days);
    const pad = (n: number) => String(n).padStart(2, "0");
    return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  }, days);

const calendarValue = (page: Page, id: string) =>
  page.evaluate(
    (id) => (document.getElementById(id) as any).value,
    `${id}-calendar`,
  );

// Wait until the open popup has finished its opening transition, so axe
// measures its colours at full opacity.
async function settled(page: Page) {
  await expect
    .poll(() =>
      page.evaluate(() => {
        const c = document.querySelector(
          "[data-moja-date-picker] ui-popover-content[data-open]",
        );
        if (!c || c.hasAttribute("data-starting-style")) return false;
        const s = getComputedStyle(c);
        return s.opacity === "1" && (s.scale === "none" || s.scale === "1");
      }),
    )
    .toBe(true);
}

async function liveNavigate(page: Page, href: string) {
  await page.evaluate((href) => {
    const main = document.querySelector("[data-phx-main]")!;
    (window as any).liveSocket.execJS(
      main,
      JSON.stringify([["navigate", { href }]]),
    );
  }, href);
}

function aria(page: Page, id: string) {
  return page.evaluate((id) => {
    const pick = (el: Element | null) =>
      el
        ? Object.fromEntries(
            [...el.attributes]
              .filter((a) => /^(role|aria-|tabindex)/.test(a.name))
              .map((a) => [a.name, a.value]),
          )
        : null;
    return {
      trigger: pick(document.querySelector(`button#${id}`)),
      content: pick(document.getElementById(`${id}-content`)),
      grid: pick(document.getElementById(`${id}-grid`)),
    };
  }, id);
}

test.describe("keyboard (APG date picker dialog)", () => {
  test("roles; Enter opens on today; Escape closes and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "basic");
    const { trigger, content, label } = dp(page, "date-picker-basic");
    await expect(trigger).toHaveAccessibleName("Due date Pick a date");
    await expect(trigger).toHaveAttribute("aria-haspopup", "dialog");
    await expect(trigger).toHaveAttribute("aria-expanded", "false");
    await expect(label).toHaveText("Pick a date");

    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect(content).toBeVisible();
    await expect(content).toHaveRole("dialog");
    await expect(trigger).toHaveAttribute("aria-expanded", "true");
    const today = await todayPlus(page, 0);
    await expect.poll(() => focusedDay(page)).toBe(today);

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
    await expect(label).toHaveText("Pick a date");
    await expect(page.locator("#date-picker-basic-changes")).toHaveText("0");
  });

  test("Space opens; the grid keys move; Enter chooses, closes and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, content, label, input, heading } = dp(
      page,
      "date-picker-server",
    );
    await expect(label).toHaveText("October 16, 2026");
    await trigger.focus();
    await page.keyboard.press("Space");
    await expect(content).toBeVisible();
    // The chosen date holds the focus.
    await expect.poll(() => focusedDay(page)).toBe("2026-10-16");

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

    await page.keyboard.press("Enter");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
    await expect(label).toHaveText("October 17, 2026");
    await expect(input).toHaveValue("2026-10-17");
    await expect(page.locator("#date-picker-server-value")).toHaveText(
      "2026-10-17",
    );
    await expect(page.locator("#date-picker-server-changes")).toHaveText("1");

    // Space on a day chooses it too.
    await page.keyboard.press("Enter");
    await expect.poll(() => focusedDay(page)).toBe("2026-10-17");
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press(" ");
    await expect(content).toBeHidden();
    await expect(label).toHaveText("October 18, 2026");
    await expect(page.locator("#date-picker-server-changes")).toHaveText("2");
  });

  test("a press on a day chooses it", async ({ page, gotoExample }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, content, label, day } = dp(page, "date-picker-server");
    await trigger.click();
    await day("2026-10-21").click();
    await expect(content).toBeHidden();
    await expect(label).toHaveText("October 21, 2026");
    await expect(page.locator("#date-picker-server-value")).toHaveText(
      "2026-10-21",
    );
  });
});

test.describe("server state", () => {
  test("a value set by the server shows, and is not sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, label, input } = dp(page, "date-picker-server");
    const before = await pushCount(page);

    await page.locator("#date-picker-server-set").click();
    await expect(page.locator("#date-picker-server-value")).toHaveText(
      "2026-10-31",
    );
    await expect(label).toHaveText("October 31, 2026");
    await expect(input).toHaveValue("2026-10-31");
    await expect
      .poll(() => calendarValue(page, "date-picker-server"))
      .toBe("2026-10-31");
    await page.waitForTimeout(300);
    // One push: the button's own click. No change event came back.
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#date-picker-server-changes")).toHaveText("0");

    await page.locator("#date-picker-server-clear").click();
    await expect(label).toHaveText("Pick a date");
    await expect(trigger).toHaveAttribute("data-placeholder", "");
    await expect(input).toHaveValue("");
    await expect
      .poll(() => calendarValue(page, "date-picker-server"))
      .toBeNull();
    await expect(page.locator("#date-picker-server-changes")).toHaveText("0");
  });

  test("a value the server moves to another month opens on that month", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, content, heading, day } = dp(page, "date-picker-server");
    await page.locator("#date-picker-server-december").click();
    await expect(page.locator("#date-picker-server-value")).toHaveText(
      "2026-12-05",
    );
    await trigger.click();
    await expect(content).toBeVisible();
    await expect(heading).toContainText("December");
    await expect(day("2026-12-05")).toHaveAttribute("data-selected", "");
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();

    // Cleared, the month stays where it was; a new value moves it again.
    await page.locator("#date-picker-server-clear").click();
    await page.locator("#date-picker-server-set").click();
    await expect(page.locator("#date-picker-server-value")).toHaveText(
      "2026-10-31",
    );
    await trigger.click();
    await expect(heading).toContainText("October");
  });

  test("a key into the month before keeps the popup open and focus in it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, content, day } = dp(page, "date-picker-server");
    await trigger.click();
    await day("2026-10-01").focus();
    await page.keyboard.press("ArrowUp");
    await expect.poll(() => focusedDay(page)).toBe("2026-09-24");
    await expect(content).toBeVisible();
  });

  test("open across two server ticks, with focus kept", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("date_picker", "basic");
    const { trigger, content } = dp(page, "date-picker-basic");
    await trigger.click();
    await expect(content).toBeVisible();
    await page.keyboard.press("ArrowDown");
    const focused = await todayPlus(page, 7);
    await expect.poll(() => focusedDay(page)).toBe(focused);
    const open = await aria(page, "date-picker-basic");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await focusedDay(page)).toBe(focused);
    expect(await aria(page, "date-picker-basic")).toEqual(open);
  });

  test("after a reconnect the calendar and the trigger show the server's day", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, label, day } = dp(page, "date-picker-server");
    await trigger.click();
    await day("2026-10-20").click();
    await expect(label).toHaveText("October 20, 2026");
    await reconnect(page);
    await expect(label).toHaveText("October 16, 2026");
    await trigger.click();
    await expect(day("2026-10-16")).toHaveAttribute("aria-selected", "true");
    await expect(day("2026-10-20")).not.toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  test("a day whose answer was lost with the connection is not kept", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    // The server's answers to the first socket, once a day is chosen.
    let lost = false;
    let sockets = 0;
    await page.routeWebSocket(/\/live\/websocket/, (ws) => {
      const first = ++sockets === 1;
      const server = ws.connectToServer();
      ws.onMessage((message) => server.send(message));
      server.onMessage((message) => {
        if (!(first && lost)) ws.send(message);
      });
    });
    await gotoExample("date_picker", "server_value");
    const { trigger, label, day } = dp(page, "date-picker-server");
    await trigger.click();
    lost = true;
    await day("2026-10-20").click();
    await expect(label).toHaveText("October 20, 2026");
    await reconnect(page);
    await expect(label).toHaveText("October 16, 2026");
  });

  test("ARIA survives a reconnect and a live navigation away and back", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("date_picker", "server_value");
    const { trigger, content } = dp(page, "date-picker-server");
    await trigger.click();
    await expect(content).toBeVisible();
    await expect.poll(() => focusedDay(page)).toBe("2026-10-16");
    const open = await aria(page, "date-picker-server");
    expect(open.content!["role"]).toBe("dialog");
    expect(open.trigger!["aria-controls"]).toBe("date-picker-server-content");
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    const closed = await aria(page, "date-picker-server");

    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await aria(page, "date-picker-server")).toEqual(closed);

    await reconnect(page);
    await expect.poll(() => aria(page, "date-picker-server")).toEqual(closed);
    await trigger.click();
    await expect(content).toBeVisible();
    await expect.poll(() => aria(page, "date-picker-server")).toEqual(open);
    await page.keyboard.press("Escape");

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/date_picker\/server_value/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await trigger.click();
    await expect(content).toBeVisible();
    await expect.poll(() => focusedDay(page)).toBe("2026-10-16");
    await expect.poll(() => aria(page, "date-picker-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(trigger).toBeFocused();
  });
});

test.describe("forms", () => {
  test("a choice reaches phx-change and submits; errors only after use", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "form");
    const { trigger, content, day, label } = dp(page, "person_birthday");
    const error = page.locator("#person_birthday-error");

    // Typing in another field validates the form, but the date is unused.
    await page.locator("#person_name").fill("Amina");
    await page.waitForTimeout(300);
    await expect(error).toHaveCount(0);
    await expect(trigger).not.toHaveAttribute("aria-invalid", "true");

    // Submitting an empty date shows the error, named by the trigger.
    await page.locator("#birthday-save").click();
    await expect(error).toHaveText("can't be blank");
    await expect(trigger).toHaveAttribute("aria-invalid", "true");
    await expect(trigger).toHaveAttribute(
      "aria-describedby",
      /person_birthday-error/,
    );
    await expect(trigger).toHaveAccessibleDescription(/can't be blank/);

    // Choosing a date clears it and reaches phx-change.
    await trigger.click();
    await expect(content).toBeVisible();
    const date = await page.evaluate(() =>
      document
        .querySelector(
          "#person_birthday-calendar ui-calendar-day:not([data-outside])",
        )!
        .getAttribute("value"),
    );
    await day(date!).click();
    await expect(content).toBeHidden();
    await expect(page.locator("#birthday-chosen")).toHaveText(date!);
    await expect(error).toHaveCount(0);
    await expect(label).not.toHaveText("Pick a date");
    const submitted = await page.evaluate(() =>
      new FormData(
        document.getElementById("birthday-form") as HTMLFormElement,
      ).get("person[birthday]"),
    );
    expect(submitted).toBe(date);
  });

  test("the value is kept after a reconnect", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("date_picker", "form");
    const { trigger, label, input } = dp(page, "person_birthday");
    await trigger.click();
    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("Enter");
    const value = await input.inputValue();
    expect(value).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    await expect(page.locator("#birthday-chosen")).toHaveText(value);
    const shown = await label.textContent();
    await reconnect(page);
    await expect(input).toHaveValue(value);
    await expect(label).toHaveText(shown!);
    await expect(page.locator("#birthday-chosen")).toHaveText(value);
  });
});

test.describe("presets", () => {
  test("Today and the slot presets choose their date", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "presets");
    const { trigger, content, input } = dp(page, "date-picker-presets");
    await trigger.click();
    await expect(content).toBeVisible();
    await page.locator("#date-picker-presets-preset-today").click();
    await expect(content).toBeHidden();
    await expect(input).toHaveValue(await todayPlus(page, 0));
    await expect(page.locator("#date-picker-presets-value")).toHaveText(
      await todayPlus(page, 0),
    );

    // The slot presets are computed on the server (UTC); read what it sent.
    await trigger.click();
    const preset = page.locator("#date-picker-presets-preset-2");
    await expect(preset).toHaveText("In a week");
    const week = await preset.getAttribute("data-moja-preset");
    await preset.click();
    await expect(content).toBeHidden();
    await expect(input).toHaveValue(week!);
    await expect(page.locator("#date-picker-presets-value")).toHaveText(week!);
  });
});

test.describe("Kiswahili", () => {
  test("placeholder, date, month and weekday names; Monday first", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "server_value", { locale: "sw" });
    const { trigger, content, label, heading } = dp(page, "date-picker-server");
    await expect(label).toHaveText("16 Oktoba 2026");
    await trigger.click();
    await expect(content).toBeVisible();
    await expect(heading).toHaveText("Oktoba 2026");
    await expect(content.getByRole("columnheader").first()).toHaveText("Jtt");
    await expect(
      page.locator("#date-picker-server-previous"),
    ).toHaveAccessibleName("Mwezi uliopita");
    await page.keyboard.press("Home");
    await expect.poll(() => focusedDay(page)).toBe("2026-10-12");
    await page.keyboard.press("Enter");
    await expect(label).toHaveText("12 Oktoba 2026");
    await page.locator("#date-picker-server-clear").click();
    await expect(label).toHaveText("Chagua tarehe");
  });
});

test.describe("geometry (shadcn)", () => {
  test("the popup is start-aligned, 4 px below the trigger", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("date_picker", "basic");
    const { trigger, content } = dp(page, "date-picker-basic");
    await trigger.click();
    await expect(content).toBeVisible();
    await expectAligned(content, trigger, {
      side: "bottom",
      offset: 4,
      align: "start",
    });
  });

  test("the trigger and an input stacked in a form are the same box", async ({
    page,
    gotoExample,
    expectSameBox,
    expectAligned,
  }) => {
    await gotoExample("date_picker", "form");
    const input = page.locator("#person_name");
    const { trigger, content } = dp(page, "person_birthday");
    await expect(input).toHaveAttribute("data-slot", "input");
    await expectSameBox(input, trigger);
    const box = (l: typeof input) =>
      l.evaluate((e) => {
        const s = getComputedStyle(e);
        return [
          s.paddingInlineStart,
          s.paddingInlineEnd,
          s.borderTopLeftRadius,
          s.borderTopWidth,
          s.borderTopColor,
          s.height,
        ];
      });
    expect(await box(trigger)).toEqual(await box(input));
    await trigger.click();
    await expectAligned(content, trigger, { offset: 4, align: "start" });
  });

  test("the trigger draws Lucide calendar, muted, and no other marker", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "basic");
    const { trigger } = dp(page, "date-picker-basic");
    const icons = trigger.locator("svg");
    await expect(icons).toHaveCount(1);
    await expect(icons.locator("path").first()).toHaveAttribute("d", "M8 2v3");
    await expect(icons).toHaveClass(/text-muted-foreground/);
    await expect(trigger).toHaveAttribute("data-placeholder", "");
  });
});

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`${example}: closed and open, no serious or critical findings in either theme`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("date_picker", example, { theme });
        await axeCheck(page);
        const trigger = page
          .locator("[data-moja-date-picker] ui-popover-trigger > button")
          .first();
        await trigger.click();
        await expect(
          page.locator("[data-moja-date-picker] ui-popover-content").first(),
        ).toBeVisible();
        await expect.poll(() => focusedDay(page)).not.toBeNull();
        await settled(page);
        await axeCheck(page);
        await page.keyboard.press("Escape");
      });
    });
  }
});

test("an error on the field leaves the calendar whole", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_picker", "form");
  const p = dp(page, "person_birthday");
  const days = page.locator("#person_birthday-calendar ui-calendar-day");
  const before = await days.count();
  expect(before).toBeGreaterThan(27);
  await page.locator("#birthday-save").click();
  await expect(p.trigger).toHaveAttribute("aria-invalid", "true");
  await p.trigger.click();
  await expect(p.content).toBeVisible();
  await expect(days).toHaveCount(before);
  await expect(
    page.locator("#person_birthday-calendar ui-calendar-weekday"),
  ).toHaveCount(7);
});

test.describe("pickers that limit each other", () => {
  const pick = async (page: Page, id: string, iso: string) => {
    const p = dp(page, id);
    await p.trigger.click();
    await expect(page.locator(`#${id}-calendar ui-calendar-day`)).toHaveCount(
      35,
    );
    await p.day(iso).click();
    await expect(p.content).toBeHidden();
  };

  test("each choice changes the other picker's bounds and both keep working", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "linked");
    const state = page.locator("#linked-state");
    await pick(page, "linked-start", "2026-10-10");
    await expect(state).toHaveText("2026-10-10 2026-10-25");
    await pick(page, "linked-end", "2026-10-28");
    await expect(state).toHaveText("2026-10-10 2026-10-28");
    await pick(page, "linked-start", "2026-10-12");
    await expect(state).toHaveText("2026-10-12 2026-10-28");
    // the bound is in force: a day before the start cannot be chosen
    await dp(page, "linked-end").trigger.click();
    await expect(dp(page, "linked-end").day("2026-10-05")).toHaveAttribute(
      "aria-disabled",
      "true",
    );
  });

  test("an open calendar and its focus survive a bound changed by the server", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("date_picker", "linked");
    const end = dp(page, "linked-end");
    await end.trigger.click();
    await expect.poll(() => focusedDay(page)).not.toBeNull();
    const focused = await focusedDay(page);
    await page
      .locator("#linked-move")
      .evaluate((el) => (el as HTMLElement).click());
    await expect(page.locator("#linked-state")).toHaveText(
      "2026-10-20 2026-10-25",
    );
    await serverTickWhileOpen(page);
    await expect(end.content).toBeVisible();
    await expect(
      page.locator("#linked-end-calendar ui-calendar-day"),
    ).toHaveCount(35);
    await expect(end.day("2026-10-05")).toHaveAttribute(
      "aria-disabled",
      "true",
    );
    expect(await focusedDay(page)).toBe(focused);
  });
});

test.describe("month and year lists", () => {
  test("a date of birth in three choices; the lists stay out of the form", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "birthday");
    const { trigger, content, label, day } = dp(page, "birthday");
    const month = page.locator("#birthday-month");
    const year = page.locator("#birthday-year");
    await trigger.click();
    await expect(content).toBeVisible();
    // No date yet: the calendar opens on the last month allowed.
    await expect(year).toHaveValue("2008");
    await expect(month).toHaveValue("10");
    await expect(month.locator("option[value='11']")).toBeDisabled();
    await expect(year.locator("option")).toHaveCount(84);

    await year.selectOption("1925");
    // October 1925 is in bounds; January is not.
    await expect(month).toHaveValue("10");
    await expect(month.locator("option[value='1']")).toBeDisabled();
    await year.selectOption("1984");
    await month.selectOption("3");
    await expect(page.locator("#birthday-heading")).toHaveText("March 1984");
    await expect(content).toBeVisible();
    await expect(page.locator("#birthday-changes")).toHaveText("0");

    await day("1984-03-05").click();
    await expect(content).toBeHidden();
    await expect(label).toHaveText("March 5, 1984");
    await expect(page.locator("#birthday-changes")).toHaveText("1");
  });

  test("the next-month button moves the lists; a year pulls the month into bounds", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "birthday");
    const { trigger } = dp(page, "birthday");
    const month = page.locator("#birthday-month");
    const year = page.locator("#birthday-year");
    await trigger.click();
    await year.selectOption("2007");
    await month.selectOption("12");
    await expect(page.locator("#birthday-heading")).toHaveText("December 2007");
    await page.locator("#birthday-next").click();
    await expect(year).toHaveValue("2008");
    await expect(month).toHaveValue("1");
    await page.locator("#birthday-previous").click();
    await expect(month).toHaveValue("12");
    await year.selectOption("2008");
    await expect(month).toHaveValue("10");
  });
});

test.describe("ranges, periods and times", () => {
  const day = (page: Page, id: string, iso: string) =>
    page.locator(`#${id}-calendar ui-calendar-day[value="${iso}"]`).first();

  test("a range: open through ticks, closes on the last day, one push; the server's own range has no echo", async ({
    page,
    gotoExample,
    pushCount,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("date_picker", "range");
    const id = "date-picker-range";
    const button = page.locator(`button#${id}`);
    await expect(button).toHaveText("Oct 12, 2026 – Oct 16, 2026");
    await button.click();
    const before = await pushCount(page);
    await day(page, id, "2026-10-20").click();
    await serverTickWhileOpen(page);
    await expect(page.locator(`#${id}-content`)).toBeVisible();
    // Escape drops the range begun; the popup stays for another.
    await page.keyboard.press("Escape");
    await expect(page.locator(`#${id}-content`)).toBeVisible();
    await day(page, id, "2026-10-21").click();
    await day(page, id, "2026-11-04").click();
    await expect(page.locator(`#${id}-content`)).toBeHidden();
    await expect(button).toBeFocused();
    await expect(button).toHaveText("Oct 21, 2026 – Nov 4, 2026");
    await expect(page.locator(`#${id}-input`)).toHaveValue("2026-10-21");
    await expect(page.locator(`#${id}-input-end`)).toHaveValue("2026-11-04");
    await expect(page.locator(`#${id}-value`)).toHaveText(
      '["2026-10-21", "2026-11-04"]',
    );
    expect(await pushCount(page)).toBe(before + 1);

    await page.locator("#date-picker-range-extend").click();
    await expect(button).toHaveText("Oct 12, 2026 – Nov 2, 2026");
    await expect(page.locator(`#${id}-input-end`)).toHaveValue("2026-11-02");
    expect(await pushCount(page)).toBe(before + 2); // the click alone
    await reconnect(page);
    await expect(button).toHaveText("Oct 12, 2026 – Oct 16, 2026");
  });

  test("periods count from today, are marked when chosen, and a range of one's own works too", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("date_picker", "periods");
    const id = "date-picker-periods";
    const button = page.locator(`button#${id}`);
    await button.click();
    await page.locator(`#${id}-period-last_7_days`).click();
    await expect(button).toHaveText("Oct 10, 2026 – Oct 16, 2026");
    await expect(page.locator(`#${id}-content`)).toBeHidden();
    await button.click();
    await expect(page.locator(`#${id}-period-last_7_days`)).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    await expect(page.locator(`#${id}-period-this_year`)).toHaveAttribute(
      "aria-pressed",
      "false",
    );
    await page.locator(`#${id}-preset-0`).click();
    await expect(button).toHaveText("Jul 1, 2026 – Sep 30, 2026");
    await button.click();
    await expect(day(page, id, "2026-07-01")).toBeVisible();
  });

  test("one month on a phone, and the keys stay in it", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await gotoExample("date_picker", "range");
    const id = "date-picker-range";
    await page.locator(`button#${id}`).click();
    await expect(page.locator(`#${id}-grid`)).toBeVisible();
    await expect(page.locator(`#${id}-grid-1`)).toBeHidden();
    await day(page, id, "2026-10-31").focus();
    await page.keyboard.press("ArrowRight");
    await expect(
      page.locator(`#${id}-grid ui-calendar-day[value="2026-11-01"]`),
    ).toBeFocused();
  });

  test("a date with a time: one value, the popup stays until it is closed, Enter does not send the form", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("date_picker", "date_time");
    const id = "date-picker-time";
    const button = page.locator(`button#${id}`);
    const value = page.locator("#date-picker-time-value");
    await expect(button).toHaveText("October 16, 2026, 14:30");
    await button.click();
    await day(page, id, "2026-10-20").click();
    await expect(value).toHaveText("2026-10-20T14:30");
    await expect(page.locator(`#${id}-content`)).toBeVisible();
    await page.locator(`#${id}-time`).fill("08:15");
    await expect(value).toHaveText("2026-10-20T08:15");
    await expect(page.locator(`#${id}-input`)).toHaveValue("2026-10-20T08:15");
    await page.locator(`#${id}-time`).press("Enter");
    await expect(page.locator(`#${id}-content`)).toBeHidden();
    await expect(button).toBeFocused();
    await expect(button).toHaveText("October 20, 2026, 08:15");
    await reconnect(page);
    await expect(button).toHaveText("October 16, 2026, 14:30");
    await expect(page.locator(`#${id}-time`)).toHaveValue("14:30");
  });

  test("a range in a form: an error until it is chosen, and both fields arrive", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("date_picker", "range_form");
    const button = page.locator("button#leave_starts_on");
    await page.locator("#range-form-save").click();
    await expect(button).toHaveAttribute("aria-invalid", "true");
    await button.click();
    const days = page.locator(
      "#leave_starts_on-grid ui-calendar-day:not([data-outside])",
    );
    await days.nth(4).click();
    await days.nth(7).click();
    await expect(button).not.toHaveAttribute("aria-invalid", "true");
    const from = await page.locator("#leave_starts_on-input").inputValue();
    const to = await page.locator("#leave_starts_on-input-end").inputValue();
    expect(from).toMatch(/-05$/);
    expect(to).toMatch(/-08$/);
    // The form gives the new process its days back.
    await reconnect(page);
    await expect(page.locator("#leave_starts_on-input-end")).toHaveValue(to);
    await page.locator("#range-form-save").click();
    await expect(page.locator("#range-form-saved")).toHaveText(
      `${from} – ${to}`,
    );
  });

  test("axe finds nothing in the open popups, in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      for (const [example, id] of [
        ["range", "date-picker-range"],
        ["periods", "date-picker-periods"],
        ["date_time", "date-picker-time"],
      ]) {
        await gotoExample("date_picker", example, { theme });
        await page.locator(`button#${id}`).click();
        await expect(page.locator(`#${id}-content`)).toHaveCSS("opacity", "1");
        await axeCheck(page);
      }
    });
  });
});
