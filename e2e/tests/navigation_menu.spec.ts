// Navigation menu (class C): the disclosure navigation pattern. Strategy attrs
// (a panel stays in place, so the server keeps patching it) and, with
// `viewport`, ignore (UI SDK moves the open panel into the shared viewport).
// Shapes against shadcn's navigation-menu, the keys of the pattern (Tab, Enter,
// Space, Escape, the arrows, Home and End), hover and press, the server's open
// item with no echo, a person's choice reaching the server, the current page
// across a patch, ticks, a reconnect and live navigation, right-to-left, axe.
//
// Written for three engines. WebKit on a Mac does not Tab through links, so a
// test never relies on Tab to go from link to link: it moves with the arrow
// keys, and uses Tab only where UI SDK handles it (trigger to panel and back).
import { test, expect, type Locator, type Page, corners } from "../fixtures/moja";

const EXAMPLES = ["basic", "no_viewport", "server_state", "viewport"] as const;

const bar = (page: Page, id: string) => page.locator(`#${id}-nav`);
const trigger = (page: Page, id: string, value: string) =>
  page.locator(`#${id}-trigger-${value}-button`);
const panel = (page: Page, id: string, value: string) =>
  page.locator(`#${id}-content-${value}`);
const link = (page: Page, id: string, slug: string) =>
  page.locator(`#${id}-link-${slug}-link`);

async function ready(page: Page, id: string, value: string) {
  // UI SDK defines its elements after the LiveView joined: the button gets
  // aria-expanded once the trigger is upgraded.
  await expect(trigger(page, id, value)).toHaveAttribute(
    "aria-expanded",
    "false",
  );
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

const css = (el: Locator, prop: string) =>
  el.evaluate(
    (node, prop) => getComputedStyle(node).getPropertyValue(prop),
    prop,
  );

// No transition or animation is running: a colour is read at rest, not mid-fade.
async function settled(page: Page) {
  await expect
    .poll(() => page.evaluate(() => document.getAnimations().length))
    .toBe(0);
}

async function expectOpen(page: Page, id: string, value: string) {
  await expect(trigger(page, id, value)).toHaveAttribute(
    "aria-expanded",
    "true",
  );
  await expect(panel(page, id, value)).toBeVisible();
}

async function expectClosed(page: Page, id: string, value: string) {
  await expect(trigger(page, id, value)).toHaveAttribute(
    "aria-expanded",
    "false",
  );
  await expect(panel(page, id, value)).toBeHidden();
}

test.describe("shape (shadcn navigation-menu)", () => {
  test("the bar, a trigger and a top-level link", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");

    // A landmark, named by the example, with a list of items.
    await expect(bar(page, id)).toHaveAttribute("role", "navigation");
    await expect(bar(page, id)).toHaveAttribute("aria-label", "Site");
    await expect(page.locator(`#${id}-list`)).toHaveAttribute("role", "list");
    await expect(page.locator(`#${id}-item-guides`)).toHaveAttribute(
      "role",
      "listitem",
    );

    const t = trigger(page, id, "guides");
    const box = (await t.boundingBox())!;
    expect(box.height).toBeCloseTo(36, 0);
    expect(await css(t, "border-top-left-radius")).toBe(corners.md);
    expect(await css(t, "padding-left")).toBe("16px");
    expect(await css(t, "font-size")).toBe("14px");
    expect(await css(t, "font-weight")).toBe("500");

    // The chevron: Lucide, 12 px, hidden from assistive technology.
    const chevron = t.locator("svg");
    await expect(chevron).toHaveAttribute("aria-hidden", "true");
    const c = (await chevron.boundingBox())!;
    expect(c.width).toBeCloseTo(12, 0);
    expect(c.height).toBeCloseTo(12, 0);
    await expect(chevron.locator("path")).toHaveAttribute("d", "m6 9 6 6 6-6");

    // A top-level link takes the trigger's look.
    const docs = link(page, id, "changelog");
    expect((await docs.boundingBox())!.height).toBeCloseTo(36, 0);
    expect(await css(docs, "border-top-left-radius")).toBe(corners.md);
    expect(await css(docs, "padding-left")).toBe("16px");
    expect(await css(docs, "font-weight")).toBe("500");
  });

  test("the chevron turns and the trigger is tinted while its panel is open", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    const t = trigger(page, id, "guides");
    const chevron = t.locator("svg");
    await expect(chevron).toHaveCSS("rotate", "none");
    const closedBackground = await css(t, "background-color");

    await t.focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "guides");
    // Turned half a circle, after its 300 ms transition.
    await expect(chevron).toHaveCSS("rotate", "180deg");
    expect(await css(t, "background-color")).not.toBe(closedBackground);

    await page.keyboard.press("Escape");
    await expectClosed(page, id, "guides");
    await expect(chevron).toHaveCSS("rotate", "none");
  });

  test("without a viewport each panel is a rounded box under its trigger, start edges level, 6 px away", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");

    for (const value of ["guides", "reference"]) {
      await trigger(page, id, value).hover();
      await expectOpen(page, id, value);
      const p = panel(page, id, value);
      await expectAligned(p, trigger(page, id, value), {
        side: "bottom",
        offset: 6,
        align: "start",
      });
      expect(await css(p, "border-top-left-radius")).toBe(corners.md);
      expect(await css(p, "border-top-width")).toBe("1px");
      expect(await css(p, "box-shadow")).not.toBe("none");
      expect(await css(p, "overflow")).toBe("hidden");
      // A link in it: rounded-sm, 8 px padding, 14 px text.
      const first = p.locator("a").first();
      expect(await css(first, "border-top-left-radius")).toBe(corners.sm);
      expect(await css(first, "padding-top")).toBe("8px");
      expect(await css(first, "font-size")).toBe("14px");
      await page.keyboard.press("Escape");
      await expectClosed(page, id, value);
    }
  });

  test("the shared viewport is a rounded box under the open trigger, start edges level, 6 px away, as wide as the panel", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("navigation_menu", "basic");
    const id = "nav-basic";
    await ready(page, id, "home");
    const viewport = page.locator(`#${id}-viewport`);
    await expect(viewport).toBeHidden();

    for (const value of ["home", "components"]) {
      await trigger(page, id, value).hover();
      await expectOpen(page, id, value);
      await expectAligned(viewport, trigger(page, id, value), {
        side: "bottom",
        offset: 6,
        align: "start",
        tolerance: 1.5,
      });
      expect(await css(viewport, "border-top-left-radius")).toBe(corners.md);
      expect(await css(viewport, "border-top-width")).toBe("1px");
      expect(await css(viewport, "box-shadow")).not.toBe("none");
      expect(await css(viewport, "overflow")).toBe("hidden");
      // UI SDK moved the panel into the viewport, which is as wide as it plus
      // the viewport's own border.
      await expect(viewport.locator(`#${id}-content-${value}`)).toBeVisible();
      await expect
        .poll(async () => {
          const v = (await viewport.boundingBox())!;
          const p = (await panel(page, id, value).boundingBox())!;
          return Math.abs(v.width - p.width - 2);
        })
        .toBeLessThan(1.5);
      await page.keyboard.press("Escape");
      await expect(viewport).toBeHidden();
    }
  });

  test("the viewport takes the size of the next panel when the person moves along the bar", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "basic");
    const id = "nav-basic";
    await ready(page, id, "home");
    const viewport = page.locator(`#${id}-viewport`);

    await trigger(page, id, "home").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "home");
    await expect.poll(async () => (await viewport.boundingBox())!.width).toBe(
      520,
    );

    // Enter on another trigger switches panels (UI SDK, "Enter on another
    // trigger switches panels").
    await page.keyboard.press("ArrowRight");
    await expect(trigger(page, id, "components")).toBeFocused();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "components");
    await expectClosed(page, id, "home");
    await expect.poll(async () => (await viewport.boundingBox())!.width).toBe(
      620,
    );
  });

  test("the indicator sits under the open trigger and is hidden when everything is closed", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    const indicator = page.locator(`#${id}-indicator`);
    await expect(indicator).toHaveAttribute("aria-hidden", "true");
    await expect(indicator).not.toHaveAttribute("data-visible", "");
    await expect(indicator).toHaveCSS("opacity", "0");

    await trigger(page, id, "reference").hover();
    await expectOpen(page, id, "reference");
    await expect(indicator).toHaveAttribute("data-visible", "");
    await expect(indicator).toHaveCSS("opacity", "1");
    // Centred under the trigger, in the 6 px between the bar and the panel.
    await expect
      .poll(async () => {
        const i = (await indicator.boundingBox())!;
        const t = (await trigger(page, id, "reference").boundingBox())!;
        return Math.max(
          Math.abs(i.x + i.width / 2 - (t.x + t.width / 2)),
          Math.abs(i.y - (t.y + t.height)),
        );
      })
      .toBeLessThan(1.5);
  });
});

test.describe("keyboard (APG Disclosure Navigation)", () => {
  test("triggers are buttons: Enter and Space open and close, focus stays on the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    const t = trigger(page, id, "guides");
    await expect(t).toHaveAttribute("type", "button");
    // A closed panel is not in the page, so there is nothing to control yet.
    await expect(t).not.toHaveAttribute("aria-controls", /.*/);

    await t.focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "guides");
    await expect(t).toBeFocused();
    await expect(t).toHaveAttribute("aria-controls", "nav-plain-content-guides");

    await page.keyboard.press("Space");
    await expectClosed(page, id, "guides");
    await expect(t).toBeFocused();

    await page.keyboard.press("Space");
    await expectOpen(page, id, "guides");
    await expect(t).toBeFocused();

    // Escape closes the panel and returns focus to the trigger, from the
    // trigger and from inside the panel.
    await page.keyboard.press("Escape");
    await expectClosed(page, id, "guides");
    await expect(t).toBeFocused();

    await page.keyboard.press("Enter");
    await page.keyboard.press("Tab");
    await expect(link(page, id, "getting-started")).toBeFocused();
    await page.keyboard.press("Escape");
    await expectClosed(page, id, "guides");
    await expect(t).toBeFocused();
  });

  test("Tab goes from an open trigger into its panel, Shift+Tab comes back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    await trigger(page, id, "guides").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "guides");

    await page.keyboard.press("Tab");
    await expect(link(page, id, "getting-started")).toBeFocused();
    await page.keyboard.press("Shift+Tab");
    await expect(trigger(page, id, "guides")).toBeFocused();
  });

  test("the arrows move between the top-level items, Home and End go to the ends, nothing wraps", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    await trigger(page, id, "guides").focus();

    await page.keyboard.press("ArrowRight");
    await expect(trigger(page, id, "reference")).toBeFocused();
    await page.keyboard.press("ArrowRight");
    await expect(link(page, id, "changelog")).toBeFocused();
    // The end of the bar: no wrapping.
    await page.keyboard.press("ArrowRight");
    await expect(link(page, id, "changelog")).toBeFocused();
    await page.keyboard.press("ArrowLeft");
    await expect(trigger(page, id, "reference")).toBeFocused();

    await page.keyboard.press("Home");
    await expect(trigger(page, id, "guides")).toBeFocused();
    await page.keyboard.press("ArrowLeft");
    await expect(trigger(page, id, "guides")).toBeFocused();
    await page.keyboard.press("End");
    await expect(link(page, id, "changelog")).toBeFocused();

    // Moving along the bar opens nothing.
    for (const value of ["guides", "reference"])
      await expect(panel(page, id, value)).toBeHidden();
  });

  test("ArrowDown on a trigger opens its panel and moves into it; arrows, Home and End move between its links", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    await trigger(page, id, "guides").focus();

    await page.keyboard.press("ArrowDown");
    await expectOpen(page, id, "guides");
    await expect(link(page, id, "getting-started")).toBeFocused();
    await page.keyboard.press("ArrowDown");
    await expect(link(page, id, "installation")).toBeFocused();
    await page.keyboard.press("ArrowDown");
    await expect(link(page, id, "theming")).toBeFocused();
    await page.keyboard.press("ArrowUp");
    await expect(link(page, id, "installation")).toBeFocused();
    await page.keyboard.press("End");
    await expect(link(page, id, "theming")).toBeFocused();
    await page.keyboard.press("Home");
    await expect(link(page, id, "getting-started")).toBeFocused();

    await page.keyboard.press("Escape");
    await expectClosed(page, id, "guides");
    await expect(trigger(page, id, "guides")).toBeFocused();
  });

  test("a link press closes the menu, and a press outside does too", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");

    await trigger(page, id, "guides").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "guides");
    await link(page, id, "installation").click();
    await expectClosed(page, id, "guides");
    await expect(page).toHaveURL(/#installation$/);

    await trigger(page, id, "reference").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "reference");
    await page.mouse.click(10, 500);
    await expectClosed(page, id, "reference");
  });

  test("Enter on a top-level link follows it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    await link(page, id, "changelog").focus();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/#changelog$/);
  });
});

test.describe("pointer", () => {
  test("resting the pointer on a trigger opens its panel without moving focus; moving away closes it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    await trigger(page, id, "guides").hover();
    await expectOpen(page, id, "guides");
    await expect(trigger(page, id, "guides")).not.toBeFocused();

    // Along the bar: the next trigger takes over at once.
    await trigger(page, id, "reference").hover();
    await expectOpen(page, id, "reference");
    await expectClosed(page, id, "guides");

    await page.mouse.move(10, 500, { steps: 4 });
    await expectClosed(page, id, "reference");
  });

  test("a press opens a panel and a second press closes it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    const t = trigger(page, id, "guides");
    await t.click();
    await expectOpen(page, id, "guides");
    await page.waitForTimeout(300);
    await expectOpen(page, id, "guides");
    await t.click();
    await expectClosed(page, id, "guides");
  });
});

test.describe("server state", () => {
  test("the server opens and closes a panel with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("navigation_menu", "server_state");
    const id = "nav-server";
    await ready(page, id, "billing");
    const value = page.locator("#nav-server-value");
    await expect(value).toHaveText("-");

    let before = await pushCount(page);
    await page.locator("#nav-server-open-billing").click();
    await expectOpen(page, id, "billing");
    await expect(value).toHaveText("billing");
    await page.waitForTimeout(400);
    // The button's own event, and nothing from the menu.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#nav-server-changes")).toHaveText("0");

    before = await pushCount(page);
    // A real press on the button would be a press outside the menu, which
    // closes it by itself and tells the server: send the button's own click.
    await page.locator("#nav-server-close").dispatchEvent("click");
    await expectClosed(page, id, "billing");
    await expect(value).toHaveText("-");
    await page.waitForTimeout(400);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#nav-server-changes")).toHaveText("0");
  });

  test("a person's opening and closing reaches the server through on_change", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "server_state");
    const id = "nav-server";
    await ready(page, id, "settings");
    const value = page.locator("#nav-server-value");
    const changes = page.locator("#nav-server-changes");

    await trigger(page, id, "settings").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "settings");
    await expect(value).toHaveText("settings");
    await expect(changes).toHaveText("1");

    // Another trigger takes over: the server hears the new item.
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "billing");
    await expect(value).toHaveText("billing");

    await page.keyboard.press("Escape");
    await expectClosed(page, id, "billing");
    await expect(value).toHaveText("-");
  });

  test("an open panel, and focus inside it, survive server ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("navigation_menu", "server_state");
    const id = "nav-server";
    await ready(page, id, "settings");
    await trigger(page, id, "settings").focus();
    await page.keyboard.press("ArrowDown");
    await expectOpen(page, id, "settings");
    await expect(link(page, id, "page-profile")).toBeFocused();
    await page.keyboard.press("ArrowDown");
    await expect(link(page, id, "page-security")).toBeFocused();

    const tick = page.locator("#nav-server-tick");
    const before = await tick.textContent();
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await tick.textContent()).not.toBe(before);

    await expectOpen(page, id, "settings");
    await expect(link(page, id, "page-security")).toBeFocused();
    // The panel is still where the server rendered it, and still one panel.
    await expect(
      page.locator(`#${id}-item-settings > #${id}-content-settings`),
    ).toHaveCount(1);
    await expect(page.locator(`#${id}-content-settings`)).toHaveCount(1);
    await page.keyboard.press("ArrowDown");
    await expect(link(page, id, "page-notifications")).toBeFocused();
  });

  test("the server moves the current link: aria-current follows a patch and the panel stays open", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "server_state");
    const id = "nav-server";
    await ready(page, id, "settings");
    const profile = link(page, id, "page-profile");
    const security = link(page, id, "page-security");
    const help = link(page, id, "page-help");

    // The first page is current from the server's render.
    await expect(profile).toHaveAttribute("aria-current", "page");
    await expect(security).not.toHaveAttribute("aria-current", /.*/);
    await expect(page.locator("#nav-server-page")).toHaveText("profile");
    // Current is more than a colour: a plain link's background is clear.
    const plain = await css(security, "background-color");
    expect(await css(profile, "background-color")).not.toBe(plain);

    // A top-level link patches the URL; the menu has nothing open then.
    await help.click();
    await expect(page).toHaveURL(/\?page=help$/);
    await expect(page.locator("#nav-server-page")).toHaveText("help");
    await expect(help).toHaveAttribute("aria-current", "page");
    await expect(profile).not.toHaveAttribute("aria-current", /.*/);

    // Open the panel, then the server moves the current link while it is open.
    await trigger(page, id, "settings").focus();
    await page.keyboard.press("ArrowDown");
    await expectOpen(page, id, "settings");
    await page.keyboard.press("ArrowDown");
    await expect(security).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/\?page=security$/);
    await expect(page.locator("#nav-server-page")).toHaveText("security");
    await expect(security).toHaveAttribute("aria-current", "page");
    await expect(help).not.toHaveAttribute("aria-current", /.*/);
    // Following a link closes the menu, as after a route change.
    await expectClosed(page, id, "settings");
  });

  test("a reconnect and live navigation leave a working menu", async ({
    page,
    gotoExample,
    reconnect,
    serverTickWhileOpen,
  }) => {
    await gotoExample("navigation_menu", "server_state");
    const id = "nav-server";
    await ready(page, id, "settings");

    await page.locator("#nav-server-open-billing").click();
    await expectOpen(page, id, "billing");
    await serverTickWhileOpen(page, { ticks: 1 });
    await expectOpen(page, id, "billing");

    // A reconnect mounts the LiveView again; the element keeps what is open
    // (as tabs keep their tab), and it is still a working menu.
    await reconnect(page);
    await ready(page, id, "settings").catch(() => {});
    await expectOpen(page, id, "billing");
    await page.keyboard.press("Escape");
    await expectClosed(page, id, "billing");
    await trigger(page, id, "settings").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "settings");
    await expect(page.locator("#nav-server-value")).toHaveText("settings");
    await page.keyboard.press("Escape");
    await expectClosed(page, id, "settings");

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator(`#${id}-nav`)).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/navigation_menu\/server_state/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await ready(page, id, "settings");
    await trigger(page, id, "billing").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "billing");
  });
});

test.describe("shared viewport and a server", () => {
  test("an open panel survives server ticks and the server can open one", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    pushCount,
  }) => {
    await gotoExample("navigation_menu", "viewport");
    const id = "nav-viewport";
    await ready(page, id, "settings");
    const viewport = page.locator(`#${id}-viewport`);

    await trigger(page, id, "settings").hover();
    await expectOpen(page, id, "settings");
    await expect(viewport.locator(`#${id}-content-settings`)).toBeVisible();
    await serverTickWhileOpen(page, { ticks: 2 });
    // Not patched, so the panel is still in the viewport, with its links.
    await expectOpen(page, id, "settings");
    await expect(viewport.locator(`#${id}-content-settings`)).toBeVisible();
    await expect(viewport.locator("a")).toHaveCount(3);
    await page.keyboard.press("Escape");

    // The person's two changes (open, close) reached the server.
    const changes = page.locator("#nav-viewport-changes");
    await expect(changes).toHaveText("2");

    const before = await pushCount(page);
    await page.locator("#nav-viewport-open-billing").click();
    await expectOpen(page, id, "billing");
    await expect(page.locator("#nav-viewport-value")).toHaveText("billing");
    await page.waitForTimeout(400);
    // The button's own event, and nothing from the menu.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(changes).toHaveText("2");
    await page.locator("#nav-viewport-close").dispatchEvent("click");
    await expectClosed(page, id, "billing");
    await page.waitForTimeout(300);
    await expect(changes).toHaveText("2");
  });

  test("a new remount term mounts the menu again with the new current link", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("navigation_menu", "viewport");
    const id = "nav-viewport";
    await ready(page, id, "settings");

    await trigger(page, id, "settings").hover();
    await expectOpen(page, id, "settings");
    await expect(link(page, id, "page-profile")).toHaveAttribute(
      "aria-current",
      "page",
    );
    await link(page, id, "page-security").click();
    await page.mouse.move(5, 5);
    await expect(page).toHaveURL(/\?page=security$/);
    await expect(page.locator("#nav-viewport-page")).toHaveText("security");

    // The menu is mounted again once it has closed: the new current link is in
    // the new menu.
    await expect(link(page, id, "page-security")).toHaveAttribute(
      "aria-current",
      "page",
    );
    await ready(page, id, "settings");
    await expectClosed(page, id, "settings");
    await trigger(page, id, "settings").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "settings");
    await expect(link(page, id, "page-security")).toHaveAttribute(
      "aria-current",
      "page",
    );
    await expect(link(page, id, "page-profile")).not.toHaveAttribute(
      "aria-current",
      /.*/,
    );
  });
});

test.describe("right to left", () => {
  test("the arrows follow the reading direction and a panel lines up with its trigger's start edge", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("navigation_menu", "no_viewport");
    const id = "nav-plain";
    await ready(page, id, "guides");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl"),
    );
    // The bar is laid out from the right: Guides is the first, rightmost item.
    const g = (await trigger(page, id, "guides").boundingBox())!;
    const r = (await trigger(page, id, "reference").boundingBox())!;
    expect(g.x).toBeGreaterThan(r.x);

    await trigger(page, id, "guides").focus();
    // ArrowLeft goes to the next item, ArrowRight to the previous.
    await page.keyboard.press("ArrowLeft");
    await expect(trigger(page, id, "reference")).toBeFocused();
    await page.keyboard.press("ArrowRight");
    await expect(trigger(page, id, "guides")).toBeFocused();

    await page.keyboard.press("Enter");
    await expectOpen(page, id, "guides");
    await expectAligned(panel(page, id, "guides"), trigger(page, id, "guides"), {
      side: "bottom",
      offset: 6,
      align: "start",
    });
    // Start is the right edge now: the panel grows to the left.
    const p = (await panel(page, id, "guides").boundingBox())!;
    expect(p.x + p.width).toBeCloseTo(g.x + g.width, 0);
  });

  test("the shared viewport lines up with the start edge too", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("navigation_menu", "basic");
    const id = "nav-basic";
    await ready(page, id, "home");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl"),
    );
    await trigger(page, id, "components").focus();
    await page.keyboard.press("Enter");
    await expectOpen(page, id, "components");
    await expectAligned(
      page.locator(`#${id}-viewport`),
      trigger(page, id, "components"),
      { side: "bottom", offset: 6, align: "start", tolerance: 1.5 },
    );
  });
});

test.describe("accessibility", () => {
  for (const example of EXAMPLES) {
    test(`${example}: axe finds nothing serious, closed and open, light and dark`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("navigation_menu", example, { theme });
        const first = {
          basic: ["nav-basic", "home"],
          no_viewport: ["nav-plain", "guides"],
          server_state: ["nav-server", "settings"],
          viewport: ["nav-viewport", "settings"],
        }[example];
        await ready(page, first[0], first[1]);
        await axeCheck(page);

        await trigger(page, first[0], first[1]).focus();
        await page.keyboard.press("Enter");
        await expectOpen(page, first[0], first[1]);
        await settled(page);
        await axeCheck(page);
      });
    });
  }
});
