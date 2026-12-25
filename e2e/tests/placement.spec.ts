// Side and alignment of the popups, measured in the browser.
import { test, expect } from "../fixtures/moja";

const box = (page, selector: string) =>
  page.locator(selector).evaluate((el) => {
    const r = el.getBoundingClientRect();
    return { left: r.left, right: r.right, top: r.top, bottom: r.bottom };
  });

test("a select list lines up with the end, or opens upwards", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("select", "position");
  await axeCheck(page);
  await page.getByRole("combobox", { name: "Ends together" }).click();
  await expect(page.locator("#select-end ui-select-content")).toBeVisible();
  await expect
    .poll(async () => {
      const list = await box(page, "#select-end ui-select-content");
      const button = await box(page, "#select-end button");
      return [
        Math.round(list.right - button.right),
        list.top >= button.bottom,
        list.left < button.left - 40,
      ];
    })
    .toEqual([0, true, true]);
  await page.keyboard.press("Escape");
  await page.getByRole("combobox", { name: "Opens upwards" }).click();
  await expect
    .poll(async () => {
      const list = await box(page, "#select-top ui-select-content");
      const button = await box(page, "#select-top button");
      return Math.round(button.top - list.bottom);
    })
    .toBe(4);
});

test("a hover card above the link, its end moved by 8 px", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("hover_card", "position");
  const link = page.getByRole("link", { name: "Branch in Arusha" });
  await link.hover();
  const card = page.locator("#hover-position ui-hover-card-content");
  await expect(card).toBeVisible();
  await expect
    .poll(async () => {
      const a = await box(page, "#hover-position ui-hover-card-content");
      const b = await box(page, "#hover-position a");
      return [
        a.bottom <= b.top,
        Math.abs(Math.abs(a.right - b.right) - 8) <= 1,
      ];
    })
    .toEqual([true, true]);
  await expect(card).toHaveCSS("opacity", "1");
  await axeCheck(page);
});
