// Behaviour of the menubar (M3-05): one tab stop, the APG Menubar keys (Left
// and Right between triggers and between open menus, Home and End, Down, Up,
// Enter and Space to open, Escape, typeahead on the triggers), the menus'
// own keys, a choice that reaches the server once, a state the server sets
// with no echo, menus open across server patches, ARIA that survives two
// ticks, a reconnect and a live navigation, geometry against shadcn/ui, and
// axe in both themes.
import type { Locator, Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["basic", "with_options"] as const;

function bar(page: Page, root: string) {
  const scope = page.locator(`#${root}`);
  return {
    scope,
    bar: scope.locator("ui-menubar"),
    trigger: (id: string) => page.locator(`#${id}`),
    // The nth menu's popup and its sub-menu popup.
    content: (n: number) =>
      scope.locator("ui-menu").nth(n).locator("ui-menu-content").first(),
    sub: (n: number) =>
      scope.locator("ui-menu").nth(n).locator("ui-menu-sub-content").first(),
    item: (role: string, name: string | RegExp) =>
      scope.getByRole(role, { name, exact: typeof name === "string" }),
  };
}

async function ready(bar: Locator) {
  // UI SDK is defined after the LiveView joins; it then marks the triggers.
  await expect(bar.locator("button").first()).toHaveAttribute(
    "aria-haspopup",
    "menu",
  );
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

/** What the focus is on: an item's value, a trigger's id, or its text. */
const focused = (page: Page) =>
  page.evaluate(() => {
    const el = document.activeElement as HTMLElement | null;
    const id = el?.id && !el.id.startsWith("ui-sdk-") ? el.id : null;
    return (
      el?.getAttribute("value") ||
      id ||
      el?.textContent?.replace(/\s+/g, " ").trim() ||
      null
    );
  });

const count = async (page: Page, id: string) =>
  Number(await page.locator(`#${id}`).getAttribute("data-count"));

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
      "aria-orientation",
      "aria-label",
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

test.describe("the bar", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("menubar", "basic");
    await ready(bar(page, "app-bar").scope);
  });

  test("it is a menubar, named by its label, with menu buttons as triggers", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await expect(b.bar).toHaveAttribute("role", "menubar");
    await expect(b.bar).toHaveAttribute("aria-label", "Application");
    for (const id of ["app-bar-file", "app-bar-edit", "app-bar-help"]) {
      await expect(b.trigger(id)).toHaveAttribute("aria-haspopup", "menu");
      await expect(b.trigger(id)).toHaveAttribute("aria-expanded", "false");
    }
    // A disabled menu stays in the bar, announced as disabled.
    await expect(b.trigger("app-bar-help")).toHaveAttribute(
      "aria-disabled",
      "true",
    );
  });

  test("Tab stops once on the bar, and a second Tab leaves it", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    // Fields to land on before and after the bar, outside what the server
    // patches. (WebKit tabs to fields and links, not to buttons.)
    await page.evaluate(() => {
      for (const [id, where] of [
        ["before-bar", "afterbegin"],
        ["after-bar", "beforeend"],
      ] as const)
        document.body.insertAdjacentHTML(
          where,
          `<input id="${id}" aria-label="${id}">`,
        );
    });
    await page.locator("#before-bar").focus();
    await page.keyboard.press("Tab");
    await expect(b.trigger("app-bar-file")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(page.locator("#after-bar")).toBeFocused();
    await page.keyboard.press("Shift+Tab");
    await expect(b.trigger("app-bar-file")).toBeFocused();
    // Only one trigger is in the tab order.
    const stops = await b.scope
      .locator("button")
      .evaluateAll(
        (els) => els.filter((el) => (el as HTMLElement).tabIndex >= 0).length,
      );
    expect(stops).toBe(1);
  });

  test("Left and Right move between the triggers and wrap; Home and End go to the ends", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("ArrowRight");
    await expect.poll(() => focused(page)).toBe("app-bar-edit");
    // The disabled menu takes the focus, as APG asks of a disabled item.
    await page.keyboard.press("ArrowRight");
    await expect.poll(() => focused(page)).toBe("app-bar-help");
    await page.keyboard.press("ArrowRight");
    await expect.poll(() => focused(page)).toBe("app-bar-file");
    await page.keyboard.press("ArrowLeft");
    await expect.poll(() => focused(page)).toBe("app-bar-help");
    await page.keyboard.press("Home");
    await expect.poll(() => focused(page)).toBe("app-bar-file");
    await page.keyboard.press("End");
    await expect.poll(() => focused(page)).toBe("app-bar-help");
    // Nothing opened by moving.
    await expect(b.trigger("app-bar-edit")).toHaveAttribute(
      "aria-expanded",
      "false",
    );
  });

  test("typeahead on the bar moves to the trigger starting with the text", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.type("e");
    await expect.poll(() => focused(page)).toBe("app-bar-edit");
    await page.waitForTimeout(900); // the typed text starts over
    await page.keyboard.type("f");
    await expect.poll(() => focused(page)).toBe("app-bar-file");
  });

  test("Enter, Space and ArrowDown open the menu on its first item, ArrowUp on its last", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    const file = b.trigger("app-bar-file");
    for (const key of ["Enter", "Space", "ArrowDown"]) {
      await file.focus();
      await page.keyboard.press(key);
      await settled(b.content(0));
      await expect(file).toHaveAttribute("aria-expanded", "true");
      await expect.poll(() => focused(page)).toBe("new_tab");
      await page.keyboard.press("Escape");
      await closed(b.content(0));
      await expect(file).toBeFocused();
    }
    await file.focus();
    await page.keyboard.press("ArrowUp");
    await settled(b.content(0));
    await expect.poll(() => focused(page)).toBe("print");
  });

  test("the disabled menu does not open", async ({ page }) => {
    const b = bar(page, "app-bar");
    const help = b.trigger("app-bar-help");
    await help.focus();
    for (const key of ["Enter", "Space", "ArrowDown"]) {
      await page.keyboard.press(key);
    }
    await expect(help).toHaveAttribute("aria-expanded", "false");
    await expect(b.content(2)).toBeHidden();
    await help.click({ force: true });
    await expect(help).toHaveAttribute("aria-expanded", "false");
    await expect(b.content(2)).toBeHidden();
  });

  test("a click opens a menu and the next click on its trigger closes it", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "true",
    );
    await b.trigger("app-bar-file").click();
    await closed(b.content(0));
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "false",
    );
  });

  test("with a menu open, hovering another trigger opens that one instead", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await b.trigger("app-bar-edit").hover();
    await settled(b.content(1));
    await closed(b.content(0));
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "false",
    );
    await expect(b.trigger("app-bar-edit")).toHaveAttribute(
      "aria-expanded",
      "true",
    );
  });

  test("with a menu closed, hovering a trigger opens nothing", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-edit").hover();
    await page.waitForTimeout(400);
    await expect(b.content(1)).toBeHidden();
  });
});

test.describe("inside the menus", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("menubar", "basic");
    await ready(bar(page, "app-bar").scope);
  });

  test("Right and Left in an open menu move to the next and previous menu", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    // First item: "New Tab" is not a sub-menu, so Right moves along the bar.
    await page.keyboard.press("ArrowRight");
    await settled(b.content(1));
    await expect(b.trigger("app-bar-edit")).toHaveAttribute(
      "aria-expanded",
      "true",
    );
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "false",
    );
    await expect.poll(() => focused(page)).toBe("undo");
    await page.keyboard.press("ArrowLeft");
    await settled(b.content(0));
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "true",
    );
  });

  test("on a sub-menu's trigger Right opens it, and Left closes it again", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    // New Tab, New Window, New Incognito Window (disabled), Share.
    for (let i = 0; i < 3; i++) await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("Share");
    await page.keyboard.press("ArrowRight");
    await settled(b.sub(0));
    await expect.poll(() => focused(page)).toBe("email");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("messages");
    await page.keyboard.press("ArrowLeft");
    await closed(b.sub(0));
    await expect.poll(() => focused(page)).toBe("Share");
    // The menu itself is still open, and so is the bar's state.
    await expect(b.content(0)).toBeVisible();
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "true",
    );
  });

  test("the sub-menu sits against its item, its first item level with it", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    const share = b.item("menuitem", "Share");
    await share.hover();
    await settled(b.sub(0));
    const t = (await share.boundingBox())!;
    const s = (await b.sub(0).boundingBox())!;
    const first = (await b
      .sub(0)
      .locator("ui-menu-item")
      .first()
      .boundingBox())!;
    expect(Math.abs(s.x - (t.x + t.width))).toBeLessThanOrEqual(8);
    expect(Math.abs(first.y - t.y)).toBeLessThanOrEqual(2);
  });

  test("typeahead in a menu moves to the item starting with the text", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    await page.keyboard.type("p");
    await expect.poll(() => focused(page)).toBe("print");
    await page.keyboard.type("n");
    await page.waitForTimeout(900);
    await page.keyboard.type("new w");
    await expect.poll(() => focused(page)).toBe("new_window");
  });

  test("Enter on an item runs it once, closes the menu and returns to its trigger", async ({
    page,
    pushCount,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    await page.keyboard.press("ArrowDown");
    const before = await pushCount(page);
    await page.keyboard.press("Enter");
    await closed(b.content(0));
    await expect(page.locator("#app-bar-chosen")).toContainText("new_window");
    expect(await count(page, "app-bar-chosen")).toBe(1);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(b.trigger("app-bar-file")).toBeFocused();
  });

  test("an item of a sub-menu runs once and closes every level", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await b.item("menuitem", "Share").hover();
    await settled(b.sub(0));
    await b.item("menuitem", "Messages").click();
    await expect(page.locator("#app-bar-chosen")).toContainText("messages");
    expect(await count(page, "app-bar-chosen")).toBe(1);
    await closed(b.content(0));
    await expect(b.sub(0)).toBeHidden();
    await expect(b.trigger("app-bar-file")).toHaveAttribute(
      "aria-expanded",
      "false",
    );
  });

  test("a disabled item takes the focus and does nothing", async ({ page }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("New Incognito Window");
    await page.keyboard.press("Enter");
    await page.waitForTimeout(200);
    await expect(b.content(0)).toBeVisible();
    expect(await count(page, "app-bar-chosen")).toBe(0);
  });

  test("Escape closes the menu and returns the focus to its trigger; Tab closes and moves on", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-edit").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(1));
    await page.keyboard.press("Escape");
    await closed(b.content(1));
    await expect(b.trigger("app-bar-edit")).toBeFocused();
    await page.keyboard.press("Enter");
    await settled(b.content(1));
    await page.keyboard.press("Tab");
    await closed(b.content(1));
    await expect(b.trigger("app-bar-edit")).toHaveAttribute(
      "aria-expanded",
      "false",
    );
  });

  test("a click outside closes the open menu", async ({ page }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await page.mouse.click(700, 500);
    await closed(b.content(0));
  });

  test("the keyboard-highlighted item shows shadcn's accent, with no outline", async ({
    page,
  }) => {
    const b = bar(page, "app-bar");
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    const style = await page
      .locator("#app-bar ui-menu-item[value=new_tab]")
      .evaluate((el) => {
        const cs = getComputedStyle(el);
        const probe = document.createElement("div");
        probe.className = "bg-accent";
        document.body.append(probe);
        const accent = getComputedStyle(probe).backgroundColor;
        probe.remove();
        return {
          bg: cs.backgroundColor,
          accent,
          outline: cs.outlineStyle,
          outlineWidth: cs.outlineWidth,
        };
      });
    expect(style.bg).toBe(style.accent);
    expect(style.outline === "none" || style.outlineWidth === "0px").toBe(true);
  });
});

test.describe("shape", () => {
  test("a 36 px bar with 4 px padding, 28 px triggers; the menu 8 px below and 4 px to the start", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("menubar", "basic");
    const b = bar(page, "app-bar");
    await ready(b.scope);
    const bb = (await b.bar.boundingBox())!;
    expect(Math.round(bb.height)).toBe(36);
    const css = await b.bar.evaluate((el) => {
      const cs = getComputedStyle(el);
      return {
        radius: cs.borderTopLeftRadius,
        padding: cs.paddingLeft,
        border: cs.borderTopWidth,
        shadow: cs.boxShadow !== "none",
      };
    });
    expect(css).toEqual({
      radius: corners.md,
      padding: "4px",
      border: "1px",
      shadow: true,
    });
    const tb = (await b.trigger("app-bar-file").boundingBox())!;
    expect(Math.round(tb.height)).toBe(28);
    const tcss = await b.trigger("app-bar-file").evaluate((el) => {
      const cs = getComputedStyle(el);
      return {
        radius: cs.borderTopLeftRadius,
        paddingX: cs.paddingLeft,
        font: cs.fontWeight,
        size: cs.fontSize,
      };
    });
    expect(tcss).toEqual({
      radius: corners.sm,
      paddingX: "8px",
      font: "500",
      size: "14px",
    });

    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    const cb = (await b.content(0).boundingBox())!;
    expect(Math.abs(cb.y - (tb.y + tb.height + 8))).toBeLessThanOrEqual(2);
    expect(Math.abs(cb.x - (tb.x - 4))).toBeLessThanOrEqual(2);
    expect(cb.width).toBeGreaterThanOrEqual(192);
    const ccss = await b.content(0).evaluate((el) => {
      const cs = getComputedStyle(el);
      return { radius: cs.borderTopLeftRadius, padding: cs.paddingLeft };
    });
    expect(ccss).toEqual({ radius: corners.md, padding: "4px" });
    // The open menu's trigger shows the accent.
    const open = await b.trigger("app-bar-file").evaluate((el) => {
      const probe = document.createElement("div");
      probe.className = "bg-accent";
      document.body.append(probe);
      const accent = getComputedStyle(probe).backgroundColor;
      probe.remove();
      return { bg: getComputedStyle(el).backgroundColor, accent };
    });
    expect(open.bg).toBe(open.accent);
  });

  test("the bar flips in a right-to-left page: the first menu is at the right", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("menubar", "basic");
    const b = bar(page, "app-bar");
    await ready(b.scope);
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl"),
    );
    const file = (await b.trigger("app-bar-file").boundingBox())!;
    const edit = (await b.trigger("app-bar-edit").boundingBox())!;
    expect(file.x).toBeGreaterThan(edit.x);
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    const sm = b.item("menuitem", "Share");
    await sm.hover();
    await settled(b.sub(0));
    const t = (await sm.boundingBox())!;
    const s = (await b.sub(0).boundingBox())!;
    // The sub-menu opens at the item's end, which is the left in RTL.
    expect(s.x + s.width).toBeLessThanOrEqual(t.x + 8);
  });
});

test.describe("server state: checkbox and radio items in the bar's menus", () => {
  test.beforeEach(async ({ page, gotoExample }) => {
    await gotoExample("menubar", "with_options");
    await ready(bar(page, "options-bar").scope);
  });

  test("they are menuitemcheckbox and menuitemradio, with their state in aria-checked", async ({
    page,
  }) => {
    const b = bar(page, "options-bar");
    await b.trigger("options-bar-view").click();
    await settled(b.content(0));
    await expect(
      b.item("menuitemcheckbox", "Always Show Bookmarks Bar"),
    ).toHaveAttribute("aria-checked", "false");
    await expect(
      b.item("menuitemcheckbox", "Always Show Full URLs"),
    ).toHaveAttribute("aria-checked", "true");
    await expect(b.item("menuitem", /^Force Reload/)).toHaveAttribute(
      "aria-disabled",
      "true",
    );
    await page.keyboard.press("Escape");
    await closed(b.content(0));
    await b.trigger("options-bar-profiles").click();
    await settled(b.content(1));
    await expect(b.item("menuitemradio", "Benoit")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(b.item("menuitemradio", "Andy")).toHaveAttribute(
      "aria-checked",
      "false",
    );
  });

  test("a checkbox item toggles, tells the server once and keeps the menu open", async ({
    page,
    pushCount,
  }) => {
    const b = bar(page, "options-bar");
    await b.trigger("options-bar-view").click();
    await settled(b.content(0));
    const before = await pushCount(page);
    const item = b.item("menuitemcheckbox", "Always Show Bookmarks Bar");
    await item.click();
    await expect(item).toHaveAttribute("aria-checked", "true");
    await expect(page.locator("#options-bar-state")).toContainText(
      "Bookmarks: true",
    );
    expect(await count(page, "options-bar-changes")).toBe(1);
    await expect(b.content(0)).toBeVisible();
    expect((await pushCount(page)) - before).toBe(1);
    await page.keyboard.press("Escape");
  });

  test("a radio item chooses its profile, and Right moves on to the next menu", async ({
    page,
  }) => {
    const b = bar(page, "options-bar");
    await b.trigger("options-bar-profiles").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(1));
    // The first item is the chosen one's group: Andy.
    await expect.poll(() => focused(page)).toBe("andy");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("luis");
    await page.keyboard.press("Space");
    await expect(page.locator("#options-bar-state")).toContainText(
      "profile: luis",
    );
    await expect(b.item("menuitemradio", "Luis")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await expect(b.item("menuitemradio", "Benoit")).toHaveAttribute(
      "aria-checked",
      "false",
    );
    expect(await count(page, "options-bar-changes")).toBe(1);
    await expect(b.content(1)).toBeVisible();
  });

  test("a state the server sets shows, and is not sent back", async ({
    page,
    pushCount,
  }) => {
    const b = bar(page, "options-bar");
    const before = await pushCount(page);
    await page.locator("#options-set-on").click();
    await expect(page.locator("#options-bar-state")).toContainText(
      "Bookmarks: true",
    );
    await expect(page.locator("#options-bar-state")).toContainText(
      "profile: luis",
    );
    await b.trigger("options-bar-view").click();
    await settled(b.content(0));
    await expect(
      b.item("menuitemcheckbox", "Always Show Bookmarks Bar"),
    ).toHaveAttribute("aria-checked", "true");
    await page.keyboard.press("ArrowRight");
    await settled(b.content(1));
    await expect(b.item("menuitemradio", "Luis")).toHaveAttribute(
      "aria-checked",
      "true",
    );
    await page.waitForTimeout(300);
    // One push: the button's own click. No change event came back.
    expect((await pushCount(page)) - before).toBe(1);
    expect(await count(page, "options-bar-changes")).toBe(0);
    // A person's choice after the server's still works.
    await b.item("menuitemradio", "Andy").click();
    await expect(page.locator("#options-bar-state")).toContainText(
      "profile: andy",
    );
    expect(await count(page, "options-bar-changes")).toBe(1);
  });

  test("a state the server sets while a menu is open shows at once", async ({
    page,
  }) => {
    const b = bar(page, "options-bar");
    await b.trigger("options-bar-view").click();
    await settled(b.content(0));
    // The button sits outside the menu; reach it without a pointer.
    await page
      .locator("#options-set-on")
      .evaluate((el) => (el as HTMLElement).click());
    await expect(
      b.item("menuitemcheckbox", "Always Show Bookmarks Bar"),
    ).toHaveAttribute("aria-checked", "true");
    await expect(b.content(0)).toBeVisible();
  });
});

test.describe("server patches and reconnects", () => {
  test("a menu stays open across two server ticks, the focus kept", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("menubar", "basic");
    const b = bar(page, "app-bar");
    await ready(b.scope);
    await b.trigger("app-bar-file").focus();
    await page.keyboard.press("Enter");
    await settled(b.content(0));
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focused(page)).toBe("new_window");
    const before = await snapshot(page, "app-bar");
    const tick = await page.locator("#example").getAttribute("data-tick");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await page.locator("#example").getAttribute("data-tick")).not.toBe(
      tick,
    );
    await expect(b.content(0)).toBeVisible();
    expect(await focused(page)).toBe("new_window");
    expect(await snapshot(page, "app-bar")).toEqual(before);
  });

  test("a menu with server-set state stays open across two ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("menubar", "with_options");
    const b = bar(page, "options-bar");
    await ready(b.scope);
    await b.trigger("options-bar-view").click();
    await settled(b.content(0));
    await page.keyboard.press("ArrowDown");
    const before = await snapshot(page, "options-bar");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(b.content(0)).toBeVisible();
    expect(await snapshot(page, "options-bar")).toEqual(before);
  });

  test("ARIA survives two ticks, a reconnect and a live navigation away and back", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("menubar", "basic");
    const b = bar(page, "app-bar");
    await ready(b.scope);
    const fresh = await snapshot(page, "app-bar");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await page.waitForTimeout(300);
    const open = await snapshot(page, "app-bar");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "app-bar")).toEqual(open);
    await page.keyboard.press("Escape");
    await closed(b.content(0));
    await page.waitForTimeout(300);
    const afterClose = await snapshot(page, "app-bar");
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "app-bar")).toEqual(afterClose);

    await reconnect(page);
    expect(await snapshot(page, "app-bar")).toEqual(afterClose);
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await page.waitForTimeout(300);
    expect(await snapshot(page, "app-bar")).toEqual(open);
    await b.item("menuitem", /^Print/).click();
    await expect(page.locator("#app-bar-chosen")).toContainText("print");

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#app-bar")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/menubar\/basic/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await ready(b.scope);
    expect(await snapshot(page, "app-bar")).toEqual(fresh);
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await page.waitForTimeout(300);
    expect(await snapshot(page, "app-bar")).toEqual(open);
    await page.keyboard.press("Escape");
    await closed(b.content(0));
    await expect(b.trigger("app-bar-file")).toBeFocused();
  });
});

test.describe("languages", () => {
  test("Kiswahili: the bar's name and the menus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("menubar", "basic", { locale: "sw" });
    const b = bar(page, "app-bar");
    await ready(b.scope);
    await expect(b.bar).toHaveAttribute("aria-label", "Programu");
    await expect(b.trigger("app-bar-file")).toHaveText("Faili");
    await expect(b.trigger("app-bar-help")).toHaveText("Msaada");
    await b.trigger("app-bar-file").click();
    await settled(b.content(0));
    await expect(b.item("menuitem", "Shiriki")).toBeVisible();
    await expect(page.locator("#app-bar-chosen")).toContainText(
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
        await gotoExample("menubar", example, { theme });
        const first = page.locator("ui-menubar button").first();
        await expect(first).toHaveAttribute("aria-haspopup", "menu");
        await axeCheck(page);
        await first.click();
        await settled(page.locator("ui-menu-content").first());
        await axeCheck(page);
        if (example === "basic") {
          await page.locator("ui-menu-sub-trigger").first().hover();
          await settled(page.locator("ui-menu-sub-content").first());
          await axeCheck(page);
        }
      });
    });
  }
});
