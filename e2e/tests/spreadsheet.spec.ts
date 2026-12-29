// Spreadsheet: one tab stop, ranges, the clipboard as text with tabs, fill, undo, and
// text that is being typed while the server patches.
import type { Page } from "@playwright/test";
import { test, expect, pushCount, serverTickWhileOpen, reconnect, staticPath } from "../fixtures/moja";

const at = (page: Page, r: number, c: number, id = "sheet") => page.locator(`#${id}-${r}-${c}`);
const chosen = (page: Page) => page.locator("#sheet [role=gridcell][aria-selected=true]");
const field = (page: Page) => page.locator("#sheet-editor input, #sheet-editor select");

// The clipboard events themselves, so that no engine asks for a permission.
const paste = (page: Page, text: string) =>
  page.evaluate((text) => {
    const data = new DataTransfer();
    data.setData("text/plain", text);
    const event = new ClipboardEvent("paste", { bubbles: true, cancelable: true });
    Object.defineProperty(event, "clipboardData", { value: data });
    document.activeElement!.dispatchEvent(event);
  }, text);
const copy = (page: Page, type = "copy") =>
  page.evaluate((type) => {
    const data = new DataTransfer();
    const event = new ClipboardEvent(type, { bubbles: true, cancelable: true });
    Object.defineProperty(event, "clipboardData", { value: data });
    document.activeElement!.dispatchEvent(event);
    return data.getData("text/plain");
  }, type);

test("axe on every example, wide and narrow", async ({ page, gotoExample, axeCheck, forEachTheme }) => {
  test.slow();
  await forEachTheme(async (theme) => {
    for (const width of [1280, 390]) {
      await page.setViewportSize({ width, height: 900 });
      for (const example of ["basic", "budget", "roster", "readonly"]) {
        await gotoExample("spreadsheet", example, { theme });
        await axeCheck(page);
        const over = await page.evaluate(
          () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
        );
        expect(over, example).toBe(0);
      }
    }
  });
});

test("one tab stop, arrows move, Shift makes a range, and the line adds it up", async ({ page, gotoExample }) => {
  await gotoExample("spreadsheet", "basic");
  await expect(page.locator("#sheet [role=gridcell][tabindex='0']")).toHaveCount(1);
  await at(page, 0, 0).focus();
  await page.keyboard.press("ArrowRight");
  await expect(at(page, 0, 1)).toBeFocused();
  await page.keyboard.press("Shift+ArrowDown");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(chosen(page)).toHaveCount(4);
  await expect(page.locator("#sheet-sum")).toHaveText("Cells: 4 · Sum: 21,550 · Average: 5,387.5");
  await serverTickWhileOpen(page);
  await expect(chosen(page)).toHaveCount(4);
  await expect(at(page, 1, 2)).toBeFocused();
  await page.keyboard.press("Escape");
  await expect(chosen(page)).toHaveCount(1);
  await page.keyboard.press("Control+End");
  await expect(at(page, 4, 5)).toBeFocused();
  await page.keyboard.press("Control+a");
  await expect(chosen(page)).toHaveCount(30);
});

test("a drag with the mouse chooses a range", async ({ page, gotoExample }) => {
  await gotoExample("spreadsheet", "basic");
  await at(page, 0, 0).hover();
  await page.mouse.down();
  await at(page, 2, 1).hover();
  await page.mouse.up();
  await expect(chosen(page)).toHaveCount(6);
});

test("a letter starts typing, patches and a reconnect keep it, Enter goes down", async ({ page, gotoExample }) => {
  await gotoExample("spreadsheet", "basic");
  await at(page, 0, 0).click();
  await page.keyboard.type("Red ri");
  await serverTickWhileOpen(page);
  await expect(field(page)).toBeFocused();
  await page.keyboard.type("ce");
  await expect(field(page)).toHaveValue("Red rice");
  await reconnect(page);
  await expect(field(page)).toHaveValue("Red rice");
  await page.keyboard.press("Enter");
  await expect(at(page, 0, 0)).toContainText("Red rice");
  await expect(at(page, 1, 0)).toBeFocused();
  const before = await pushCount(page);
  await page.keyboard.press("F2");
  await page.keyboard.type("zzz");
  await page.keyboard.press("Escape");
  await expect(at(page, 1, 0)).toBeFocused();
  await expect(at(page, 1, 0)).toContainText("Beans");
  expect(await pushCount(page)).toBe(before);
});

test("copy gives text with tabs, and a paste is one event and one step to undo", async ({ page, gotoExample }) => {
  await gotoExample("spreadsheet", "basic");
  await at(page, 0, 1).click();
  await page.keyboard.press("Shift+ArrowRight");
  await page.keyboard.press("Shift+ArrowDown");
  expect(await copy(page)).toBe("42\t18000\n8\t3500");
  await expect(page.locator("#sheet-live")).toHaveText("Cells copied: 4");

  await at(page, 2, 1).click();
  const before = await pushCount(page);
  await paste(page, "11\t-4\r\n12\t1,300\r\n");
  await expect(at(page, 2, 1)).toContainText("11");
  await expect(at(page, 3, 2)).toContainText("1300");
  expect(await pushCount(page)).toBe(before + 1);
  // one cell is refused, the others are kept
  await expect(at(page, 2, 2)).toHaveAttribute("aria-invalid", "true");
  await expect(page.locator("#sheet [role=alert]")).toContainText("Price in TZS, row 3: Not below zero.");
  await expect(page.locator("#sheet-save")).toHaveAttribute("aria-disabled", "true");

  await page.keyboard.press("Control+z");
  await expect(at(page, 2, 1)).toHaveText("0");
  await expect(at(page, 3, 2)).toHaveText("4200");
  await expect(page.locator("#sheet [role=alert]")).toHaveCount(0);
  await page.keyboard.press("Control+y");
  await expect(at(page, 2, 1)).toContainText("11");
});

test("one value fills the range; fill down, clear and cut", async ({ page, gotoExample }) => {
  await gotoExample("spreadsheet", "basic");
  await at(page, 0, 1).click();
  await page.keyboard.press("Control+Shift+ArrowDown");
  await paste(page, "7");
  for (let r = 0; r < 5; r++) await expect(at(page, r, 1)).toContainText("7");
  await at(page, 0, 4).click();
  await page.keyboard.press("Control+Shift+ArrowDown");
  await page.keyboard.press("Control+d");
  await expect(at(page, 4, 4)).toContainText("A");
  await at(page, 0, 0).click();
  await page.keyboard.press("Delete");
  await expect(at(page, 0, 0)).not.toContainText("Rice");
  await page.keyboard.press("Control+z");
  await expect(at(page, 0, 0)).toHaveText("Rice, 5 kg");
  expect(await copy(page, "cut")).toBe("Rice, 5 kg");
  await expect(at(page, 0, 0)).not.toContainText("Rice");
});

test("a read-only cell takes nothing, a switch turns, Save keeps", async ({ page, gotoExample }) => {
  await gotoExample("spreadsheet", "basic");
  await at(page, 0, 3).click();
  const before = await pushCount(page);
  await page.keyboard.type("5");
  await paste(page, "5");
  expect(await pushCount(page)).toBe(before);
  await at(page, 0, 5).click();
  await page.keyboard.press("Space");
  await expect(at(page, 0, 5)).toContainText("No");
  await page.locator("#sheet-save").click();
  await expect(page.locator("#sheet-save")).toHaveCount(0);
  await expect(at(page, 0, 5)).toHaveText("No");
});

test("a tap chooses and a second tap opens", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ hasTouch: true, viewport: { width: 390, height: 800 }, baseURL });
  const page = await context.newPage();
  await page.goto(staticPath("/examples/spreadsheet/basic?locale=en"));
  await page.locator("[data-phx-main].phx-connected").waitFor({ state: "attached" });
  await at(page, 1, 0).tap();
  await expect(at(page, 1, 0)).toHaveAttribute("aria-selected", "true");
  await expect(field(page)).toHaveCount(0);
  await at(page, 1, 0).tap();
  await expect(field(page)).toBeFocused();
  await context.close();
});
