// Parts that do the same work look and act the same, whichever component they
// are in: the button of every picker is the box of a select, the rows of every
// list have one cursor, and the bars over a calendar and a plan are one bar.
import type { Locator, Page } from "@playwright/test";
import { test, expect } from "../fixtures/moja";

const button = (page: Page) =>
  page.locator("#example-root button:visible").first();

const look = (l: Locator) =>
  l.evaluate(async (e) => {
    // Not a colour on its way to another.
    await Promise.allSettled(e.getAnimations().map((move) => move.finished));
    const s = getComputedStyle(e);
    return {
      height: Math.round(e.getBoundingClientRect().height),
      corner: s.borderTopLeftRadius,
      border: `${s.borderTopWidth} ${s.borderTopStyle} ${s.borderTopColor}`,
      background: s.backgroundColor,
      shadow: s.boxShadow,
      text: `${s.fontSize} ${s.fontWeight}`,
      cursor: s.cursor,
      moves: `${s.transitionProperty} ${s.transitionDuration}`,
    };
  });

for (const theme of ["light", "dark"] as const)
  test(`the button of every picker is the box of a select (${theme})`, async ({
    page,
    gotoExample,
  }) => {
    test.slow(); // Five pages.
    const looks = async (name: string, example: string) => {
      await gotoExample(name, example, { theme });
      await page.mouse.move(0, 0);
      await page.waitForTimeout(200);
      const rest = await look(button(page));
      await button(page).hover();
      await page.waitForTimeout(200);
      return { rest, hover: await look(button(page)) };
    };
    const select = await looks("select", "basic");
    for (const [name, example] of [
      ["combobox", "static"],
      ["date_picker", "basic"],
      ["cascader", "basic"],
      ["color_picker", "basic"],
    ])
      expect.soft(await looks(name, example), name).toEqual(select);
  });

test("the levels of a cascader are as wide as its button", async ({
  page,
  gotoExample,
  expectAligned,
}) => {
  await gotoExample("cascader", "basic");
  const trigger = button(page);
  await trigger.click();
  const list = page.locator("#example-root ui-popover-content");
  await expect(list).toBeVisible();
  await expectAligned(list, trigger, {
    side: "bottom",
    offset: 4,
    align: "start",
    matchWidth: true,
  });
});

test("the rows of every list have the cursor of a select's options", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("cascader", "basic");
  await button(page).click();
  await expect(page.locator("[data-columns] button").first()).toHaveCSS(
    "cursor",
    "default",
  );
  await gotoExample("filter_builder", "basic");
  await page.getByRole("button", { name: "Add filter" }).click();
  await expect(
    page.getByRole("button", { name: "Tenant", exact: true }),
  ).toHaveCSS("cursor", "default");
  await expect(page.locator("[data-remove]").first()).toHaveCSS(
    "cursor",
    "default",
  );
});

test("the bars over a calendar and a plan are one bar", async ({
  page,
  gotoExample,
}) => {
  const bar = async (name: string, example: string, slot: string) => {
    await gotoExample(name, example);
    const it = page.locator(`[data-slot=${slot}]`);
    const menu = it.locator("[aria-haspopup=menu]");
    const next = it.getByRole("button", { name: /^Next/ });
    const frame = it.locator("xpath=..");
    const place = (l: Locator) =>
      l.evaluate((el) => {
        const [a, b] = [el, el.closest("[class*=border-b]")!].map((e) =>
          e.getBoundingClientRect(),
        );
        return [a.top - b.top, a.height].map(Math.round);
      });
    await page.mouse.move(0, 0);
    const looks = {
      bar: await look(it),
      // The rows below have a text size of their own.
      frame: { ...(await look(frame)), height: 0, text: "" },
      today: await look(it.getByRole("button", { name: "Today" })),
      menu: await look(menu),
      next: await look(next),
      title: await look(it.locator("[data-slot$=-title]")),
      places: [await place(menu), await place(next)],
    };
    await menu.click();
    const items = page.getByRole("menuitemradio");
    await expect(items.first()).toBeVisible();
    return {
      ...looks,
      popup: { ...(await look(page.getByRole("menu"))), height: 0 },
      item: await look(items.last()),
      key: await look(items.last().locator("kbd")),
    };
  };
  expect(await bar("gantt", "project", "gantt-controls")).toEqual(
    await bar("event_calendar", "team", "event-calendar-bar"),
  );
});
