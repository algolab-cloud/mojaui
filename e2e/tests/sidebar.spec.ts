// Sidebar (class B, colocated hook, `sheet` on phones): collapse to the icon
// rail by the trigger, the rail and Ctrl/⌘+B; the state kept in a cookie
// across a reload and a live navigation; the server's open state with no
// echo; patches and reconnect; tooltips on the rail only; the phone sheet
// with the M3-02 dialog checks at 390 px; axe in both themes at both widths.
import { test, expect, type Page } from "../fixtures/moja";

const SIDEBAR = "#app-sidebar";

// Safari on macOS moves Tab through links and buttons only with Option.
const back = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin"
    ? "Alt+Shift+Tab"
    : "Shift+Tab";
const forward = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";
const TRIGGER = "button[data-sidebar=trigger]";

const state = (page: Page) => page.locator(SIDEBAR).getAttribute("data-state");

async function cookie(page: Page) {
  const all = await page.context().cookies();
  return all.find((c) => c.name === "sidebar_state")?.value;
}

async function liveNavigate(page: Page, href: string) {
  await page.evaluate((href) => {
    const main = document.querySelector("[data-phx-main]")!;
    (window as any).liveSocket.execJS(
      main,
      JSON.stringify([["navigate", { href }]])
    );
  }, href);
}

// The open phone sheet has come to rest.
async function sheetSettled(page: Page) {
  await expect
    .poll(() =>
      page.evaluate(() => {
        const c = document.querySelector<HTMLElement>(
          "#app-sidebar-mobile-content[data-open]"
        );
        if (!c || c.hasAttribute("data-starting-style")) return false;
        return c.style.getPropertyValue("--drawer-progress") === "1";
      })
    )
    .toBe(true);
}

test.describe("collapse to the icon rail", () => {
  test("the trigger collapses and expands it, tells the server and saves the cookie", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("sidebar", "app");
    const container = page.locator("#app-sidebar-container");
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "expanded"
    );
    await expect(container).toHaveCSS("width", "260px");

    const before = await pushCount(page);
    await page.locator(TRIGGER).click();

    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-collapsible",
      "icon"
    );
    await expect(container).toHaveCSS("width", "48px");
    await expect(page.locator("#app-state")).toHaveText(
      "The server has it collapsed."
    );
    await expect(page.locator("#app-state")).toHaveAttribute(
      "data-changes",
      "1"
    );
    expect(await pushCount(page)).toBe(before + 1);
    expect(await cookie(page)).toBe("false");

    // Labels, counts and group labels give way on the rail.
    await expect(page.locator("#nav-calls > span")).toBeHidden();
    await expect(
      page.locator("#app-sidebar [data-sidebar=menu-badge]")
    ).toBeHidden();

    await page.locator(TRIGGER).click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "expanded"
    );
    await expect(container).toHaveCSS("width", "260px");
    await expect(page.locator("#app-state")).toHaveAttribute(
      "data-changes",
      "2"
    );
    expect(await cookie(page)).toBe("true");
  });

  test("Ctrl+B and the rail toggle it", async ({ page, gotoExample }) => {
    await gotoExample("sidebar", "app");
    await page.locator("#app-page-title").click();

    await page.keyboard.press("Control+b");
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await page.keyboard.press("Control+b");
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "expanded"
    );

    const rail = page.locator("#app-sidebar [data-sidebar=rail]");
    await expect(rail).toHaveAttribute("tabindex", "-1");
    await rail.click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
  });

  test("the items keep their accessible names on the rail and the current page", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("sidebar", "app");
    const nav = page.getByRole("navigation", { name: "Main menu" });
    await expect(nav.getByRole("link", { name: "Overview" })).toHaveAttribute(
      "aria-current",
      "page"
    );
    await page.locator(TRIGGER).click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await expect(nav.getByRole("link", { name: "Calls" })).toBeVisible();

    // Keyboard focus on the rail shows the D7 outline.
    const overview = nav.getByRole("link", { name: "Overview" });
    await nav.getByRole("link", { name: "Calls" }).focus();
    await page.keyboard.press(back(browserName));
    await expect(overview).toBeFocused();
    await expect
      .poll(() => overview.evaluate((el) => getComputedStyle(el).outlineWidth))
      .toBe("2px");
    await expect(overview).toHaveCSS("outline-style", "solid");
  });
});

test.describe("the saved state", () => {
  test("collapsed survives a reload, from the cookie", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sidebar", "app");
    await page.locator(TRIGGER).click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );

    await gotoExample("sidebar", "app");
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-collapsible",
      "icon"
    );
    await expect(page.locator("#app-sidebar-container")).toHaveCSS(
      "width",
      "48px"
    );
  });

  test("collapsed survives a live navigation, a patch and a reconnect", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("sidebar", "app");
    await page.locator(TRIGGER).click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );

    // A patch link: the page changes, the sidebar stays collapsed.
    await page.locator("#nav-calls").click();
    await expect(page).toHaveURL(/page=calls/);
    await expect(page.locator("#app-page-title")).toHaveText("Calls");
    await expect(page.locator("#nav-calls")).toHaveAttribute(
      "aria-current",
      "page"
    );
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );

    // Every icon is still drawn after the current item moved (no skipped part
    // left behind by a remount).
    await expect(page.locator("#app-sidebar [data-phx-skip]")).toHaveCount(0);
    for (const id of ["nav-overview", "nav-calls"]) {
      expect(
        await page.locator(`#${id} svg > *`).count(),
        `${id} lost its icon`
      ).toBeGreaterThan(0);
    }

    // A live navigation mounts a new LiveView, whose server says open.
    const marker = await page.evaluate(() => {
      (window as any).__sameDocument = true;
      return true;
    });
    expect(marker).toBe(true);
    await liveNavigate(page, "/examples/sidebar/app?page=team&locale=en");
    await expect(page.locator("#app-page-title")).toHaveText("Team");
    expect(await page.evaluate(() => (window as any).__sameDocument)).toBe(
      true
    );
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await expect(page.locator(SIDEBAR)).toHaveAttribute("data-open", "true");

    await reconnect(page);
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
  });
});

test.describe("the server's state", () => {
  test("the server collapses and expands it with no echo", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("sidebar", "app");
    const before = await pushCount(page);

    await page.locator("#app-server-toggle").click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute("data-open", "false");
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-collapsible",
      "icon"
    );

    await page.locator("#app-server-toggle").click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "expanded"
    );

    await page.waitForTimeout(300);
    // Two clicks on the button, nothing from the sidebar.
    expect(await pushCount(page)).toBe(before + 2);
    await expect(page.locator("#app-state")).toHaveAttribute(
      "data-changes",
      "0"
    );
    // The server's change is saved too, so a reload keeps it.
    expect(await cookie(page)).toBe("true");
  });
});

test.describe("tooltips", () => {
  test("shown on the rail, never when expanded", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sidebar", "app");
    const tip = page.locator("ui-tooltip#nav-calls-tooltip ui-tooltip-content");

    await page.locator("#nav-calls").hover();
    await page.waitForTimeout(300);
    await expect(tip).toBeHidden();

    await page.locator("#app-page-title").hover();
    await page.locator(TRIGGER).click();
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "collapsed"
    );
    await page.locator("#nav-calls").hover();
    await expect(tip).toBeVisible();
    await expect(tip).toHaveText("Calls");
    await expect(page.locator("#nav-calls")).toHaveAccessibleDescription(
      "Calls"
    );
  });
});

test.describe("phone: the sheet at 390 px", () => {
  test.use({ viewport: { width: 390, height: 844 } });

  test("the trigger opens the sheet; focus is trapped; Escape returns focus", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("sidebar", "app");
    await expect(page.locator("#app-sidebar-container")).toBeHidden();

    const trigger = page.locator(TRIGGER);
    await trigger.focus();
    await page.keyboard.press("Enter");

    const content = page.locator("#app-sidebar-mobile-content");
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "dialog");
    await expect(content).toHaveAttribute("aria-modal", "true");
    await expect(page.getByRole("dialog", { name: "Main menu" })).toBeVisible();
    await sheetSettled(page);
    await expect(content).toHaveCSS("width", "288px");
    const box = (await content.boundingBox())!;
    expect(box.x).toBe(0);

    // Desktop state is not touched.
    await expect(page.locator(SIDEBAR)).toHaveAttribute(
      "data-state",
      "expanded"
    );

    const inside = () =>
      page.evaluate(() =>
        document
          .getElementById("app-sidebar-mobile-content")!
          .contains(document.activeElement)
      );
    expect(await inside()).toBe(true);
    const seen = new Set<string>();
    for (let i = 0; i < 14; i++) {
      await page.keyboard.press(forward(browserName));
      expect(await inside()).toBe(true);
      seen.add(await page.evaluate(() => document.activeElement!.id));
    }
    // Focus moved through the sheet and wrapped (11 stops: 10 links, the user button).
    expect(seen.size).toBe(11);

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test("a link in the sheet patches the page and closes the sheet", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sidebar", "app");
    await page.locator(TRIGGER).click();
    const content = page.locator("#app-sidebar-mobile-content");
    await expect(content).toBeVisible();
    await sheetSettled(page);

    await page.locator("#nav-billing-mobile").click();
    await expect(content).toBeHidden();
    await expect(page).toHaveURL(/page=billing/);
    await expect(page.locator("#app-page-title")).toHaveText(
      "Usage and billing"
    );

    // Opened again, the current link is marked.
    await page.locator(TRIGGER).click();
    await expect(content).toBeVisible();
    await expect(page.locator("#nav-billing-mobile")).toHaveAttribute(
      "aria-current",
      "page"
    );
    // No tooltip in the sheet.
    await page.locator("#nav-calls-mobile").hover();
    await page.waitForTimeout(300);
    await expect(
      page.locator("ui-tooltip#nav-calls-mobile-tooltip ui-tooltip-content")
    ).toBeHidden();
  });

  test("Ctrl+B opens and closes the sheet; the sheet stays open across a patch", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sidebar", "app");
    await page.locator("#app-page-title").click();
    const content = page.locator("#app-sidebar-mobile-content");

    await page.keyboard.press("Control+b");
    await expect(content).toBeVisible();
    await sheetSettled(page);

    // A server patch (the other copy's state) leaves the sheet open.
    await page.evaluate(() => {
      const main = document.querySelector("[data-phx-main]")!;
      (window as any).liveSocket.execJS(
        main,
        JSON.stringify([["patch", { href: "?page=tasks&locale=en" }]])
      );
    });
    await expect(page.locator("#app-page-title")).toHaveText("Tasks");
    await expect(content).toBeVisible();

    await page.keyboard.press("Control+b");
    await expect(content).toBeHidden();
  });

  test("Kiswahili: the sheet's name", async ({ page, gotoExample }) => {
    await gotoExample("sidebar", "app", { locale: "sw" });
    await page.locator(TRIGGER).click();
    await expect(page.getByRole("dialog", { name: "Menyu kuu" })).toBeVisible();
    await expect(page.locator(TRIGGER)).toHaveAccessibleName(
      "Fungua au funga menyu ya pembeni"
    );
  });
});

test.describe("accessibility", () => {
  for (const theme of ["light", "dark"] as const) {
    test(`axe: expanded and collapsed at 1440, ${theme}`, async ({
      page,
      gotoExample,
      axeCheck,
    }) => {
      await page.setViewportSize({ width: 1440, height: 900 });
      await gotoExample("sidebar", "app", { theme });
      await axeCheck(page);
      await page.locator(TRIGGER).click();
      await expect(page.locator(SIDEBAR)).toHaveAttribute(
        "data-state",
        "collapsed"
      );
      await page.waitForTimeout(300);
      await axeCheck(page);
    });

    test(`axe: closed and open sheet at 390, ${theme}`, async ({
      page,
      gotoExample,
      axeCheck,
    }) => {
      await page.setViewportSize({ width: 390, height: 844 });
      await gotoExample("sidebar", "app", { theme });
      await axeCheck(page);
      await page.locator(TRIGGER).click();
      await expect(page.locator("#app-sidebar-mobile-content")).toBeVisible();
      await sheetSettled(page);
      await axeCheck(page);
    });
  }
});
