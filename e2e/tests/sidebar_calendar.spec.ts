// sidebar_calendar (block): the day and the ticks reach the page, something
// else can take the calendar's place, a phone, and axe.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "plain", "panel"] as const;

for (const example of EXAMPLES) {
  test(`sidebar_calendar/${example} passes axe in both themes and widths`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    for (const width of [1280, 390]) {
      await page.setViewportSize({ width, height: 800 });
      await forEachTheme(async (theme) => {
        await gotoExample("sidebar_calendar", example, { theme });
        await expect(page.locator("#example-app-sidebar")).toBeAttached();
        await axeCheck(page);
      });
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    }
  });
}

const day = (scope: string, date: string) =>
  `${scope} ui-calendar-day[value="${date}"]`;

test("a day and a tick change the page", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_calendar", "basic");
  const scope = "#example-app-sidebar";
  const current = page.locator("[data-slot=breadcrumb-page]");
  const plan = page.locator("#example-plan li");
  await expect(plan).toHaveCount(3);
  await page.locator(day(scope, "2026-10-20")).click();
  await expect(current).toHaveText("20 October 2026");
  await page.locator("#example-app-mine-home").click();
  await expect(plan).toHaveCount(2);
});

test("on a phone the calendar is in the sheet", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_calendar", "basic");
  await page.locator("button[data-sidebar=trigger]").click();
  await page
    .locator(day("#example-app-sidebar-mobile-content", "2026-10-25"))
    .click();
  await expect(page.locator("[data-slot=breadcrumb-page]")).toHaveText(
    "25 October 2026",
  );
});
