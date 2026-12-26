// The keys walk from month to month and never lose the focus. The week that ends
// one month often begins the next one's grid: the day that is left still shows
// there, moved or no longer one to focus, and the browser takes the focus from it
// (js/src/shared/calendar_focus.js).
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const focusedDay = (page: Page) =>
  page.evaluate(() => {
    const a = document.activeElement;
    return a?.localName === "ui-calendar-day" ? a.getAttribute("value") : null;
  });

const plus = (iso: string, days: number) => {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
};

// `picker`: the calendar is in a popup, which a key on its button opens.
const PLACES = [
  { name: "calendar", example: "basic", id: "calendar-basic", from: "2026-10-16" },
  // Monday first: other weeks stand on the edge.
  { name: "calendar", example: "basic", id: "calendar-basic", from: "2026-10-16", locale: "sw" },
  { name: "calendar", example: "week_numbers", id: "calendar-weeks", from: "2026-12-16" },
  { name: "calendar", example: "range", id: "calendar-range", from: "2026-10-12" },
  { name: "calendar", example: "rtl", id: "calendar-rtl", from: "2027-03-10", rtl: true },
  { name: "date_picker", example: "server_value", id: "date-picker-server", from: "2026-10-16", picker: true },
  { name: "date_picker", example: "range", id: "date-picker-range", from: "2026-10-12", picker: true },
  { name: "date_picker", example: "rtl", id: "date-picker-rtl", from: "2027-03-10", picker: true, rtl: true },
] as const;

for (const place of PLACES) {
  const { name, example, id, from } = place;
  const locale = "locale" in place ? place.locale : "en";
  const rtl = "rtl" in place;

  test(`${name}/${example} (${locale}): weeks and days, forward and back`, async ({
    page,
    gotoExample,
  }) => {
    await gotoExample(name, example, { locale });
    if ("picker" in place) {
      await page.locator(`button#${id}`).focus();
      await page.keyboard.press("Enter");
    } else {
      await page
        .locator(`#${id}-calendar ui-calendar-day[value="${from}"]`)
        .first()
        .focus();
    }
    await expect.poll(() => focusedDay(page)).toBe(from);

    let day = from as string;
    const walk = async (key: string, step: number, times: number) => {
      for (let i = 0; i < times; i++) {
        const left = day;
        day = plus(day, step);
        await page.keyboard.press(key);
        await expect
          .poll(() => focusedDay(page), {
            message: `${key} from ${left}`,
            timeout: 2000,
          })
          .toBe(day);
      }
    };
    await walk("ArrowDown", 7, 16);
    await walk("ArrowUp", -7, 20);
    await walk(rtl ? "ArrowLeft" : "ArrowRight", 1, 40);
    await walk(rtl ? "ArrowRight" : "ArrowLeft", -1, 40);
  });
}
