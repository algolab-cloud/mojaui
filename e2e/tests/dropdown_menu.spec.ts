// Behaviour of the dropdown menu (M1-08): the APG Menu Button keys,
// typeahead, focus return, events that reach the server once, the open state
// across server patches, links, remounting with new items, geometry against
// shadcn/ui, and axe in both themes.
import type { Locator, Page } from "@playwright/test";
import { test, expect, corners, at } from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "with_shortcuts",
  "destructive",
  "links",
  "remount",
] as const;

/** The menu's parts inside a wrapper, once UI SDK has upgraded them. */
function menu(page: Page, root: string) {
  const scope = page.locator(`[data-moja-root][id^="${root}"]`);
  return {
    trigger: scope.locator("ui-menu-trigger button"),
    content: scope.locator("ui-menu-content"),
    items: scope.locator("ui-menu-content [role=menuitem]"),
    item: (name: string | RegExp) =>
      scope.getByRole("menuitem", { name, exact: typeof name === "string" }),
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
async function closed(content: Locator, trigger: Locator) {
  await expect(content).toBeHidden();
  await expect(trigger).toHaveAttribute("aria-expanded", "false");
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

const focusedValue = (page: Page) =>
  page.evaluate(() => {
    const el = document.activeElement as HTMLElement | null;
    return el?.getAttribute("value") ?? el?.textContent?.trim() ?? null;
  });

const chosenCount = async (page: Page) =>
  Number(await page.locator("#basic-menu-chosen").getAttribute("data-count"));

test.describe("keyboard (APG Menu Button)", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu", "basic");
    await ready(menu(page, "basic-menu").trigger);
  });

  test("Enter opens on the first item; arrows wrap; Home and End", async ({
    page,
  }) => {
    const m = menu(page, "basic-menu");
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await expect(m.content).toBeVisible();
    await expect(m.trigger).toHaveAttribute("aria-expanded", "true");
    expect(await focusedValue(page)).toBe("profile");

    await page.keyboard.press("ArrowDown");
    expect(await focusedValue(page)).toBe("billing");
    await page.keyboard.press("End");
    expect(await focusedValue(page)).toBe("subscription");
    await page.keyboard.press("ArrowDown");
    expect(await focusedValue(page)).toBe("profile");
    await page.keyboard.press("ArrowUp");
    expect(await focusedValue(page)).toBe("subscription");
    await page.keyboard.press("Home");
    expect(await focusedValue(page)).toBe("profile");
  });

  test("the keyboard-highlighted item is shadcn's grey accent, with no outline", async ({
    page,
  }) => {
    const m = menu(page, "basic-menu");
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await settled(m.content);
    await page.keyboard.press("ArrowDown");
    const item = m.item("Billing");
    await expect(item).toHaveAttribute("data-highlighted", "");
    await expect(item).toBeFocused();
    const look = await item.evaluate((el) => {
      const probe = document.createElement("div");
      probe.style.backgroundColor = "var(--accent)";
      document.body.append(probe);
      const accent = getComputedStyle(probe).backgroundColor;
      probe.remove();
      const s = getComputedStyle(el);
      return {
        background: s.backgroundColor,
        accent,
        outline: s.outlineStyle,
        shadow: s.boxShadow,
      };
    });
    expect(look.background).toBe(look.accent);
    expect(look.outline).toBe("none");
    expect(look.shadow).toBe("none");
    // The trigger keeps the D7 outline once focus returns to it.
    await page.keyboard.press("Escape");
    await expect(m.trigger).toBeFocused();
    await expect
      .poll(() => m.trigger.evaluate((el) => getComputedStyle(el).outlineStyle))
      .toBe("solid");
  });

  for (const [key, first] of [
    ["Space", "profile"],
    ["ArrowDown", "profile"],
    ["ArrowUp", "subscription"],
  ] as const) {
    test(`${key} opens the menu and focuses ${first}`, async ({ page }) => {
      const m = menu(page, "basic-menu");
      await m.trigger.focus();
      await page.keyboard.press(key);
      await settled(m.content);
      await expect.poll(() => focusedValue(page)).toBe(first);
      await page.keyboard.press("Escape");
      await closed(m.content, m.trigger);
      await expect(m.trigger).toBeFocused();
    });
  }

  // UI SDK 0.1.0-beta.25 in Firefox: when Escape closes the menu less than
  // about a second after it opened, the next ArrowDown opens it again but
  // leaves focus on the button. Chromium and WebKit move focus as expected.
  // Kept here so a UI SDK update that fixes it shows up.
  test("reopening with ArrowDown right after Escape focuses the first item", async ({
    page,
    browserName,
  }) => {
    test.fixme(
      browserName === "firefox",
      "UI SDK beta.25: Firefox keeps focus on the button (see comment)",
    );
    const m = menu(page, "basic-menu");
    await m.trigger.focus();
    await page.keyboard.press("Space");
    await settled(m.content);
    await page.keyboard.press("Escape");
    await closed(m.content, m.trigger);
    await page.keyboard.press("ArrowDown");
    await settled(m.content);
    await expect.poll(() => focusedValue(page)).toBe("profile");
  });

  test("typeahead moves to the item whose name starts with the text", async ({
    page,
  }) => {
    const m = menu(page, "basic-menu");
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await expect(m.content).toBeVisible();
    await page.keyboard.type("s");
    expect(await focusedValue(page)).toBe("subscription");
    await page.waitForTimeout(1100); // let the typeahead buffer clear
    await page.keyboard.type("te");
    expect(await focusedValue(page)).toBe("team");
  });

  test("Escape closes and returns focus to the trigger", async ({ page }) => {
    const m = menu(page, "basic-menu");
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await expect(m.content).toBeVisible();
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Escape");
    await expect(m.content).toBeHidden();
    await expect(m.trigger).toBeFocused();
    await expect(m.trigger).toHaveAttribute("aria-expanded", "false");
  });

  test("Tab closes the menu", async ({ page }) => {
    const m = menu(page, "basic-menu");
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await expect(m.content).toBeVisible();
    await page.keyboard.press("Tab");
    await expect(m.content).toBeHidden();
  });
});

test.describe("events and server state", () => {
  test("Enter on an item sends on_select once and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dropdown_menu", "basic");
    const m = menu(page, "basic-menu");
    await ready(m.trigger);
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Enter");
    await expect(m.content).toBeHidden();
    await expect(page.locator("#basic-menu-chosen")).toContainText("billing");
    expect(await chosenCount(page)).toBe(1);
    await expect(m.trigger).toBeFocused();
    // Nothing more arrives later.
    await page.waitForTimeout(300);
    expect(await chosenCount(page)).toBe(1);
  });

  test("a click on an item sends on_select once", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("dropdown_menu", "basic");
    const m = menu(page, "basic-menu");
    await ready(m.trigger);
    await m.trigger.click();
    await expect(m.content).toBeVisible();
    const before = await pushCount(page);
    await m.item("Team").click();
    await expect(page.locator("#basic-menu-chosen")).toContainText("team");
    expect(await chosenCount(page)).toBe(1);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(m.content).toBeHidden();
  });

  test("the menu stays open across two server ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("dropdown_menu", "basic");
    const m = menu(page, "basic-menu");
    await ready(m.trigger);
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await page.keyboard.press("ArrowDown");
    const tick = await page.locator("#example").getAttribute("data-tick");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await page.locator("#example").getAttribute("data-tick")).not.toBe(
      tick,
    );
    await expect(m.content).toBeVisible();
    await expect(m.content).toHaveAttribute("role", "menu");
    expect(await focusedValue(page)).toBe("billing");
    await page.keyboard.press("ArrowDown");
    expect(await focusedValue(page)).toBe("team");
  });

  test("after a reconnect the menu still opens and sends events", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("dropdown_menu", "basic");
    const m = menu(page, "basic-menu");
    await ready(m.trigger);
    await reconnect(page);
    await m.trigger.click();
    await m.item("Profile").click();
    await expect(page.locator("#basic-menu-chosen")).toContainText("profile");
  });

  test("the icon trigger has its name, and a destructive item sends its value", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dropdown_menu", "destructive");
    const trigger = page.getByRole("button", { name: "More actions" });
    await ready(trigger);
    await trigger.click();
    await page.getByRole("menuitem", { name: "Delete" }).click();
    await expect(page.locator("#row-menu-chosen")).toContainText("delete");
  });

  test("the icon trigger's name in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dropdown_menu", "destructive", { locale: "sw" });
    await expect(
      page.getByRole("button", { name: "Vitendo zaidi" }),
    ).toBeVisible();
  });

  test("a navigate item follows its link", async ({ page, gotoExample }) => {
    await gotoExample("dropdown_menu", "links");
    const m = menu(page, "links-menu");
    await ready(m.trigger);
    await m.trigger.focus();
    await page.keyboard.press("Enter");
    await page.keyboard.press("ArrowDown"); // Icon docs
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(at(/\/components\/icon$/));
  });

  test("new items from the server remount the menu", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dropdown_menu", "remount");
    let m = menu(page, "projects-menu");
    await ready(m.trigger);
    await m.trigger.click();
    await expect(m.items).toHaveCount(2);
    await page.keyboard.press("Escape");

    await page.locator("#projects-add").click();
    await expect(page.locator("ui-menu-content ui-menu-item")).toHaveCount(3);
    m = menu(page, "projects-menu");
    await ready(m.trigger);
    await m.trigger.click();
    await expect(m.items).toHaveCount(3);
    await expect(m.item("Project 3")).toBeVisible();
  });
});

test.describe("shape", () => {
  test("the menu starts at the trigger's start edge, 4 px below, at least 8rem wide", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    for (const example of ["basic", "links"] as const) {
      await gotoExample("dropdown_menu", example);
      const root = example === "basic" ? "basic-menu" : "links-menu";
      const m = menu(page, root);
      await ready(m.trigger);
      await m.trigger.click();
      await settled(m.content);
      await expectAligned(m.content, m.trigger, {
        side: "bottom",
        offset: 4,
        align: "start",
      });
      const box = await m.content.boundingBox();
      expect(box!.width).toBeGreaterThanOrEqual(128);
      // shadcn's popup box: rounded-md, 4 px padding, an item rounded-sm.
      const style = await m.content.evaluate((el) => {
        const s = getComputedStyle(el);
        const item = el.querySelector("[role=menuitem]")!;
        return {
          radius: s.borderTopLeftRadius,
          padding: s.paddingTop,
          itemRadius: getComputedStyle(item).borderTopLeftRadius,
        };
      });
      expect(style).toEqual({
        radius: corners.md,
        padding: "4px",
        itemRadius: corners.sm,
      });
    }
  });

  test("align=end lines up the end edges", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("dropdown_menu", "destructive");
    const trigger = page.getByRole("button", { name: "More actions" });
    await ready(trigger);
    await trigger.click();
    const content = page.locator("ui-menu-content");
    await expect(content).toBeVisible();
    await expectAligned(content, trigger, { offset: 4, align: "end" });
  });
});

test.describe("axe", () => {
  // Four axe runs per test; slow in the emulated Firefox of the container.
  test.slow();
  for (const example of EXAMPLES) {
    test(`${example}: closed and open, both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("dropdown_menu", example, { theme });
        const trigger = page.locator("ui-menu-trigger button").first();
        await ready(trigger);
        await axeCheck(page);
        await trigger.click();
        await settled(page.locator("ui-menu-content").first());
        await axeCheck(page);
      });
    });
  }
});
