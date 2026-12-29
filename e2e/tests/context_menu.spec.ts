// Behaviour of the context menu (M3-05): opening on a right-click, a long
// press and the keyboard's context-menu request; placement at the pointer;
// the APG Menu keys (arrows, Home and End, Enter and Space, Escape,
// typeahead, Right and Left into and out of a sub-menu); a choice that
// reaches the server once; a state the server sets with no echo; the menu
// open across server patches; ARIA that survives two ticks, a reconnect and a
// live navigation; geometry against shadcn/ui; and axe in both themes.
import type { Locator, Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["basic", "with_options", "with_shortcuts"] as const;

function menu(page: Page, root: string) {
  const scope = page.locator(`#${root}`);
  return {
    scope,
    area: scope.locator("ui-menu-context-trigger"),
    content: scope.locator("ui-menu-content"),
    sub: scope.locator("ui-menu-sub-content"),
    item: (role: string, name: string | RegExp) =>
      scope.getByRole(role, {
        name,
        exact: typeof name === "string",
      }),
  };
}

async function ready(area: Locator) {
  // UI SDK is defined after the LiveView joins; it then marks the area.
  await expect(area).toHaveAttribute("data-closed", "");
}

/** Waits until the popup is open and its open transition has finished. */
async function settled(content: Locator) {
  await expect(content).toBeVisible();
  await expect
    .poll(() =>
      content.evaluate(
        (el) =>
          !el.hasAttribute("data-starting-style") &&
          el.getAnimations().length === 0 &&
          getComputedStyle(el).opacity === "1",
      ),
    )
    .toBe(true);
}

/** Waits until the popup has closed and its close transition has finished. */
async function closed(content: Locator) {
  await expect(content).toBeHidden();
  await expect
    .poll(() =>
      content.evaluate(
        (el) =>
          !el.hasAttribute("data-ending-style") &&
          el.getAnimations().length === 0,
      ),
    )
    .toBe(true);
}

/** What the focus is on: an item's value, or its text. */
const focused = (page: Page) =>
  page.evaluate(() => {
    const el = document.activeElement as HTMLElement | null;
    return (
      el?.getAttribute("value") ??
      el?.textContent?.replace(/\s+/g, " ").trim() ??
      null
    );
  });

const count = async (page: Page, id: string) =>
  Number(await page.locator(`#${id}`).getAttribute("data-count"));

/** A right-click at a point inside the area. */
async function rightClick(area: Locator, x = 120, y = 60) {
  await area.click({ button: "right", position: { x, y } });
}

/**
 * The context-menu request a keyboard makes. The browser turns Shift+F10 or
 * the context-menu key into a `contextmenu` event on the focused element with
 * no pointer button; Playwright's key presses do not go through that step, so
 * this sends the event the browser would.
 */
async function keyboardContextMenu(area: Locator) {
  await area.evaluate((el) =>
    el.dispatchEvent(
      new MouseEvent("contextmenu", {
        bubbles: true,
        cancelable: true,
        composed: true,
        button: 0,
        buttons: 0,
        clientX: 0,
        clientY: 0,
      }),
    ),
  );
}

/** A touch held on the area, as the pointer events of a finger. */
async function touch(
  area: Locator,
  { holdMs, dx = 0 }: { holdMs: number; dx?: number },
) {
  const box = (await area.boundingBox())!;
  const x = box.x + 80;
  const y = box.y + 50;
  await area.evaluate(
    (el, p) => {
      const init = {
        pointerType: "touch",
        isPrimary: true,
        pointerId: 9,
        button: 0,
        bubbles: true,
        cancelable: true,
        composed: true,
      };
      el.dispatchEvent(
        new PointerEvent("pointerdown", {
          ...init,
          buttons: 1,
          clientX: p.x,
          clientY: p.y,
        }),
      );
    },
    { x, y },
  );
  if (dx) {
    await area.evaluate(
      (el, p) =>
        document.dispatchEvent(
          new PointerEvent("pointermove", {
            pointerType: "touch",
            isPrimary: true,
            pointerId: 9,
            buttons: 1,
            bubbles: true,
            clientX: p.x,
            clientY: p.y,
          }),
        ),
      { x: x + dx, y },
    );
  }
  await area.page().waitForTimeout(holdMs);
}

async function touchEnd(area: Locator) {
  await area.evaluate((el) =>
    document.dispatchEvent(
      new PointerEvent("pointerup", {
        pointerType: "touch",
        isPrimary: true,
        pointerId: 9,
        button: 0,
        bubbles: true,
      }),
    ),
  );
}

// The parts' ARIA, without the ids UI SDK generates (see the dropdown extras).
async function snapshot(page: Page, root: string) {
  return page.evaluate((root) => {
    const scope = document.getElementById(root)!;
    const keep = [
      "role",
      "aria-haspopup",
      "aria-expanded",
      "aria-checked",
      "aria-disabled",
      "tabindex",
      "data-closed",
      "data-checked",
      "data-unchecked",
      "data-disabled",
    ];
    const refs = ["aria-labelledby", "aria-controls", "aria-owns"];
    return [...scope.querySelectorAll("*")]
      .filter((el) => el.localName.startsWith("ui-"))
      .map((el) => ({
        tag: el.localName,
        ...Object.fromEntries(
          keep
            .filter(
              (a) =>
                el.hasAttribute(a) &&
                !(
                  a.startsWith("data-") &&
                  el.localName === "ui-menu-item-indicator"
                ) &&
                // The roving tab stop follows the highlight; only the area's counts.
                !(
                  a === "tabindex" && el.localName !== "ui-menu-context-trigger"
                ),
            )
            .map((a) => [a, el.getAttribute(a)]),
        ),
        refs: refs.filter((a) => el.hasAttribute(a)),
      }));
  }, root);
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

test.describe("opening", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("context_menu", "basic");
    await ready(menu(page, "page-menu").area);
  });

  test("a right-click opens the menu at the pointer", async ({ page }) => {
    const m = menu(page, "page-menu");
    const box = (await m.area.boundingBox())!;
    await rightClick(m.area, 120, 60);
    await settled(m.content);
    await expect(m.area).toHaveAttribute("data-open", "");
    const at = (await m.content.boundingBox())!;
    // shadcn's content starts at the pointer; UI SDK rounds to a pixel.
    expect(Math.abs(at.x - (box.x + 120))).toBeLessThanOrEqual(2);
    expect(Math.abs(at.y - (box.y + 60))).toBeLessThanOrEqual(2);
    expect(at.width).toBeGreaterThanOrEqual(128);
    // The area is not a menu button: it carries no aria-haspopup of its own.
    await expect(m.content).toHaveAttribute("role", "menu");
  });

  test("a second right-click in the area moves the open menu to the new point", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    const box = (await m.area.boundingBox())!;
    await rightClick(m.area, 20, 20);
    await settled(m.content);
    // A point the first menu does not cover.
    const x = box.width - 40;
    await rightClick(m.area, x, 100);
    await expect
      .poll(async () => Math.round((await m.content.boundingBox())!.x))
      .toBeGreaterThanOrEqual(Math.round(box.x + x - 2));
    const at = (await m.content.boundingBox())!;
    expect(Math.abs(at.y - (box.y + 100))).toBeLessThanOrEqual(2);
    await expect(m.content).toBeVisible();
  });

  test("a right-click near the corner of the window keeps the menu inside it", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    await page.setViewportSize({ width: 420, height: 320 });
    const box = (await m.area.boundingBox())!;
    await rightClick(m.area, box.width - 6, box.height - 6);
    await settled(m.content);
    const at = (await m.content.boundingBox())!;
    const view = page.viewportSize()!;
    expect(at.x).toBeGreaterThanOrEqual(0);
    expect(at.y).toBeGreaterThanOrEqual(0);
    expect(at.x + at.width).toBeLessThanOrEqual(view.width);
    expect(at.y + at.height).toBeLessThanOrEqual(view.height);
  });

  test("a click or a left press on the area opens nothing", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    await m.area.click();
    await page.waitForTimeout(300);
    await expect(m.content).toBeHidden();
    await expect(m.area).toHaveAttribute("data-closed", "");
  });

  test("the keyboard's context-menu request opens it on the first item", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    await m.area.focus();
    await keyboardContextMenu(m.area);
    await settled(m.content);
    await expect.poll(() => focused(page)).toBe("back");
    await expect(m.area).toHaveAttribute("data-open", "");
    // The area is a tab stop, so the keyboard can reach it.
    await page.keyboard.press("Escape");
    await closed(m.content);
    await expect(m.area).toBeFocused();
    await expect(m.area).toHaveAttribute("tabindex", "0");
  });

  test("Tab reaches the area, and the focus outline shows on it", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    await page.keyboard.press("Tab");
    await expect(m.area).toBeFocused();
    await expect
      .poll(() => m.area.evaluate((el) => getComputedStyle(el).outlineStyle))
      .toBe("solid");
  });

  test("a long press opens it at the touch point", async ({ page }) => {
    const m = menu(page, "page-menu");
    const box = (await m.area.boundingBox())!;
    await touch(m.area, { holdMs: 800 });
    await settled(m.content);
    const at = (await m.content.boundingBox())!;
    expect(Math.abs(at.x - (box.x + 80))).toBeLessThanOrEqual(2);
    expect(Math.abs(at.y - (box.y + 50))).toBeLessThanOrEqual(2);
    await touchEnd(m.area);
    // Lifting the finger does not choose what is under it.
    await page.waitForTimeout(300);
    await expect(m.content).toBeVisible();
    expect(await count(page, "page-menu-chosen")).toBe(0);
  });

  test("a short touch, or a touch that moves, opens nothing", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    await touch(m.area, { holdMs: 150 });
    await touchEnd(m.area);
    await page.waitForTimeout(700);
    await expect(m.content).toBeHidden();
    await touch(m.area, { holdMs: 800, dx: 60 });
    await touchEnd(m.area);
    await expect(m.content).toBeHidden();
  });
});

test.describe("keys (APG Menu)", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("context_menu", "basic");
    await ready(menu(page, "page-menu").area);
  });

  async function openByKeyboard(page: Page) {
    const m = menu(page, "page-menu");
    await m.area.focus();
    await keyboardContextMenu(m.area);
    await settled(m.content);
    await expect.poll(() => focused(page)).toBe("back");
    return m;
  }

  test("arrows move and wrap, skipping nothing but separators; disabled items take focus", async ({
    page,
  }) => {
    await openByKeyboard(page);
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("Forward");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("reload");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("print");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("back");
    await page.keyboard.press("ArrowUp");
    await expect.poll(() => focused(page)).toBe("print");
    await page.keyboard.press("Home");
    await expect.poll(() => focused(page)).toBe("back");
    await page.keyboard.press("End");
    await expect.poll(() => focused(page)).toBe("print");
  });

  test("typeahead moves to the item whose name starts with the text", async ({
    page,
  }) => {
    await openByKeyboard(page);
    await page.keyboard.type("p");
    await expect.poll(() => focused(page)).toBe("print");
    await page.waitForTimeout(1100); // let the typeahead buffer clear
    await page.keyboard.type("re");
    await expect.poll(() => focused(page)).toBe("reload");
  });

  test("Enter runs the item once, closes the menu and returns focus to the area", async ({
    page,
  }) => {
    const m = await openByKeyboard(page);
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Enter");
    await closed(m.content);
    await expect(page.locator("#page-menu-chosen")).toContainText("reload");
    await page.waitForTimeout(300);
    expect(await count(page, "page-menu-chosen")).toBe(1);
    await expect(m.area).toBeFocused();
  });

  test("Space runs the item; a disabled item does nothing and keeps the menu open", async ({
    page,
  }) => {
    const m = await openByKeyboard(page);
    await page.keyboard.press("ArrowDown"); // Forward (disabled)
    await page.keyboard.press("Enter");
    await page.keyboard.press("Space");
    await page.waitForTimeout(300);
    await expect(m.content).toBeVisible();
    expect(await count(page, "page-menu-chosen")).toBe(0);
    await page.keyboard.press("ArrowUp");
    await page.keyboard.press("Space");
    await closed(m.content);
    await expect(page.locator("#page-menu-chosen")).toContainText("back");
  });

  test("Escape closes and returns focus to the area; Tab closes and moves on", async ({
    page,
  }) => {
    const m = await openByKeyboard(page);
    await page.keyboard.press("Escape");
    await closed(m.content);
    await expect(m.area).toBeFocused();
    await keyboardContextMenu(m.area);
    await settled(m.content);
    await page.keyboard.press("Tab");
    await closed(m.content);
    await expect(m.area).not.toBeFocused();
  });

  test("a click on an item sends it once and closes the menu", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "page-menu");
    await rightClick(m.area);
    await settled(m.content);
    const before = await pushCount(page);
    await m.item("menuitem", "Print").click();
    await closed(m.content);
    await expect(page.locator("#page-menu-chosen")).toContainText("print");
    await page.waitForTimeout(300);
    expect(await count(page, "page-menu-chosen")).toBe(1);
    expect((await pushCount(page)) - before).toBe(1);
  });

  test("a click outside closes it", async ({ page }) => {
    const m = menu(page, "page-menu");
    await rightClick(m.area);
    await settled(m.content);
    await page.mouse.click(700, 500);
    await closed(m.content);
  });

  test("the keyboard-highlighted item shows shadcn's accent, with no outline", async ({
    page,
  }) => {
    await openByKeyboard(page);
    const item = menu(page, "page-menu").item("menuitem", "Back");
    await expect(item).toHaveAttribute("data-highlighted", "");
    const look = await item.evaluate((el) => {
      const probe = document.createElement("div");
      probe.style.backgroundColor = "var(--accent)";
      document.body.append(probe);
      const accent = getComputedStyle(probe).backgroundColor;
      probe.remove();
      const s = getComputedStyle(el);
      return { background: s.backgroundColor, accent, outline: s.outlineStyle };
    });
    expect(look.background).toBe(look.accent);
    expect(look.outline).toBe("none");
  });

  test("shape: an 8 px popup with 4 px padding, items of 6 px, 8rem at least", async ({
    page,
  }) => {
    const m = menu(page, "page-menu");
    await rightClick(m.area);
    await settled(m.content);
    const look = await m.content.evaluate((el) => {
      const s = getComputedStyle(el);
      const item = el.querySelector("[role=menuitem]")!;
      return {
        radius: s.borderTopLeftRadius,
        padding: s.paddingTop,
        itemRadius: getComputedStyle(item).borderTopLeftRadius,
        itemPaddingStart: getComputedStyle(item).paddingInlineStart,
      };
    });
    expect(look).toEqual({
      radius: corners.md,
      padding: "4px",
      itemRadius: corners.sm,
      itemPaddingStart: "32px", // the examples' items are inset
    });
  });

  test("the menu stays open across two server ticks, the focus kept", async ({
    page,
    serverTickWhileOpen,
  }) => {
    const m = await openByKeyboard(page);
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("Forward");
    const before = await snapshot(page, "page-menu");
    const tick = await page.locator("#example").getAttribute("data-tick");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await page.locator("#example").getAttribute("data-tick")).not.toBe(
      tick,
    );
    await expect(m.content).toBeVisible();
    expect(await focused(page)).toBe("Forward");
    expect(await snapshot(page, "page-menu")).toEqual(before);
  });

  test("ARIA survives two ticks, a reconnect and a live navigation away and back", async ({
    page,
    serverTickWhileOpen,
    reconnect,
  }) => {
    const m = menu(page, "page-menu");
    const fresh = await snapshot(page, "page-menu");
    await rightClick(m.area);
    await settled(m.content);
    await page.waitForTimeout(300);
    const open = await snapshot(page, "page-menu");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "page-menu")).toEqual(open);
    await page.keyboard.press("Escape");
    await closed(m.content);
    await page.waitForTimeout(300);
    const afterClose = await snapshot(page, "page-menu");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "page-menu")).toEqual(afterClose);

    await reconnect(page);
    expect(await snapshot(page, "page-menu")).toEqual(afterClose);
    await rightClick(m.area);
    await settled(m.content);
    await page.waitForTimeout(300);
    expect(await snapshot(page, "page-menu")).toEqual(open);
    await m.item("menuitem", "Reload").click();
    await expect(page.locator("#page-menu-chosen")).toContainText("reload");

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#page-menu")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/context_menu\/basic/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await ready(m.area);
    expect(await snapshot(page, "page-menu")).toEqual(fresh);
    await rightClick(m.area);
    await settled(m.content);
    await page.waitForTimeout(300);
    expect(await snapshot(page, "page-menu")).toEqual(open);
    await page.keyboard.press("Escape");
    await closed(m.content);
    await expect(m.area).toBeFocused();
  });
});

test.describe("a disabled area", () => {
  test("leaves the browser's own menu in place", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("context_menu", "basic");
    const m = menu(page, "page-menu");
    await ready(m.area);
    await m.area.evaluate((el) => el.setAttribute("disabled", ""));
    const prevented = await m.area.evaluate((el) => {
      const event = new MouseEvent("contextmenu", {
        bubbles: true,
        cancelable: true,
        button: 2,
      });
      el.dispatchEvent(event);
      return event.defaultPrevented;
    });
    expect(prevented).toBe(false);
    await expect(m.content).toBeHidden();
  });
});

test.describe("checkbox items, radio items and a sub-menu", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("context_menu", "with_options");
    await ready(menu(page, "options-menu").area);
  });

  const state = (page: Page) => page.locator("#options-menu-state");

  test("a checkbox item toggles, tells the server once and keeps the menu open", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "options-menu");
    await rightClick(m.area);
    await settled(m.content);
    const urls = m.item("menuitemcheckbox", "Show Full URLs");
    await expect(urls).toHaveAttribute("aria-checked", "false");
    await expect(m.item("menuitemcheckbox", "Show Bookmarks")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    const before = await pushCount(page);
    await urls.click();
    await expect(state(page)).toContainText("full URLs: true");
    await expect(urls).toHaveAttribute("aria-checked", "true");
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(m.content).toBeVisible();
  });

  test("Space on a radio item chooses it, and the other one clears", async ({
    page,
  }) => {
    const m = menu(page, "options-menu");
    await m.area.focus();
    await keyboardContextMenu(m.area);
    await settled(m.content);
    await page.keyboard.press("End");
    await expect.poll(() => focused(page)).toBe("juma");
    await expect(m.item("menuitemradio", "Amina Hassan")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await page.keyboard.press("ArrowUp");
    await expect.poll(() => focused(page)).toBe("amina");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Space");
    await expect(state(page)).toContainText("person: juma");
    await expect(m.item("menuitemradio", "Juma Mwita")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(m.item("menuitemradio", "Amina Hassan")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await expect(m.content).toBeVisible();
  });

  test("a sub-menu opens with ArrowRight on its first item, closes with ArrowLeft, and its item closes every level", async ({
    page,
  }) => {
    const m = menu(page, "options-menu");
    await m.area.focus();
    await keyboardContextMenu(m.area);
    await settled(m.content);
    await expect.poll(() => focused(page)).toBe("More Tools");
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await expect.poll(() => focused(page)).toBe("save_page");
    await page.keyboard.press("ArrowLeft");
    await closed(m.sub.first());
    await expect.poll(() => focused(page)).toBe("More Tools");
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await page.keyboard.press("Escape");
    await closed(m.sub.first());
    await expect(m.content).toBeVisible();
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await page.keyboard.press("End"); // Delete (destructive)
    await page.keyboard.press("Enter");
    await closed(m.sub.first());
    await closed(m.content);
    await expect(page.locator("#options-menu-chosen")).toContainText("delete");
    await expect(m.area).toBeFocused();
  });

  test("the sub-menu sits against its item, its first item level with it", async ({
    page,
  }) => {
    const m = menu(page, "options-menu");
    await rightClick(m.area, 40, 30);
    await settled(m.content);
    await m.scope.locator("ui-menu-sub-trigger").first().hover();
    await settled(m.sub.first());
    const trigger = (await m.scope
      .locator("ui-menu-sub-trigger")
      .first()
      .boundingBox())!;
    const sub = (await m.sub.first().boundingBox())!;
    const first = (await m.sub
      .first()
      .locator("ui-menu-item")
      .first()
      .boundingBox())!;
    expect(Math.abs(sub.x - (trigger.x + trigger.width))).toBeLessThanOrEqual(
      2,
    );
    expect(Math.abs(first.y - trigger.y)).toBeLessThanOrEqual(1);
  });

  test("the destructive item is red, and the indicators are shadcn's", async ({
    page,
  }) => {
    const m = menu(page, "options-menu");
    await rightClick(m.area);
    await settled(m.content);
    await m.scope.locator("ui-menu-sub-trigger").first().hover();
    await settled(m.sub.first());
    const colour = await m
      .item("menuitem", "Delete")
      .evaluate((el) => getComputedStyle(el).color);
    const destructive = await page.evaluate(() => {
      const probe = document.createElement("div");
      probe.style.color = "var(--destructive)";
      document.body.append(probe);
      const c = getComputedStyle(probe).color;
      probe.remove();
      return c;
    });
    expect(colour).toBe(destructive);
    const dot = await m
      .item("menuitemradio", "Amina Hassan")
      .locator("ui-menu-item-indicator svg")
      .boundingBox();
    expect(dot!.width).toBeCloseTo(8, 0);
  });

  test("a state the server sets shows, and is not sent back", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "options-menu");
    await rightClick(m.area);
    await settled(m.content);
    const bookmarks = m.item("menuitemcheckbox", "Show Bookmarks");
    await expect(bookmarks).toHaveAttribute("aria-checked", "true");
    await page.keyboard.press("Escape");
    await closed(m.content);

    const before = await pushCount(page);
    await page.locator("#options-reset").click();
    await expect(state(page)).toContainText("Bookmarks: false");
    await expect(state(page)).toContainText("person: juma");
    await rightClick(m.area);
    await settled(m.content);
    await expect(bookmarks).toHaveAttribute("aria-checked", "false");
    await expect(m.item("menuitemradio", "Juma Mwita")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(m.item("menuitemradio", "Amina Hassan")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await page.waitForTimeout(300);
    // One push: the button's own click. No change event came back.
    expect((await pushCount(page)) - before).toBe(1);
    // A person's choice after the server's still works.
    await bookmarks.click();
    await expect(bookmarks).toHaveAttribute("aria-checked", "true");
    await expect(state(page)).toContainText("Bookmarks: true");
  });
});

test.describe("languages", () => {
  test("Kiswahili: the area and the items", async ({ page, gotoExample }) => {
    await gotoExample("context_menu", "basic", { locale: "sw" });
    const m = menu(page, "page-menu");
    await ready(m.area);
    await expect(m.area).toContainText("Bofya kulia hapa");
    await rightClick(m.area);
    await settled(m.content);
    await expect(m.item("menuitem", "Rudi nyuma")).toBeVisible();
    await expect(m.item("menuitem", "Pakia upya")).toBeVisible();
    await expect(page.locator("#page-menu-chosen")).toContainText(
      "Bado hujachagua chochote",
    );
  });
});

test.describe("axe", () => {
  // Four axe runs per test; slow in an emulated container.
  test.slow();
  for (const example of EXAMPLES) {
    test(`${example}: closed and open, both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("context_menu", example, { theme });
        const area = page.locator("ui-menu-context-trigger").first();
        await ready(area);
        await axeCheck(page);
        await rightClick(area);
        await settled(page.locator("ui-menu-content").first());
        await axeCheck(page);
        if (example === "with_options") {
          await page.locator("ui-menu-sub-trigger").first().hover();
          await settled(page.locator("ui-menu-sub-content").first());
          await axeCheck(page);
        }
      });
    });
  }
});
