// Data table: groups, branches, pinned rows, the view, filters, typing in a cell,
// widths and loading on scroll. What the browser decides: focus, text that is being
// typed while the server patches, dragging, and what stays in view.
import type { Page } from "@playwright/test";
import { test, expect, pushCount, serverTickWhileOpen, reconnect } from "../fixtures/moja";

const EXAMPLES = ["groups", "plan", "late", "queue", "edit", "rights", "campaigns", "log"];
const overflow = (page: Page) =>
  page.evaluate(
    () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
  );

for (const width of [1280, 390]) {
  test(`axe, and no sideways scroll of the page, at ${width} px`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.slow();
    await page.setViewportSize({ width, height: 900 });
    await forEachTheme(async (theme) => {
      for (const example of EXAMPLES) {
        await gotoExample("data_table", example, { theme });
        await axeCheck(page);
        expect(await overflow(page), example).toBe(0);
      }
    });
  });
}

test("a group closes and opens from the keyboard, and keeps its sum", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await gotoExample("data_table", "groups");
  const group = page.locator("#regions-group-coast");
  const button = page.getByRole("button", { name: "Rows of Coast" });
  await expect(page.getByRole("rowheader", { name: "Coast" })).toBeVisible();
  await expect(group.getByRole("row")).toHaveCount(4);
  await button.focus();
  await page.keyboard.press("Enter");
  await expect(button).toHaveAttribute("aria-expanded", "false");
  await expect(group.getByRole("row")).toHaveCount(1);
  await expect(group).toContainText("28,750,000");
  await expect(button).toBeFocused();
  await page.keyboard.press("Space");
  await expect(group.getByRole("row")).toHaveCount(4);

  await page.getByRole("button", { name: "Close all" }).click();
  await expect(page.locator("#regions tbody tr")).toHaveCount(4);
  await page.getByRole("checkbox", { name: "Select group North" }).click();
  await expect(page.locator("#regions-status")).toHaveText("2 rows selected");
});

test("the row of a group stays under the heading while its rows scroll", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await gotoExample("data_table", "groups");
  const at = await page.locator("#regions [data-slot=table-container]").evaluate((box) => {
    box.scrollTop = 60;
    const head = box.querySelector("thead th")!.getBoundingClientRect();
    const cell = box.querySelector("#regions-group-coast th")!;
    const row = cell.getBoundingClientRect();
    return {
      scrolled: box.scrollTop,
      gap: Math.round(row.top - head.bottom),
      onTop: cell.contains(document.elementFromPoint(row.left + 60, row.top + row.height / 2)),
    };
  });
  expect(at).toEqual({ scrolled: 60, gap: 0, onTop: true });
});

test("a branch opens, and a parent box follows its rows", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await gotoExample("data_table", "plan");
  const rows = page.locator("#plan tbody tr");
  await expect(rows).toHaveCount(8);
  await page.getByRole("button", { name: "Rows under Prepare" }).press("Enter");
  await expect(rows).toHaveCount(10);

  const build = page.getByRole("checkbox", { name: "Select row Build" });
  await page.getByRole("checkbox", { name: "Select row Lay bricks" }).click();
  await expect(build).toHaveAttribute("data-indeterminate", "true");
  await build.click();
  await expect(build).toBeChecked();
  await expect(page.locator("#plan-status")).toHaveText("4 rows selected");
  await expect(page.getByRole("checkbox", { name: "Select row Roof" })).toBeChecked();
  await build.click();
  await expect(build).not.toBeChecked();
  await expect(page.locator("#plan-status")).toHaveText("");

  // each level stands further in
  const start = async (id: string) => (await page.locator(`#plan-row-${id}-title`).boundingBox())!.x;
  expect(await start("walls")).toBeGreaterThan(await start("build"));
  expect(await start("lay")).toBeGreaterThan(await start("walls"));
});

test("a pinned row is on the next page too, and a button pins another", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "late");
  await expect(page.locator("#late-pinned-top tr")).toHaveCount(2);
  await page.locator("#late-pin-5").click();
  await expect(page.locator("#late-pinned-top tr")).toHaveCount(3);
  await expect(page.locator("#late-pin-5")).toHaveText(/Unpin/);
  await page.locator("#late-next").click();
  await expect(page.locator("#late-range")).toHaveText("Showing 5–7 of 7 · 3 pinned");
  await expect(page.locator("#late-pinned-top tr")).toHaveCount(3);
  // each pinned row can be let go, also one that started so
  await page.locator("#late-pin-1").click();
  await expect(page.locator("#late-pinned-top tr")).toHaveCount(2);
  await expect(page.locator("#late-range")).toContainText("2 pinned");
});

test("the view hides and moves a column with keys, stays open, and Escape closes it", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await gotoExample("data_table", "campaigns");
  const heads = page.getByRole("columnheader");
  const button = page.locator("#campaigns-view-button");
  await button.focus();
  await page.keyboard.press("Enter");
  await page.getByRole("checkbox", { name: "Visits" }).press("Space");
  await expect(heads).toHaveCount(5);
  await expect(page.getByRole("checkbox", { name: "Visits" })).toBeVisible();

  const later = page.getByRole("button", { name: "Move Campaign later" });
  await later.focus();
  await page.keyboard.press("Enter");
  await expect(page.locator("#campaigns-live")).toHaveText("Campaign: place 2 of 6");
  await page.keyboard.press("Enter");
  await expect(page.locator("#campaigns-live")).toHaveText("Campaign: place 3 of 6");
  await expect(heads.first()).toContainText("Budget used");
  await expect(later).toBeFocused();

  await page.getByRole("button", { name: "Compact" }).click();
  await expect(page.getByRole("button", { name: "Compact" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await page.keyboard.press("Escape");
  await expect(later).toBeHidden();
  await expect(button).toBeFocused();
  await button.click();
  await page.locator("#campaigns-view-reset").click();
  await expect(heads).toHaveCount(6);
  await page.mouse.click(5, 5);
  await expect(page.locator("#campaigns-view-reset")).toBeHidden();
});

test("Escape closes the view after a press that gives no focus, as in Safari", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await gotoExample("data_table", "campaigns");
  // Safari does not focus a button that is pressed; here every engine does the same
  await page.evaluate(() =>
    document.addEventListener("mousedown", (e) => e.preventDefault(), true),
  );
  const view = page.locator("#campaigns-view");
  await page.locator("#campaigns-view-button").click();
  await page.getByRole("button", { name: "Compact" }).click();
  await expect(page.getByRole("button", { name: "Compact" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await page.keyboard.press("Escape");
  await expect(view).not.toHaveAttribute("open");
  await expect(page.locator("#campaigns-view-button")).toBeFocused();

  // Escape with the focus elsewhere is not for the view
  await page.locator("#campaigns-view-button").click();
  await page.locator("#campaigns-width-name").focus();
  await page.keyboard.press("Escape");
  await expect(view).toHaveAttribute("open");
});

test("a filter keeps its text and its focus over patches", async ({ page, gotoExample }) => {
  await gotoExample("data_table", "queue");
  const field = page.getByRole("textbox", { name: "Filter Subject" });
  await field.pressSequentially("app");
  await expect(page.locator("#queue tbody tr")).toHaveCount(1);
  await serverTickWhileOpen(page);
  await expect(field).toHaveValue("app");
  await expect(field).toBeFocused();
  await field.fill("nothing like it");
  await expect(page.getByText("No request matches")).toBeVisible();
  await expect(field).toBeVisible();
  await field.fill("");
  await page.getByRole("combobox", { name: "Filter Priority" }).selectOption("high");
  await expect(page.locator("#queue tbody tr")).toHaveCount(2);
});

test.describe("typing in a cell", () => {
  const input = (page: Page, cell: string) => page.locator(`#stock-row-${cell}-input`);
  const button = (page: Page, cell: string) => page.locator(`#stock-row-${cell}-open`);

  for (const width of [1280, 390]) {
    test(`Enter, F2 and a press open it, and Enter keeps the value, at ${width} px`, async ({
      page,
      gotoExample,
    }) => {
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("data_table", "edit");
      await expect(input(page, "1-stock")).toBeHidden();
      await button(page, "1-stock").focus();
      await page.keyboard.press("F2");
      await expect(input(page, "1-stock")).toBeFocused();
      await page.keyboard.type("50");
      await page.keyboard.press("Enter");
      await expect(button(page, "1-stock")).toBeFocused();
      await expect(button(page, "1-stock")).toContainText("50");
      await expect(page.locator("#stock-unsaved")).toContainText("1 row not saved");
      await button(page, "2-stock").click();
      await expect(input(page, "2-stock")).toBeFocused();
      await page.keyboard.type("0");
      await page.keyboard.press("Enter");
      // the badge beside it follows the draft
      await expect(page.locator("#stock-row-2")).toContainText("Sold out");
      await expect(page.locator("#stock-unsaved")).toContainText("2 rows not saved");
      // the mark at the start of a row is a line only in the table; a card has its border
      const mark = await page
        .locator("#stock-row-2 > td")
        .first()
        .evaluate((td) => getComputedStyle(td, "::before").content);
      expect(mark).toBe(width === 1280 ? '""' : "none");
    });
  }

  test("Escape gives up, and sends nothing", async ({ page, gotoExample }) => {
    await gotoExample("data_table", "edit");
    await button(page, "1-name").press("Enter");
    const before = await pushCount(page);
    await page.keyboard.type("Something else");
    await page.keyboard.press("Escape");
    await expect(button(page, "1-name")).toBeFocused();
    await expect(button(page, "1-name")).toContainText("Rice, 5 kg");
    await serverTickWhileOpen(page);
    expect(await pushCount(page)).toBe(before);
    await expect(input(page, "1-name")).toHaveValue("Rice, 5 kg");
  });

  test("Tab keeps the value and opens the next cell, over a switch and back", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 1280, height: 900 });
    await gotoExample("data_table", "edit");
    await button(page, "1-stock").press("Enter");
    // no waiting between the keys: no letter may wait for the server
    await page.keyboard.type("7");
    await page.keyboard.press("Tab");
    await page.keyboard.type("999");
    await page.keyboard.press("Tab");
    await expect(input(page, "1-shelf")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(page.locator("#stock-row-1-sold-input")).toBeFocused();
    await expect(button(page, "1-stock")).toContainText("7");
    await expect(button(page, "1-price")).toContainText("999");
    await button(page, "1-price").press("Enter");
    await page.keyboard.press("Shift+Tab");
    await expect(input(page, "1-stock")).toBeFocused();
  });

  test("text that is being typed survives patches and a reconnect", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("data_table", "edit");
    await button(page, "2-name").press("Enter");
    await page.keyboard.type("Red be");
    await serverTickWhileOpen(page);
    await expect(input(page, "2-name")).toBeFocused();
    await expect(input(page, "2-name")).toBeVisible();
    await page.keyboard.type("ans");
    await expect(input(page, "2-name")).toHaveValue("Red beans");
    await reconnect(page);
    await expect(input(page, "2-name")).toHaveValue("Red beans");
    await page.keyboard.press("Enter");
    await expect(button(page, "2-name")).toContainText("Red beans");
  });

  test("a refused value stays with its message, and Save waits for it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("data_table", "edit");
    await button(page, "1-price").press("Enter");
    await page.keyboard.type("-5");
    await page.keyboard.press("Enter");
    const field = input(page, "1-price");
    await expect(field).toHaveAttribute("aria-invalid", "true");
    await expect(field).toHaveValue("-5");
    await expect(field).toBeFocused();
    await expect(field).toHaveAccessibleDescription("Not below zero.");
    await expect(page.locator("#stock-save")).toHaveAttribute("aria-disabled", "true");
    await field.fill("5000");
    await page.keyboard.press("Enter");
    await expect(button(page, "1-price")).toContainText("5,000");
    await expect(button(page, "1-price")).toBeFocused();

    await page.locator("#stock-save").press("Enter");
    await expect(page.locator("#stock-unsaved")).toHaveCount(0);
    await expect(button(page, "1-price")).toContainText("5,000");
    await expect(page.locator("#stock [data-edit-open]").first()).toBeFocused();
  });

  test("a select and a switch, and Discard brings everything back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("data_table", "edit");
    await button(page, "1-shelf").press("Enter");
    await input(page, "1-shelf").selectOption("C");
    await page.keyboard.press("Enter");
    await expect(button(page, "1-shelf")).toContainText("C");
    const sold = page.getByRole("switch", { name: "On sale Rice, 5 kg" });
    await sold.press("Space");
    await expect(page.locator("#stock-row-1")).toContainText("Not saved");
    await expect(sold).not.toBeChecked();
    await page.locator("#stock-discard").click();
    await expect(sold).toBeChecked();
    await expect(button(page, "1-shelf")).toContainText("A");
    await expect(page.locator("#stock-unsaved")).toHaveCount(0);
  });

  test("a switch that the server refuses goes back, with the reason", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("data_table", "rights");
    const refund = page.getByRole("switch", { name: "Viewer Give money back" });
    await refund.click();
    await expect(page.locator("#rights")).toContainText("First let this role see payments.");
    await page.getByRole("switch", { name: "Viewer See payments" }).click();
    await expect(page.locator("#rights-unsaved")).toContainText("2 rows not saved");
  });
});

test.describe("the width of a column", () => {
  test.beforeEach(({ page }) => page.setViewportSize({ width: 1280, height: 900 }));
  const width = async (page: Page, key: string) =>
    Math.round((await page.locator(`#campaigns th[data-col=${key}]`).boundingBox())!.width);

  test("the arrow keys change it, the server keeps it, and Enter fits it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("data_table", "campaigns");
    const edge = page.getByRole("separator", { name: "Width of Campaign" });
    const before = await width(page, "name");
    await expect(edge).toHaveAttribute("aria-valuenow", String(before));
    await edge.focus();
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press("Shift+ArrowRight");
    expect(await width(page, "name")).toBe(before + 60);
    // a patch of something else keeps it
    await page.locator("#campaigns-sort-sales").click();
    await expect(page.locator("th[data-col=sales]")).toHaveAttribute("aria-sort", "ascending");
    expect(await width(page, "name")).toBe(before + 60);
    await edge.focus();
    await page.keyboard.press("Home");
    expect(await width(page, "name")).toBe(40);
    await page.keyboard.press("Enter");
    expect(await width(page, "name")).toBeGreaterThan(80);
  });

  test("a drag moves the edge with the pointer, and nothing on a phone", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("data_table", "campaigns");
    const edge = page.locator("#campaigns-width-visits");
    const box = (await edge.boundingBox())!;
    const before = await width(page, "visits");
    await page.mouse.move(box.x + 6, box.y + 10);
    await page.mouse.down();
    await page.mouse.move(box.x + 46, box.y + 10, { steps: 4 });
    expect(await width(page, "visits")).toBe(before + 40);
    await page.mouse.up();
    await expect(page.locator("th[data-col=visits]")).toHaveAttribute("style", /--w: ?\d+px/);
    expect(await width(page, "visits")).toBe(before + 40);

    await page.setViewportSize({ width: 390, height: 900 });
    expect(await overflow(page)).toBe(0);
    await expect(edge).toBeHidden();
  });

  test("in right-to-left the keys go the other way", async ({ page, gotoExample }) => {
    await gotoExample("data_table", "campaigns");
    await page.evaluate(() => document.documentElement.setAttribute("dir", "rtl"));
    const before = await width(page, "name");
    await page.locator("#campaigns-width-name").focus();
    await page.keyboard.press("ArrowLeft");
    expect(await width(page, "name")).toBe(before + 10);
  });
});

for (const size of [1280, 390]) {
  test(`more rows come on scroll, and the end is said, at ${size} px`, async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: size, height: 900 });
    await gotoExample("data_table", "log");
    const rows = page.locator("#log-body > tr:not([data-empty])");
    await expect(rows).toHaveCount(20);
    await page.waitForTimeout(400);
    await expect(rows).toHaveCount(20); // not before it is in view
    await expect(page.locator("#log-more-status")).toHaveText("");
    const before = await pushCount(page);
    await expect(async () => {
      await rows.last().scrollIntoViewIfNeeded({ timeout: 1000 });
      // the row for more stands under the last row
      await page.mouse.move(size / 2, 200);
      await page.mouse.wheel(0, 3000);
      expect(await rows.count()).toBe(70);
    }).toPass({ timeout: 15_000 });
    expect(await pushCount(page)).toBe(before + 3); // each part was asked for once
    await expect(page.locator("#log-more-status")).toHaveText("No more rows");
    await expect(page.locator("#log-more")).toHaveCount(0);
  });
}

test("the names in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("data_table", "edit", { locale: "sw" });
  await page.locator("#stock-row-1-stock-open").press("Enter");
  await page.keyboard.type("1");
  await page.keyboard.press("Enter");
  await expect(page.locator("#stock-unsaved")).toContainText("Safu 1 haijahifadhiwa");
  await gotoExample("data_table", "groups", { locale: "sw" });
  await expect(page.getByRole("button", { name: "Safu za Pwani" })).toBeVisible();
});
