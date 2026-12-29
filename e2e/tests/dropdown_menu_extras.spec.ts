// Behaviour of the dropdown menu's extras (M3-05): checkbox items, radio items
// and sub-menus. APG Menu keys (arrows, Home and End, Enter and Space,
// Escape, typeahead, Right and Left into and out of a sub-menu), a choice that
// reaches the server once, a state the server sets with no echo, the menu
// open across server patches, ARIA that survives two ticks, a reconnect and a
// live navigation, geometry against shadcn/ui, and axe in both themes.
import type { Locator, Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = [
  "checkbox_items",
  "radio_group",
  "sub_menu",
  "server_state",
] as const;

function menu(page: Page, root: string) {
  const scope = page.locator(`#${root}`);
  return {
    scope,
    trigger: scope.locator("ui-menu-trigger button"),
    content: scope.locator("ui-menu-content"),
    sub: scope.locator("ui-menu-sub-content"),
    item: (role: string, name: string) =>
      scope.getByRole(role, { name, exact: true }),
  };
}

async function ready(trigger: Locator) {
  // UI SDK is defined after the LiveView joins; it then marks the button.
  await expect(trigger).toHaveAttribute("aria-haspopup", "menu");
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

async function openWithKeyboard(
  page: Page,
  trigger: Locator,
  content: Locator,
) {
  await trigger.focus();
  await page.keyboard.press("Enter");
  await settled(content);
}

// The parts' ARIA, without the ids UI SDK generates, so the snapshot of a menu
// that was mounted again (live navigation) can be compared with the first.
async function snapshot(page: Page, root: string) {
  return page.evaluate((root) => {
    const scope = document.getElementById(root)!;
    const keep = [
      "role",
      "aria-haspopup",
      "aria-expanded",
      "aria-checked",
      "aria-disabled",
      "aria-orientation",
      "data-checked",
      "data-unchecked",
      "data-disabled",
    ];
    const refs = ["aria-labelledby", "aria-controls", "aria-owns"];
    return [...scope.querySelectorAll("*")]
      .filter(
        (el) => el.localName.startsWith("ui-") || el.localName === "button",
      )
      .map((el) => ({
        tag: el.localName,
        ...Object.fromEntries(
          keep
            // The check mark's own data-checked comes and goes with its item.
            .filter(
              (a) =>
                el.hasAttribute(a) &&
                !(
                  a.startsWith("data-") &&
                  el.localName === "ui-menu-item-indicator"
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

test.describe("checkbox items", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu_extras", "checkbox_items");
    await ready(menu(page, "view-menu").trigger);
  });

  test("they are menuitemcheckbox, with their state in aria-checked", async ({
    page,
  }) => {
    const m = menu(page, "view-menu");
    await m.trigger.click();
    await settled(m.content);
    const bar = m.item("menuitemcheckbox", "Status Bar");
    await expect(bar).toHaveAttribute("aria-checked", "true");
    await expect(bar).toHaveAttribute("data-checked", "");
    const panel = m.item("menuitemcheckbox", "Panel");
    await expect(panel).toHaveAttribute("aria-checked", "false");
    await expect(panel).toHaveAttribute("data-unchecked", "");
    const disabled = m.item("menuitemcheckbox", "Activity Bar");
    await expect(disabled).toHaveAttribute("aria-disabled", "true");
    // The check mark shows only on a checked item.
    await expect(bar.locator("ui-menu-item-indicator svg")).toBeVisible();
    await expect(panel.locator("ui-menu-item-indicator svg")).toBeHidden();
  });

  test("Space and Enter toggle the focused item and keep the menu open", async ({
    page,
  }) => {
    const m = menu(page, "view-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await expect.poll(() => focused(page)).toBe("status_bar");
    await page.keyboard.press("ArrowDown"); // Activity Bar (disabled)
    await page.keyboard.press("ArrowDown"); // Panel
    await expect.poll(() => focused(page)).toBe("panel");
    await page.keyboard.press("Space");
    await expect(m.item("menuitemcheckbox", "Panel")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(m.content).toBeVisible();
    await expect(page.locator("#view-menu-last")).toContainText("panel is on");
    await page.keyboard.press("Enter");
    await expect(m.item("menuitemcheckbox", "Panel")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await expect(m.content).toBeVisible();
    await expect(page.locator("#view-menu-last")).toContainText("panel is off");
    expect(await count(page, "view-menu-last")).toBe(2);
    await expect.poll(() => focused(page)).toBe("panel");
  });

  test("a click toggles it, sends the change once and keeps the menu open", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "view-menu");
    await m.trigger.click();
    await settled(m.content);
    const before = await pushCount(page);
    await m.item("menuitemcheckbox", "Status Bar").click();
    await expect(m.item("menuitemcheckbox", "Status Bar")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await expect(page.locator("#view-menu-last")).toContainText(
      "status_bar is off",
    );
    await page.waitForTimeout(300);
    expect(await count(page, "view-menu-last")).toBe(1);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(m.content).toBeVisible();
  });

  test("a disabled item takes focus and does nothing", async ({ page }) => {
    const m = menu(page, "view-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("activity_bar");
    await page.keyboard.press("Space");
    await page.keyboard.press("Enter");
    await expect(m.item("menuitemcheckbox", "Activity Bar")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await page.waitForTimeout(300);
    expect(await count(page, "view-menu-last")).toBe(0);
    await expect(m.content).toBeVisible();
  });

  test("typeahead finds the item by its name; Escape returns focus to the trigger", async ({
    page,
  }) => {
    const m = menu(page, "view-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await page.keyboard.type("p");
    await expect.poll(() => focused(page)).toBe("panel");
    await page.keyboard.press("Escape");
    await closed(m.content);
    await expect(m.trigger).toBeFocused();
  });

  test("the keyboard-highlighted item shows shadcn's accent, with no outline", async ({
    page,
  }) => {
    const m = menu(page, "view-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    const item = m.item("menuitemcheckbox", "Panel");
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

  test("shape: room for the indicator at the start, a rounded-sm radius, the indicator 14 px", async ({
    page,
  }) => {
    const m = menu(page, "view-menu");
    await m.trigger.click();
    await settled(m.content);
    const look = await m
      .item("menuitemcheckbox", "Status Bar")
      .evaluate((el) => {
        const s = getComputedStyle(el);
        const span = el.querySelector(":scope > span")!;
        const box = el.getBoundingClientRect();
        const spanBox = span.getBoundingClientRect();
        return {
          radius: s.borderTopLeftRadius,
          paddingStart: s.paddingInlineStart,
          height: box.height,
          indicatorOffset: spanBox.left - box.left,
          indicatorSize: spanBox.width,
        };
      });
    expect(look.radius).toBe(corners.sm);
    expect(look.paddingStart).toBe("32px");
    expect(look.height).toBeGreaterThanOrEqual(32);
    expect(look.indicatorOffset).toBeCloseTo(8, 0);
    expect(look.indicatorSize).toBeCloseTo(14, 0);
  });

  test("the menu stays open across two server ticks, the state and focus kept", async ({
    page,
    serverTickWhileOpen,
  }) => {
    const m = menu(page, "view-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Space");
    await expect(page.locator("#view-menu-last")).toContainText("panel is on");
    const tick = await page.locator("#example").getAttribute("data-tick");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await page.locator("#example").getAttribute("data-tick")).not.toBe(
      tick,
    );
    await expect(m.content).toBeVisible();
    await expect(m.item("menuitemcheckbox", "Panel")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    expect(await focused(page)).toBe("panel");
    await page.keyboard.press("ArrowUp");
    await expect.poll(() => focused(page)).toBe("activity_bar");
  });
});

test.describe("radio items", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu_extras", "radio_group");
    await ready(menu(page, "position-menu").trigger);
  });

  test("they are menuitemradio and exactly one is checked", async ({
    page,
  }) => {
    const m = menu(page, "position-menu");
    await m.trigger.click();
    await settled(m.content);
    await expect(m.item("menuitemradio", "Bottom")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(m.item("menuitemradio", "Top")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await expect(m.item("menuitemradio", "Right")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    // The dot shows on the chosen item only, 8 px across (shadcn's size-2).
    await expect(
      m.item("menuitemradio", "Bottom").locator("ui-menu-item-indicator svg"),
    ).toBeVisible();
    await expect(
      m.item("menuitemradio", "Top").locator("ui-menu-item-indicator svg"),
    ).toBeHidden();
    const box = await m
      .item("menuitemradio", "Bottom")
      .locator("ui-menu-item-indicator svg")
      .boundingBox();
    expect(box!.width).toBeCloseTo(8, 0);
  });

  test("Enter chooses the focused item, keeps the menu open and tells the server once", async ({
    page,
  }) => {
    const m = menu(page, "position-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await expect.poll(() => focused(page)).toBe("top");
    await page.keyboard.press("Enter");
    await expect(m.item("menuitemradio", "Top")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(m.item("menuitemradio", "Bottom")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await expect(page.locator("#position-menu-chosen")).toContainText(
      "Position: top",
    );
    await page.waitForTimeout(300);
    expect(await count(page, "position-menu-chosen")).toBe(1);
    await expect(m.content).toBeVisible();
    await page.keyboard.press("End");
    await page.keyboard.press("Space");
    await expect(page.locator("#position-menu-chosen")).toContainText(
      "Position: right",
    );
    expect(await count(page, "position-menu-chosen")).toBe(2);
  });

  test("a click chooses it; choosing the chosen item again changes nothing", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "position-menu");
    await m.trigger.click();
    await settled(m.content);
    await m.item("menuitemradio", "Right").click();
    await expect(page.locator("#position-menu-chosen")).toContainText(
      "Position: right",
    );
    const after = await pushCount(page);
    await m.item("menuitemradio", "Right").click();
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(after);
    expect(await count(page, "position-menu-chosen")).toBe(1);
    await expect(m.content).toBeVisible();
  });

  test("typeahead moves between radio items", async ({ page }) => {
    const m = menu(page, "position-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await page.keyboard.type("r");
    await expect.poll(() => focused(page)).toBe("right");
    await page.waitForTimeout(1100); // let the typeahead buffer clear
    await page.keyboard.type("t");
    await expect.poll(() => focused(page)).toBe("top");
  });
});

test.describe("sub-menus", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu_extras", "sub_menu");
    await ready(menu(page, "tools-menu").trigger);
  });

  /** Opens the menu with the keyboard and moves to "More Tools". */
  async function toMoreTools(page: Page) {
    const m = menu(page, "tools-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await page.keyboard.press("ArrowDown"); // New Window
    await page.keyboard.press("ArrowDown"); // More Tools
    await expect.poll(() => focused(page)).toBe("More Tools");
    return m;
  }

  test("the trigger is a menuitem with aria-haspopup, closed until opened", async ({
    page,
  }) => {
    const m = menu(page, "tools-menu");
    await m.trigger.click();
    await settled(m.content);
    const trigger = m.scope.locator("ui-menu-sub-trigger").first();
    await expect(trigger).toHaveAttribute("role", "menuitem");
    await expect(trigger).toHaveAttribute("aria-haspopup", "menu");
    await expect(trigger).toHaveAttribute("aria-expanded", "false");
    await expect(m.sub.first()).toBeHidden();
    await expect(trigger.locator("svg")).toBeVisible();
  });

  test("ArrowRight opens the sub-menu on its first item; ArrowLeft closes it and returns", async ({
    page,
  }) => {
    const m = await toMoreTools(page);
    const trigger = m.scope.locator("ui-menu-sub-trigger").first();
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await expect(trigger).toHaveAttribute("aria-expanded", "true");
    await expect.poll(() => focused(page)).toBe("save_page");
    await page.keyboard.press("ArrowLeft");
    await closed(m.sub.first());
    await expect.poll(() => focused(page)).toBe("More Tools");
    await expect(trigger).toHaveAttribute("aria-expanded", "false");
    await expect(m.content).toBeVisible();
  });

  test("Enter and Space on the sub-menu item open it too", async ({ page }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("Enter");
    await settled(m.sub.first());
    await expect.poll(() => focused(page)).toBe("save_page");
    await page.keyboard.press("ArrowLeft");
    await closed(m.sub.first());
    await page.keyboard.press("Space");
    await settled(m.sub.first());
    await expect.poll(() => focused(page)).toBe("save_page");
  });

  test("Escape closes the sub-menu only; a second Escape closes the menu and returns focus", async ({
    page,
  }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await page.keyboard.press("Escape");
    await closed(m.sub.first());
    await expect(m.content).toBeVisible();
    await expect.poll(() => focused(page)).toBe("More Tools");
    await page.keyboard.press("Escape");
    await closed(m.content);
    await expect(m.trigger).toBeFocused();
  });

  test("inside the sub-menu: arrows wrap, Home and End, typeahead", async ({
    page,
  }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await expect.poll(() => focused(page)).toBe("save_page");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("shortcut");
    await page.keyboard.press("ArrowDown"); // the nested sub-menu's item
    await expect.poll(() => focused(page)).toBe("Developer");
    await page.keyboard.press("ArrowDown"); // wraps
    await expect.poll(() => focused(page)).toBe("save_page");
    await page.keyboard.press("ArrowUp"); // wraps back
    await expect.poll(() => focused(page)).toBe("Developer");
    await page.keyboard.press("Home");
    await expect.poll(() => focused(page)).toBe("save_page");
    await page.keyboard.press("End");
    await expect.poll(() => focused(page)).toBe("Developer");
    await page.keyboard.type("c");
    await expect.poll(() => focused(page)).toBe("shortcut");
  });

  test("a sub-menu inside a sub-menu: Right goes in, Left comes out, level by level", async ({
    page,
  }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await page.keyboard.press("End"); // Developer
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.nth(1));
    await expect.poll(() => focused(page)).toBe("inspect");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("console");
    await page.keyboard.press("ArrowLeft");
    await closed(m.sub.nth(1));
    await expect(m.sub.first()).toBeVisible();
    await expect.poll(() => focused(page)).toBe("Developer");
    await page.keyboard.press("ArrowLeft");
    await closed(m.sub.first());
    await expect.poll(() => focused(page)).toBe("More Tools");
    await expect(m.content).toBeVisible();
  });

  test("Enter on a sub-menu item sends on_select once, closes every level and returns focus", async ({
    page,
  }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    await page.keyboard.press("ArrowDown"); // Create Shortcut...
    await page.keyboard.press("Enter");
    await closed(m.sub.first());
    await closed(m.content);
    await expect(page.locator("#tools-menu-chosen")).toContainText("shortcut");
    await page.waitForTimeout(300);
    expect(await count(page, "tools-menu-chosen")).toBe(1);
    await expect(m.trigger).toBeFocused();
  });

  test("with a pointer: hovering the item opens the sub-menu, a click on its item sends it once", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "tools-menu");
    await m.trigger.click();
    await settled(m.content);
    await m.scope.locator("ui-menu-sub-trigger").first().hover();
    await settled(m.sub.first());
    const before = await pushCount(page);
    await m.item("menuitem", "Save Page... ⌘S").click();
    await expect(page.locator("#tools-menu-chosen")).toContainText("save_page");
    await page.waitForTimeout(300);
    expect(await count(page, "tools-menu-chosen")).toBe(1);
    expect((await pushCount(page)) - before).toBe(1);
    await closed(m.content);
  });

  test("the sub-menu sits against its item, its first item level with it", async ({
    page,
  }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowRight");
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
    // The sub-menu starts at the item's end edge, and the item inside it is
    // level with the trigger (shadcn's sub-content has the same 4 px padding).
    expect(Math.abs(sub.x - (trigger.x + trigger.width))).toBeLessThanOrEqual(
      2,
    );
    expect(Math.abs(first.y - trigger.y)).toBeLessThanOrEqual(1);
    const look = await m.sub.first().evaluate((el) => {
      const s = getComputedStyle(el);
      return { radius: s.borderTopLeftRadius, padding: s.paddingTop };
    });
    expect(look).toEqual({ radius: corners.md, padding: "4px" });
  });

  test("in right-to-left text the keys and the side are reversed", async ({
    page,
  }) => {
    await page.evaluate(() => (document.documentElement.dir = "rtl"));
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowLeft");
    await settled(m.sub.first());
    await expect.poll(() => focused(page)).toBe("save_page");
    const trigger = (await m.scope
      .locator("ui-menu-sub-trigger")
      .first()
      .boundingBox())!;
    const sub = (await m.sub.first().boundingBox())!;
    expect(sub.x + sub.width).toBeLessThanOrEqual(trigger.x + trigger.width);
    expect(sub.x).toBeLessThan(trigger.x);
    await page.keyboard.press("ArrowRight");
    await closed(m.sub.first());
    await expect.poll(() => focused(page)).toBe("More Tools");
  });

  test("the menu stays open across two server ticks with the sub-menu open", async ({
    page,
    serverTickWhileOpen,
  }) => {
    const m = await toMoreTools(page);
    await page.keyboard.press("ArrowRight");
    await settled(m.sub.first());
    const before = await snapshot(page, "tools-menu");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(m.sub.first()).toBeVisible();
    await expect.poll(() => focused(page)).toBe("save_page");
    expect(await snapshot(page, "tools-menu")).toEqual(before);
  });
});

test.describe("state set by the server", () => {
  const ruler = (page: Page) =>
    menu(page, "server-menu").item("menuitemcheckbox", "Show Ruler");
  const theme = (page: Page, name: string) =>
    menu(page, "server-menu").item("menuitemradio", name);

  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu_extras", "server_state");
    await ready(menu(page, "server-menu").trigger);
  });

  test("a state the server sets shows, and is not sent back", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "server-menu");
    await m.trigger.click();
    await settled(m.content);
    await expect(ruler(page)).toHaveAttribute("aria-checked", "false");
    await expect(theme(page, "System")).toHaveAttribute("aria-checked", "true");
    await page.keyboard.press("Escape");
    await closed(m.content);
    const before = await pushCount(page);

    await page.locator("#server-set-on").click();
    await expect(page.locator("#server-state")).toContainText("theme: dark");
    await m.trigger.click();
    await settled(m.content);
    await expect(ruler(page)).toHaveAttribute("aria-checked", "true");
    await expect(theme(page, "Dark")).toHaveAttribute("aria-checked", "true");
    await expect(theme(page, "System")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    await page.waitForTimeout(300);

    // One push: the button's own click. No change event came back.
    expect((await pushCount(page)) - before).toBe(1);
    expect(await count(page, "server-changes")).toBe(0);

    await page.keyboard.press("Escape");
    await closed(m.content);
    await page.locator("#server-set-off").click();
    await expect(page.locator("#server-state")).toContainText("theme: light");
    await m.trigger.click();
    await settled(m.content);
    await expect(ruler(page)).toHaveAttribute("aria-checked", "false");
    await expect(theme(page, "Light")).toHaveAttribute("aria-checked", "true");
    expect(await count(page, "server-changes")).toBe(0);
  });

  test("a state the server sets while the menu is open updates it in place", async ({
    page,
    pushCount,
  }) => {
    const m = menu(page, "server-menu");
    await openWithKeyboard(page, m.trigger, m.content);
    await expect.poll(() => focused(page)).toBe("ruler");
    const before = await pushCount(page);
    await page.locator("#server-set-on").dispatchEvent("click");
    await expect(ruler(page)).toHaveAttribute("aria-checked", "true");
    await expect(theme(page, "Dark")).toHaveAttribute("aria-checked", "true");
    await expect(m.content).toBeVisible();
    expect(await focused(page)).toBe("ruler");
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    expect(await count(page, "server-changes")).toBe(0);
  });

  test("a person's choice reaches the server and agrees with what it renders back", async ({
    page,
  }) => {
    const m = menu(page, "server-menu");
    await m.trigger.click();
    await settled(m.content);
    await ruler(page).click();
    await theme(page, "Dark").click();
    await expect(page.locator("#server-state")).toContainText(
      "Ruler: true, theme: dark",
    );
    expect(await count(page, "server-changes")).toBe(2);
    await expect(ruler(page)).toHaveAttribute("aria-checked", "true");
    await expect(theme(page, "Dark")).toHaveAttribute("aria-checked", "true");
    await expect(m.content).toBeVisible();
    // Choosing again after the server's render still works.
    await ruler(page).click();
    await expect(ruler(page)).toHaveAttribute("aria-checked", "false");
    await expect(page.locator("#server-state")).toContainText("Ruler: false");
    expect(await count(page, "server-changes")).toBe(3);
  });

  test("ARIA survives two ticks, a reconnect and a live navigation away and back", async ({
    page,
    serverTickWhileOpen,
    reconnect,
  }) => {
    const m = menu(page, "server-menu");
    // UI SDK gives the popup its roles when it first opens: a menu that has
    // never been opened has its own closed state.
    const fresh = await snapshot(page, "server-menu");
    await m.trigger.click();
    await settled(m.content);
    await page.keyboard.press("Escape");
    await closed(m.content);
    await page.waitForTimeout(300);
    const closedAria = await snapshot(page, "server-menu");
    expect(closedAria.length).toBeGreaterThan(5);

    // Two server patches while closed, then while open.
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "server-menu")).toEqual(closedAria);
    await m.trigger.click();
    await settled(m.content);
    await page.waitForTimeout(300);
    const openAria = await snapshot(page, "server-menu");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(m.content).toBeVisible();
    expect(await snapshot(page, "server-menu")).toEqual(openAria);
    await page.keyboard.press("Escape");
    await closed(m.content);
    expect(await snapshot(page, "server-menu")).toEqual(closedAria);

    // A reconnect mounts the LiveView again: the server's state is the
    // initial one, and the menu follows it. The ARIA is the same.
    await page.locator("#server-set-on").click();
    await expect(page.locator("#server-state")).toContainText("theme: dark");
    await reconnect(page);
    await expect(page.locator("#server-state")).toContainText(
      "Ruler: false, theme: system",
    );
    await m.trigger.click();
    await settled(m.content);
    await expect(ruler(page)).toHaveAttribute("aria-checked", "false");
    await expect(theme(page, "System")).toHaveAttribute("aria-checked", "true");
    await page.waitForTimeout(300);
    expect(await snapshot(page, "server-menu")).toEqual(openAria);
    await page.keyboard.press("Escape");
    await closed(m.content);

    // Live navigation away and back.
    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#server-menu")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(
      /\/examples\/dropdown_menu_extras\/server_state/,
    );
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await ready(m.trigger);
    expect(await snapshot(page, "server-menu")).toEqual(fresh);
    await m.trigger.click();
    await settled(m.content);
    await page.waitForTimeout(300);
    expect(await snapshot(page, "server-menu")).toEqual(openAria);
    await ruler(page).click();
    await expect(page.locator("#server-state")).toContainText("Ruler: true");
    await page.keyboard.press("Escape");
    await closed(m.content);
    await expect(m.trigger).toBeFocused();
  });
});

test.describe("languages", () => {
  test("Kiswahili: the example's text", async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu_extras", "radio_group", { locale: "sw" });
    const m = menu(page, "position-menu");
    await ready(m.trigger);
    await m.trigger.click();
    await settled(m.content);
    await expect(m.item("menuitemradio", "Juu")).toBeVisible();
    await expect(m.item("menuitemradio", "Chini")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(page.locator("#position-menu-chosen")).toContainText(
      "Mahali: bottom",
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
        await gotoExample("dropdown_menu_extras", example, { theme });
        const trigger = page.locator("ui-menu-trigger button").first();
        await ready(trigger);
        await axeCheck(page);
        await trigger.click();
        await settled(page.locator("ui-menu-content").first());
        await axeCheck(page);
        if (example === "sub_menu") {
          await page.locator("ui-menu-sub-trigger").first().hover();
          await settled(page.locator("ui-menu-sub-content").first());
          await axeCheck(page);
        }
      });
    });
  }
});
