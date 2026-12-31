// The rows as a file: what the browser saves, that the menu works with the keys, and which
// rows the server sends again after a change.
import { readFile } from "node:fs/promises";
import { test, expect, staticBase, type Page } from "../fixtures/moja";

const button = (page: Page) => page.locator("#invoices-file-export-button");
const file = async (page: Page, id: string) => {
  const waits = page.waitForEvent("download");
  await page.locator(`#invoices-file-export-${id}`).click();
  const download = await waits;
  return {
    name: download.suggestedFilename(),
    content: await readFile(await download.path()),
  };
};
const lines = (content: Buffer) =>
  content.toString("utf8").replace("\uFEFF", "").trimEnd().split("\r\n");

test.beforeEach(({ page }) =>
  page.setViewportSize({ width: 1100, height: 800 }),
);

test("saves every row as CSV, with plain numbers", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "export");
  await button(page).click();
  await expect(page.locator("#invoices-file-export-all")).toContainText("32");
  const { name, content } = await file(page, "all-csv");
  expect(name).toBe("invoices.csv");
  const rows = lines(content);
  expect(rows).toHaveLength(33);
  expect(rows[0]).toBe("Invoice,Customer,Date,Status,Amount");
  // the order of the table: the newest first
  expect(rows[1]).toMatch(/^INV-1032,\w+,2026-12-03,\w+,\d+$/);
  // the menu is closed, the focus is on its button, and a screen reader hears the end
  await expect(page.locator("#invoices-file-export")).not.toHaveAttribute(
    "open",
  );
  await expect(button(page)).toBeFocused();
  await expect(page.locator("#invoices-file-export-status")).toHaveText(
    "invoices.csv is saved. Rows: 32.",
  );
});

test("saves an Excel file", async ({ page, gotoExample }) => {
  await gotoExample("data_table", "export");
  await button(page).click();
  const { name, content } = await file(page, "all-xlsx");
  expect(name).toBe("invoices.xlsx");
  expect(content.subarray(0, 2).toString()).toBe("PK");
});

test("follows the filter, the chosen rows and the columns of the view", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "export");
  await page.getByRole("checkbox", { name: "Select row INV-1031" }).click();
  await page.getByRole("checkbox", { name: "Select row INV-1029" }).click();
  await page.locator("#invoices-file-view-button").click();
  await page.locator("#invoices-file-view-show-paid").click();
  await expect(page.getByRole("columnheader", { name: "Status" })).toHaveCount(
    0,
  );
  await button(page).click();
  // one menu at a time
  await expect(page.locator("#invoices-file-view")).not.toHaveAttribute("open");
  const chosen = lines((await file(page, "selected-csv")).content);
  expect(chosen[0]).toBe("Invoice,Customer,Date,Amount");
  expect(chosen.slice(1).map((line) => line.split(",")[0])).toEqual([
    "INV-1031",
    "INV-1029",
  ]);

  await page.getByRole("textbox", { name: "Customer" }).fill("amina");
  await expect(page.locator("#invoices-file tbody tr")).toHaveCount(4);
  await button(page).click();
  const found = lines((await file(page, "all-csv")).content).slice(1);
  expect(found).toHaveLength(4);
  for (const line of found) expect(line).toContain("Amina");
});

test("the menu opens and closes with the keys", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "export");
  await button(page).focus();
  await page.keyboard.press("Enter");
  await expect(page.locator("#invoices-file-export-all-xlsx")).toBeVisible();
  await page.locator("#invoices-file-export-all-xlsx").focus();
  await page.keyboard.press("Escape");
  await expect(page.locator("#invoices-file-export-all-xlsx")).toBeHidden();
  await expect(button(page)).toBeFocused();
});

test("the menu stays on a phone's screen", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 360, height: 700 });
  await gotoExample("data_table", "export");
  await button(page).click();
  const menu = (await page
    .locator("#invoices-file-export > div")
    .boundingBox())!;
  expect(menu.x).toBeGreaterThanOrEqual(0);
  expect(menu.x + menu.width).toBeLessThanOrEqual(360);
});

test("a row that did not change is not sent again", async ({
  page,
  gotoExample,
}) => {
  test.skip(!!staticBase, "the static site has no socket to count on");
  const got: string[] = [];
  page.on("websocket", (socket) =>
    socket.on("framereceived", ({ payload }) => got.push(String(payload))),
  );
  const sent = (table: string) =>
    new Set(got.join().match(new RegExp(`${table}-row-\\d+(?=-select)`, "g")));

  await gotoExample("data_table", "export");
  got.length = 0;
  await page.getByRole("checkbox", { name: "Select row INV-1031" }).click();
  await expect(page.locator("#invoices-file-status")).toHaveText(
    "1 row selected",
  );
  expect([...sent("invoices-file")]).toEqual(["invoices-file-row-31"]);

  await gotoExample("data_table", "parcels");
  const box = page.locator("#parcels [data-slot=table-container]");
  await box.evaluate((el) => void (el.scrollTop = 400));
  await expect(page.locator("#parcels-row-45")).toBeAttached();
  got.length = 0;
  await box.evaluate((el) => void (el.scrollTop = 800));
  await expect.poll(() => sent("parcels").size).toBeGreaterThan(0);
  // ten or twenty new ones, and not the forty that stay
  expect(sent("parcels").size).toBeLessThanOrEqual(20);
});
