// Data table (class A): what the browser decides. Sorting and selecting from the
// keyboard, the checkboxes after a server patch (the browser keeps its own
// `checked`), focus that is not lost, the cards below 640 px with the table's
// roles, the sort and the page in the URL, the four states, and axe.
import type { Page } from "@playwright/test";
import { test, expect, pushCount, appPath } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to buttons and links
// with Option+Tab, because "Press Tab to highlight each item" is off by default.
const tabKey = (browserName: string, shift = false) =>
  `${browserName === "webkit" && process.platform === "darwin" ? "Alt+" : ""}${shift ? "Shift+" : ""}Tab`;
const isOpen = /(^| )bg-muted( |$)/;

const firstCells = (page: Page) =>
  page.locator("[id^=invoices-row-][id$=-title]");
const status = (page: Page) => page.locator("#invoices-status");

test.describe("axe", () => {
  for (const width of [1440, 390]) {
    test(`every example at ${width} px`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      test.slow();
      await page.setViewportSize({ width, height: 900 });
      await forEachTheme(async (theme) => {
        await gotoExample("data_table", "basic", { theme });
        await axeCheck(page);
        await page.locator("#invoices-row-1-select").click();
        await expect(page.locator("#invoices-bulk")).toBeVisible();
        await axeCheck(page);
        await gotoExample("data_table", "patch", { theme });
        await axeCheck(page);
        await gotoExample("data_table", "open", { theme });
        await axeCheck(page);
        await gotoExample("data_table", "stream", { theme });
        await axeCheck(page);
        for (const example of [
          "frame",
          "detail",
          "totals",
          "looks",
          "scroll",
        ]) {
          await gotoExample("data_table", example, { theme });
          await axeCheck(page);
        }
        await gotoExample("data_table", "states", { theme });
        for (const state of ["rows", "error", "loading", "empty"]) {
          await page.locator(`#show-${state}`).click();
          await expect(page.locator(`#show-${state}`)).toHaveAttribute(
            "aria-pressed",
            "true",
          );
          // the buttons change colour over 150 ms, and axe would read a colour on the way
          await expect
            .poll(() =>
              page.evaluate(() =>
                document
                  .getAnimations()
                  .some((a) => a instanceof CSSTransition),
              ),
            )
            .toBe(false);
          await axeCheck(page);
        }
      });
    });
  }
});

for (const width of [1440, 390]) {
  test.describe(`at ${width} px`, () => {
    test.beforeEach(({ page }) => page.setViewportSize({ width, height: 900 }));

    test("Enter and Space on a header sort the rows, and focus stays on it", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "basic");
      const header = page.locator("th", {
        has: page.locator("#invoices-sort-amount"),
      });
      await expect(header).toHaveAttribute("aria-sort", "none");

      await page.locator("#invoices-sort-amount").focus();
      await page.keyboard.press("Enter");
      await expect(header).toHaveAttribute("aria-sort", "ascending");
      await expect(firstCells(page).first()).toContainText("INV010");
      await page.keyboard.press("Space");
      await expect(header).toHaveAttribute("aria-sort", "descending");
      await expect(firstCells(page).first()).toContainText("INV009");
      await expect(page.locator("#invoices-sort-amount")).toBeFocused();
    });

    test("Space selects rows, the page and clears, and every box follows the server", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "basic");
      const all = page.locator("#invoices-select-all");
      const boxes = page.locator("[id^=invoices-row-][id$=-select]");

      await page.getByRole("checkbox", { name: "Select row INV001" }).focus();
      await page.keyboard.press("Space");
      await expect(status(page)).toHaveText("1 row selected");
      await expect(page.locator("#invoices-row-1")).toHaveAttribute(
        "data-state",
        "selected",
      );
      await expect(all).toHaveAttribute("data-indeterminate", "true");

      await all.focus();
      await page.keyboard.press("Space");
      await expect(status(page)).toHaveText("5 rows selected");
      await expect(all).toBeChecked();
      for (let i = 0; i < 5; i++) await expect(boxes.nth(i)).toBeChecked();

      // The next page has its own rows, so the header box is off there.
      await page.locator("#invoices-next").click();
      await expect(page.locator("#invoices-row-6")).toBeVisible();
      await expect(all).not.toBeChecked();
      await expect(status(page)).toHaveText("5 rows selected");
      await page.locator("#invoices-previous").click();
      await expect(all).toBeChecked();

      await page.locator("#invoices-clear").focus();
      await page.keyboard.press("Enter");
      await expect(page.locator("#invoices-bulk")).toHaveCount(0);
      await expect(all).not.toBeChecked();
      for (let i = 0; i < 5; i++) await expect(boxes.nth(i)).not.toBeChecked();
      await expect(all).toBeFocused();
    });

    test("a bulk action reaches the rows selected on two pages", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "basic");
      await page.locator("#invoices-row-2-select").click();
      await page.locator("#invoices-next").click();
      await page.locator("#invoices-row-7-select").click();
      await expect(page.locator("#invoices-bulk")).toContainText(
        "2 rows selected",
      );
      await page
        .locator("#invoices-bulk")
        .getByRole("button", { name: "Delete" })
        .press("Enter");
      await expect(page.locator("#invoices-range")).toHaveText(
        "Showing 6–10 of 10",
      );
      await expect(page.locator("#invoices-row-7")).toHaveCount(0);
      await expect(page.locator("#invoices-select-all")).toBeFocused();
    });

    test("a filter goes back to the first page, and a bulk action spares what it hides", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "basic");
      await page.locator("#invoices-row-2-select").click();
      await page.locator("#invoices-next").click();
      await expect(page.locator("#invoices-row-6")).toBeVisible();
      const filter = page.getByRole("textbox", { name: "Filter invoices" });
      await filter.fill("inv01");
      await expect(page.locator("#invoices-range")).toHaveText(
        "Showing 1–3 of 3",
      );
      await expect(filter).toBeFocused();
      await page.locator("#invoices-row-11-select").click();
      await page
        .locator("#invoices-bulk")
        .getByRole("button", { name: "Delete" })
        .click();
      await expect(page.locator("#invoices-range")).toHaveText(
        "Showing 1–2 of 2",
      );
      await filter.fill("nothing");
      await expect(page.getByText("No invoice matches")).toBeVisible();
      await filter.fill("");
      await expect(page.locator("#invoices-range")).toHaveText(
        "Showing 1–5 of 11",
      );
      await expect(page.locator("#invoices-row-2")).toBeVisible();
    });

    test("the menu chooses the columns, with the keyboard too", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "basic");
      await page.getByRole("button", { name: "Columns" }).press("Enter");
      const amount = page.getByRole("menuitemcheckbox", { name: "Amount" });
      await expect(amount).toHaveAttribute("aria-checked", "true");
      await amount.press("Enter");
      await expect(page.locator("#invoices-sort-amount")).toHaveCount(0);
      await expect(page.locator("#invoices-sort-date")).toHaveCount(1);
    });

    test("the pager stops at the last page and keeps the focus", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "basic");
      const next = page.locator("#invoices-next");
      await next.focus();
      await page.keyboard.press("Enter");
      await expect(page.locator("#invoices-range")).toHaveText(
        "Showing 6–10 of 12",
      );
      await page.keyboard.press("Enter");
      await expect(page.locator("#invoices-range")).toHaveText(
        "Showing 11–12 of 12",
      );
      await expect(next).toHaveAttribute("aria-disabled", "true");
      await expect(next).toBeFocused();
    });

    test("Tab reaches the link of a row once, and Enter opens it", async ({
      page,
      gotoExample,
      browserName,
    }) => {
      await gotoExample("data_table", "open");
      const links = page.locator("#people [data-slot=table-body] a");
      await expect(links).toHaveCount(3);
      // a link in the cell, and no tab stop on the row
      await expect(page.locator("#people-row-1")).not.toHaveAttribute(
        "tabindex",
        /.*/,
      );
      await links.first().focus();
      await page.keyboard.press(tabKey(browserName));
      await expect(links.nth(1)).toBeFocused();
      await page.keyboard.press(tabKey(browserName, true));
      await expect(links.first()).toBeFocused();
      await page.keyboard.press("Enter");
      await expect(page.locator("#opened-person")).toHaveText("Opened Amina");
      await expect(page).toHaveURL(/open=1/);
    });

    test("a click on another cell follows the link of the row", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "open");
      await page.locator("#people-row-2 td").nth(1).click();
      await expect(page.locator("#opened-person")).toHaveText("Opened Baraka");
      await expect(page).toHaveURL(/open=2/);
      await page.locator("#people-row-3-title a").click();
      await expect(page.locator("#opened-person")).toHaveText(
        "Opened Chausiku",
      );
    });

    test("Tab and Enter run the button of a stream row, and the other cells too", async ({
      page,
      gotoExample,
      browserName,
    }) => {
      await gotoExample("data_table", "stream");
      const buttons = page.locator("#live-calls [data-slot=table-body] button");
      await expect(buttons).toHaveCount(2);
      await page.locator("#clear-calls").focus();
      await page.keyboard.press(tabKey(browserName));
      await expect(buttons.first()).toBeFocused();
      await page.keyboard.press("Enter");
      await expect(page.locator("#opened")).toHaveText(
        "Opened the call from Amina",
      );
      await expect(page.locator("#calls-1")).toHaveClass(isOpen);
      await page.locator("#calls-2 td").nth(1).click();
      await expect(page.locator("#opened")).toHaveText(
        "Opened the call from Baraka",
      );
      await expect(page.locator("#calls-1")).not.toHaveClass(isOpen);
    });

    test("each way to open a row sends one event", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "stream");
      const button = page.locator("#calls-1 button");
      const ways = {
        "the button": () => button.click(),
        "the edge of its cell": () =>
          page
            .locator("#calls-1-title")
            .click({ position: { x: 2, y: 2 }, force: true }),
        "another cell": () => page.locator("#calls-1 td").nth(1).click(),
        Enter: () => button.press("Enter"),
        Space: () => button.press("Space"),
      };
      for (const [way, open] of Object.entries(ways)) {
        const before = await pushCount(page);
        await open();
        await expect.poll(() => pushCount(page), way).toBeGreaterThan(before);
        // time for a second one, if there were one
        await page.waitForTimeout(150);
        expect(await pushCount(page), way).toBe(before + 1);
      }
    });

    test("a stream adds rows, and the empty state shows when it is cleared", async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("data_table", "stream");
      await page.locator("#add-call").click();
      await expect(
        page.locator("#live-calls [data-slot=table-body] button"),
      ).toHaveCount(3);
      await expect(page.getByText("No calls yet")).toBeHidden();
      await page.locator("#clear-calls").click();
      await expect(
        page.locator("#live-calls [data-slot=table-body] button"),
      ).toHaveCount(0);
      await expect(page.getByText("No calls yet")).toBeVisible();
      await page.locator("#add-call").click();
      await expect(page.getByText("No calls yet")).toBeHidden();
      await expect(
        page.locator("#live-calls [data-slot=table-body] button"),
      ).toHaveCount(1);
    });

    test("the page does not scroll sideways", async ({ page, gotoExample }) => {
      for (const example of ["basic", "patch", "states", "open", "stream"]) {
        await gotoExample("data_table", example);
        const over = await page.evaluate(
          () =>
            document.documentElement.scrollWidth -
            document.documentElement.clientWidth,
        );
        expect(over, example).toBe(0);
      }
    });
  });
}

test("below 640 px a row is a card, and is still a row with cells", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 639, height: 900 });
  await gotoExample("data_table", "basic");
  const row = page.locator("#invoices-row-1");
  const label = row.getByText("Amount", { exact: true });
  await expect(label).toBeVisible();
  await expect(
    page.getByRole("table", { name: "Invoices" }).getByRole("row"),
  ).toHaveCount(6);
  await expect(row.getByRole("cell")).toHaveCount(5);
  expect((await row.boundingBox())!.height).toBeGreaterThan(90);

  await page.setViewportSize({ width: 640, height: 900 });
  await expect(label).toBeHidden();
  expect((await row.boundingBox())!.height).toBeLessThan(60);
});

test("the sort and the page live in the URL, over a reload and Back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "patch", { locale: "sw" });
  const names = page.locator("[id^=contacts-row-][id$=-title]");
  await expect(names.first()).toContainText("Amina");
  await page.locator("#contacts-sort-name").focus();
  await page.keyboard.press("Enter");
  await expect(page).toHaveURL(/dir=desc/);
  await expect(names.first()).toContainText("Imara");
  await page.locator("#contacts-next").click();
  await expect(page).toHaveURL(/page=2/);
  await expect(page.locator("#contacts-range")).toHaveText("Inaonyesha 5–8 kati ya 9");
  expect(appPath(page.url())).toContain("locale=sw");
  await page.reload();
  await expect(names.first()).toContainText("Eshe");
  await page.goBack();
  await expect(names.first()).toContainText("Imara");
});

test("the pager links keep the focus on the last page", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "patch");
  const next = page.locator("#contacts-next");
  await next.focus();
  await page.keyboard.press("Enter");
  await expect(page.locator("#contacts-range")).toHaveText("Showing 5–8 of 9");
  await page.keyboard.press("Enter");
  await expect(page.locator("#contacts-range")).toHaveText("Showing 9–9 of 9");
  await expect(next).toHaveAttribute("aria-disabled", "true");
  await expect(next).toBeFocused();
});

test("the four states, and Try again brings the rows", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "states");
  await expect(page.getByText("No calls yet")).toBeVisible();
  await page.locator("#show-loading").click();
  await expect(page.locator("[data-slot=list-skeleton-row]")).toHaveCount(5);
  await expect(page.getByRole("table")).toHaveAttribute("aria-busy", "true");
  await page.locator("#show-error").click();
  await page.getByRole("button", { name: "Try again" }).click();
  await expect(page.locator("#state-calls-row-1")).toContainText("Amina");
});

test("the names in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("data_table", "basic", { locale: "sw" });
  await page.getByRole("checkbox", { name: "Chagua safu INV001" }).click();
  await expect(page.locator("#invoices-bulk")).toContainText(
    "Safu 1 imechaguliwa",
  );
  await expect(
    page.getByRole("button", { name: "Ondoa uchaguzi" }),
  ).toBeVisible();
});

test("the last row of a stream has no line of its own", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await gotoExample("data_table", "stream");
  await expect(page.locator("#calls-1")).toHaveCSS(
    "border-bottom-width",
    "1px",
  );
  await expect(page.locator("#calls-2")).toHaveCSS(
    "border-bottom-width",
    "0px",
  );
});

test("on the docs page a row opens in place @docs", async ({
  page,
  gotoPage,
}) => {
  test.slow(); // A page with every example of the table, drawn twice.
  await gotoPage("/components/data_table", { locale: "sw" });
  await page.locator("#people-row-1 td").nth(1).click();
  await expect(page.locator("#opened-person")).toHaveText("Umefungua: Amina", { timeout: 20_000 });
  expect(appPath(page.url())).toMatch(/^\/components\/data_table\?/);
  expect(appPath(page.url())).toContain("locale=sw");
});

test("the new examples in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("data_table", "stream", { locale: "sw" });
  await page.locator("#calls-1 button").click();
  await expect(page.locator("#opened")).toHaveText("Umefungua simu ya Amina");
  await page.getByRole("button", { name: "Futa", exact: true }).click();
  await expect(page.getByText("Hakuna simu bado")).toBeVisible();
  await gotoExample("data_table", "open", { locale: "sw" });
  await page.locator("#people-row-1-title a").click();
  await expect(page.locator("#opened-person")).toHaveText("Umefungua: Amina");
});

for (const width of [1440, 390]) {
  test(`a detail opens and closes from the keyboard at ${width} px, and focus stays`, async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width, height: 900 });
    await gotoExample("data_table", "detail");
    const button = page.getByRole("button", { name: "Details ORD-103" });
    const detail = page.locator("#orders-detail-row-2-detail");
    await expect(button).toHaveAttribute("aria-expanded", "false");
    await expect(detail).toHaveCount(0);

    await button.focus();
    await page.keyboard.press("Enter");
    await expect(button).toHaveAttribute("aria-expanded", "true");
    await expect(detail).toContainText("TZS 115,000");
    await expect(detail).toHaveRole("row");
    // the other open row stays open
    await expect(page.locator("#orders-detail-row-1-detail")).toBeVisible();

    await page.keyboard.press("Space");
    await expect(detail).toHaveCount(0);
    await expect(button).toBeFocused();
  });
}

test("the heading and the pinned column stay while the rows scroll, over the rows", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1000, height: 900 });
  await gotoExample("data_table", "scroll");
  const s = await page
    .locator("#branches [data-slot=table-container]")
    .evaluate((box) => {
      box.scrollTop = 100;
      box.scrollLeft = 120;
      const edge = box.getBoundingClientRect();
      const head = box.querySelector("th")!.getBoundingClientRect();
      const cell = box.querySelector("#branches-row-6-title")!;
      const at = cell.getBoundingClientRect();
      const top = (x: number, y: number) => document.elementFromPoint(x, y)!;
      return {
        scrolled: [box.scrollTop, box.scrollLeft],
        headTop: head.top - edge.top,
        headStart: head.left - edge.left,
        cellStart: at.left - edge.left,
        cellOnTop: cell.contains(top(at.left + 8, at.top + at.height / 2)),
        corner: !!top(head.left + 20, head.top + 8).closest("th"),
        seeThrough:
          getComputedStyle(cell).backgroundColor === "rgba(0, 0, 0, 0)",
      };
    });
  expect(s).toEqual({
    scrolled: [100, 120],
    headTop: 0,
    headStart: 0,
    cellStart: 0,
    cellOnTop: true,
    corner: true,
    seeThrough: false,
  });
});

test("every second row is shaded", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 1000, height: 900 });
  await gotoExample("data_table", "looks");
  const fills = await page
    .locator("#orders-striped tbody tr")
    .evaluateAll((rows) =>
      rows.map((row) => getComputedStyle(row).backgroundColor),
    );
  expect(fills[0]).toBe(fills[2]);
  expect(fills[1]).toBe(fills[3]);
  expect(fills[0]).not.toBe(fills[1]);
});
