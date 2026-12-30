// The home page: tiles to play with, the large components, a theme to try, in both
// themes and languages, on a wide screen and a phone.
import { test, expect } from "../fixtures/moja";

test.describe("home @docs", () => {
  for (const width of [1440, 390])
    test(`passes axe in both themes and fits ${width} px`, async ({
      page,
      gotoPage,
      axeCheck,
      forEachTheme,
    }) => {
      // axe reads the whole page twice, tiles and calendar.
      test.slow();
      await page.setViewportSize({ width, height: 900 });
      await forEachTheme(async (theme) => {
        await gotoPage("/", { theme, locale: theme === "dark" ? "sw" : "en" });
        await expect(page).toHaveTitle(
          theme === "dark" ? "Vijenzi vya Phoenix LiveView · mojaui" : "Components for Phoenix LiveView · mojaui",
        );
        // The theme's colour transitions have ended.
        await page.waitForTimeout(300);
        await axeCheck(page);
        expect(
          await page.evaluate(() => document.documentElement.scrollWidth),
        ).toBeLessThanOrEqual(width);
      });
    });

  test("a filter shows its tiles; a phone starts with a few", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/", { locale: "en" });
    const tiles = page.locator("[data-tile]:visible");
    await expect(tiles).toHaveCount(15);
    await page.locator("#play button[data-value=drag]").click();
    await expect(tiles).toHaveCount(4);
    await expect(page.locator("[data-tile=slider]")).toBeVisible();
    await page.setViewportSize({ width: 390, height: 844 });
    await expect(tiles).toHaveCount(4);
    await page.locator("#play button[data-value=all]").click();
    await expect(tiles).toHaveCount(7);
  });

  test("no tile cuts its component off", async ({ page, gotoPage }) => {
    test.slow();
    for (const locale of ["en", "sw"] as const) {
      await gotoPage("/", { locale });
      for (const width of [1440, 1024, 800, 390]) {
        await page.setViewportSize({ width, height: 900 });
        const cut = await page
          .locator("[data-tile]:visible")
          .evaluateAll((all) =>
            all
              .filter((t) =>
                [...t.children].some(
                  (c) =>
                    c.scrollHeight > c.clientHeight + 1 ||
                    c.scrollWidth > c.clientWidth + 1,
                ),
              )
              .map((t) => (t as HTMLElement).dataset.tile),
          );
        expect(cut, `${width} ${locale}`).toEqual([]);
      }
    }
  });

  test("a colour is on the sample at once, and only there", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/", { locale: "en" });
    const save = page
      .locator("#theme-sample")
      .getByRole("button", { name: "Save" });
    const start = page
      .locator("#home")
      .getByRole("link", { name: "Get started" });
    const colour = (el: typeof save) =>
      el.evaluate((e) => getComputedStyle(e).backgroundColor);
    const [was, site] = [await colour(save), await colour(start)];
    await page.locator("#theme button[value=violet]").click();
    await expect.poll(() => colour(save)).not.toBe(was);
    expect(await colour(start)).toBe(site);
    await page.locator("#theme button[data-value=none]").click();
    await expect
      .poll(() => save.evaluate((e) => getComputedStyle(e).borderTopLeftRadius))
      .toBe("0px");
  });

  for (const locale of ["en", "sw"])
    test(`nothing moves while the page connects and its widgets start, ${locale}`, async ({
      page,
      browserName,
    }) => {
      test.skip(
        browserName !== "chromium",
        "layout-shift entries are Chromium only",
      );
      await page.addInitScript(() => {
        (window as any).__shift = [];
        new PerformanceObserver((list) => {
          for (const entry of list.getEntries() as any[])
            (window as any).__shift.push([
              entry.value,
              entry.sources?.map(
                (s: any) => s.node?.id || s.node?.className || s.node?.nodeName,
              ),
            ]);
        }).observe({ type: "layout-shift", buffered: true });
      });
      await page.setViewportSize({ width: 1440, height: 2400 });
      await page.goto(`/?locale=${locale}`);
      await expect(
        page.locator("[data-phx-main].phx-connected"),
      ).toBeAttached();
      // The last text to come.
      await expect(page.locator("#tiles [data-level-text]")).not.toBeEmpty();
      await page.waitForTimeout(500);
      const shifts = await page.evaluate(() => (window as any).__shift);
      const total = shifts.reduce(
        (sum: number, [value]: [number]) => sum + value,
        0,
      );
      expect(total, JSON.stringify(shifts)).toBeLessThan(0.005);
    });

  test("a message is answered by the server and the field is empty again", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/", { locale: "en" });
    const field = page.getByPlaceholder("Write a message");
    for (const text of ["First question", "Second question"]) {
      await field.fill(text);
      await field.press("Enter");
      await expect(
        page.locator("#tiles-chat-list").getByText(text),
      ).toBeVisible();
      await expect(field).toHaveValue("");
      await expect(field).toBeFocused();
    }
    await expect(
      page.locator("#tiles-chat-list").getByText("over LiveView").last(),
    ).toBeInViewport();
    // The send button too: the answer is there, and one can go on typing.
    await field.fill("Third question");
    await field
      .locator("xpath=ancestor::form")
      .locator("button[type=submit]")
      .click();
    await expect(
      page.locator("#tiles-chat-list").getByText("Third question"),
    ).toBeVisible();
    await page.waitForTimeout(200);
    await expect(field).toHaveValue("");
    await expect(field).toBeFocused();
  });

  test("a day, then a time, then the button says it", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/", { locale: "en" });
    // Tomorrow, wherever the month ends.
    const day = new Date(Date.now() + 864e5).toISOString().slice(0, 10);
    if (day.endsWith("-01"))
      await page
        .locator("#tiles-day")
        .getByRole("button", { name: /next/i })
        .click();
    await page
      .locator(`#tiles ui-calendar-day[value="${day}"]`)
      .first()
      .click();
    await expect(
      page.getByRole("button", { name: "Choose a time" }),
    ).toBeDisabled();
    await page.locator("#tiles-slot").getByText("14:00").click();
    await expect(
      page.getByRole("button", { name: "Book 14:00" }),
    ).toBeEnabled();
  });

  test("the command is copied and said", async ({
    page,
    gotoPage,
    context,
    browserName,
  }) => {
    if (browserName === "chromium")
      await context.grantPermissions(["clipboard-read", "clipboard-write"]);
    await gotoPage("/", { locale: "en" });
    await page.locator("#copy-add").click();
    await expect(page.locator("#copy-add")).toHaveAttribute(
      "data-copied",
      "true",
    );
    await expect(page.locator("#copy-status")).toContainText(
      "Copied: mix moja_ui.add button dialog data_table",
    );
    if (browserName === "chromium")
      expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(
        "mix moja_ui.add button dialog data_table",
      );
  });
});

test("the large components are shown one at a time, and work in place", async ({
  page,
  gotoPage,
  axeCheck,
}) => {
  await gotoPage("/", { locale: "en" });
  const showcase = page.locator("#showcase");
  for (const name of [
    "gantt",
    "data_table",
    "spreadsheet",
    "event_calendar",
    "kanban",
  ]) {
    await showcase.locator(`button[data-value=${name}]`).click();
    await expect(showcase.locator(`[data-shown=${name}]`)).toBeVisible();
  }
  await axeCheck(page);

  // The board takes keys here as on its own page.
  const card = showcase.locator("[data-slot=kanban-card]", {
    hasText: "Send the quote",
  });
  const second = showcase.locator("[data-slot=kanban-column]").nth(1);
  await expect(second).not.toContainText("Send the quote");
  await card.getByRole("button", { name: "Send the quote" }).first().focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Space");
  await expect(second).toContainText("Send the quote");
});
