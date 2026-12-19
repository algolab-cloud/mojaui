// M0-01: the `:attrs` container strategy (plan 6.1) for UI SDK dialog,
// popover and tabs inside a LiveView, against the lab app in
// proofs/containers (port 4101).
//
//   E2E_BASE_URL=http://localhost:4101 npx playwright test proofs/containers.spec.ts
//
// A "snapshot" maps each part (its data-lab-part) to the attributes UI SDK
// owns on it: role, aria-*, data-*, tabindex, popover, open, inert, hidden,
// and style (popup positioning).
import { expect, test, type Page } from "@playwright/test";

type Snapshot = Record<string, Record<string, string>>;

// e2e/playwright.config.ts gives baseURL, but its testDir is ./tests; when
// this file runs with `-c proofs` (no config) the URL comes from here.
test.use({ baseURL: process.env.E2E_BASE_URL ?? "http://localhost:4101" });

const snap = (page: Page): Promise<Snapshot> =>
  page.evaluate(() => (window as any).__labSnapshot());

async function ready(page: Page, path = "/") {
  await page.goto(path);
  await page.waitForSelector("[data-phx-main].phx-connected");
  await page.waitForFunction(() => (window as any).__labUpgraded === true);
  await settle(page);
}

// Two animation frames: UI SDK writes some attributes in the frame after a
// change.
const settle = (page: Page) =>
  page.evaluate(
    () => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r))),
  );

// A click that is not a pointer press, so it does not count as an outside
// press for an open popover, and works while a modal dialog makes the page
// inert. It still goes through phx-click.
async function domClick(page: Page, id: string) {
  await page.evaluate((id) => document.getElementById(id)!.click(), id);
}

async function rerender(page: Page) {
  const rev = Number(await page.textContent("#rev"));
  await domClick(page, "btn-rerender");
  await expect(page.locator("#rev")).toHaveText(String(rev + 1));
  await settle(page);
}

async function pushPatch(page: Page) {
  const n = await page.textContent("#param-n");
  const next = n === "-" ? "1" : String(Number(n) + 1);
  await domClick(page, "btn-patch");
  await expect(page.locator("#param-n")).toHaveText(next);
  await expect(page).toHaveURL(new RegExp(`n=${next}`));
  await settle(page);
}

async function reconnect(page: Page) {
  // Wait for some ticks, so the remount (ticks start again at 0) shows.
  await expect.poll(async () => Number(await page.textContent("#ticks"))).toBeGreaterThan(2);
  const ticks = Number(await page.textContent("#ticks"));
  await page.evaluate(() => {
    const s = (window as any).liveSocket;
    s.disconnect();
    s.connect();
  });
  await page.waitForSelector("[data-phx-main]:not(.phx-connected)", { state: "attached" }).catch(() => {});
  await page.waitForSelector("[data-phx-main].phx-connected");
  // let the rejoin patch and at least one timer patch land
  await page.waitForTimeout(1200);
  expect(Number(await page.textContent("#ticks")), "the LiveView mounted again").toBeLessThan(ticks);
  await settle(page);
}

async function navigateAwayAndBack(page: Page) {
  await domClick(page, "link-away");
  await expect(page.locator("#other-title")).toBeVisible();
  await page.click("#link-back");
  await page.waitForSelector("#dialog-root");
  await page.waitForSelector("[data-phx-main].phx-connected");
  await settle(page);
}

// Fails the test with a readable list of lost or changed attributes.
function expectSame(before: Snapshot, after: Snapshot, label: string) {
  const changes: string[] = [];
  for (const part of new Set([...Object.keys(before), ...Object.keys(after)])) {
    const a = before[part] ?? {};
    const b = after[part] ?? {};
    for (const name of new Set([...Object.keys(a), ...Object.keys(b)])) {
      if (a[name] !== b[name]) {
        changes.push(`${part} ${name}: ${JSON.stringify(a[name])} -> ${JSON.stringify(b[name])}`);
      }
    }
  }
  expect(changes, `attributes changed ${label}`).toEqual([]);
}

// Guards against a vacuous pass: UI SDK really upgraded the parts.
function expectUpgraded(s: Snapshot) {
  expect(s["dialog-trigger-button"]?.["aria-haspopup"]).toBe("dialog");
  expect(s["dialog-title"]?.["role"]).toBe("heading");
  expect(s["popover-trigger-button"]?.["aria-expanded"]).toBeDefined();
  expect(s["tabs-list"]?.["role"]).toBe("tablist");
  expect(s["tabs-tab-account-button"]?.["role"]).toBe("tab");
  expect(s["tabs-panel-account"]?.["aria-labelledby"]).toBe("tab-account");
}

const widgets = {
  dialog: {
    async open(page: Page) {
      await page.click("#dialog-trigger-button");
      await expect(page.locator("#dialog-content")).toHaveAttribute("data-open", "");
      await expect(page).toHaveURL(/dialog=open/);
    },
    async expectOpen(page: Page) {
      await expect(page.locator("#dialog-content")).toBeVisible();
      await expect(page.locator("#dialog-content")).toHaveAttribute("role", "dialog");
      await expect(page.locator("#dialog-content")).toHaveAttribute("aria-modal", "true");
      await expect(page.locator("#dialog-trigger-button")).toHaveAttribute(
        "aria-controls",
        "dialog-content",
      );
    },
  },
  popover: {
    async open(page: Page) {
      await page.click("#popover-trigger-button");
      await expect(page.locator("#popover-content")).toHaveAttribute("data-open", "");
      await expect(page).toHaveURL(/popover=open/);
    },
    async expectOpen(page: Page) {
      await expect(page.locator("#popover-content")).toBeVisible();
      await expect(page.locator("#popover-content")).toHaveAttribute(
        "aria-labelledby",
        "popover-title",
      );
      await expect(page.locator("#popover-trigger-button")).toHaveAttribute(
        "aria-expanded",
        "true",
      );
      // still anchored under its trigger (UI SDK's inline positioning styles
      // survived the patch)
      const t = (await page.locator("#popover-trigger-button").boundingBox())!;
      const c = (await page.locator("#popover-content").boundingBox())!;
      expect(c.y, "popover below its trigger").toBeGreaterThanOrEqual(t.y + t.height - 1);
      expect(c.y, "popover next to its trigger").toBeLessThan(t.y + t.height + 24);
      expect(c.x + c.width, "popover overlaps its trigger horizontally").toBeGreaterThan(t.x);
      expect(c.x, "popover overlaps its trigger horizontally").toBeLessThan(t.x + t.width);
    },
  },
  "alert-dialog": {
    async open(page: Page) {
      await page.click("#alert-dialog-trigger-button");
      await expect(page.locator("#alert-dialog-content")).toHaveAttribute("data-open", "");
    },
    async expectOpen(page: Page) {
      await expect(page.locator("#alert-dialog-content")).toBeVisible();
      await expect(page.locator("#alert-dialog-content")).toHaveAttribute("role", "alertdialog");
      await expect(page.locator("#alert-dialog-content")).toHaveAttribute(
        "aria-labelledby",
        "alert-dialog-title",
      );
    },
  },
  drawer: {
    async open(page: Page) {
      await page.click("#drawer-trigger-button");
      await expect(page.locator("#drawer-content")).toHaveAttribute("data-open", "");
      // wait for the spring to finish
      await expect(page.locator("#drawer-content")).toHaveAttribute(
        "style",
        /--drawer-progress: 1;/,
      );
    },
    async expectOpen(page: Page) {
      await expect(page.locator("#drawer-content")).toBeVisible();
      await expect(page.locator("#drawer-content")).toHaveAttribute("role", "dialog");
      await expect(page.locator("#drawer-content")).toHaveAttribute(
        "aria-labelledby",
        "drawer-title",
      );
      // UI SDK's viewport still wraps the content
      await expect(page.locator("#drawer-viewport > #drawer-content")).toHaveCount(1);
      await expect(page.locator("ui-drawer-viewport")).toHaveCount(1);
    },
  },
  command: {
    // "Open" for a command menu: a filter typed into its input.
    async open(page: Page) {
      await page.click("#command-input-field");
      await page.keyboard.type("fold");
      await expect(page.locator("#command-item-new-file")).toBeHidden();
    },
    async expectOpen(page: Page) {
      await expect(page.locator("#command-input-field")).toHaveValue("fold");
      await expect(page.locator("#command-item-new-file")).toBeHidden();
      await expect(page.locator("#command-item-settings")).toBeHidden();
      await expect(page.locator("#command-item-new-folder")).toBeVisible();
      await expect(page.locator("#command-input-field")).toHaveAttribute("role", "combobox");
      await expect(page.locator("#command-input-field")).toHaveAttribute(
        "aria-activedescendant",
        "command-item-new-folder",
      );
    },
  },
  tabs: {
    async open(page: Page) {
      await page.click("#tab-password");
      await expect(page.locator("#tab-password")).toHaveAttribute("aria-selected", "true");
      await expect(page).toHaveURL(/tab=password/);
    },
    async expectOpen(page: Page) {
      await expect(page.locator("#tab-password")).toHaveAttribute("aria-selected", "true");
      await expect(page.locator("#tabs-panel-password")).toBeVisible();
      await expect(page.locator("#tabs-panel-password")).toHaveAttribute("role", "tabpanel");
      await expect(page.locator("#tabs-panel-account")).toBeHidden();
    },
  },
};

test.describe("M0-01 :attrs container strategy", () => {
  test("hazard: UI SDK defined before connect loses its attributes to the join patch", async ({
    page,
  }) => {
    await ready(page, "/?upgrade=eager");
    const before: Snapshot = await page.evaluate(() => (window as any).__preConnect);
    expectUpgraded(before);
    const after = await snap(page);
    // The spike's finding, reproduced: the first patch after connect strips
    // what UI SDK wrote before phx-mounted could protect it.
    expect(after["tabs-tab-account-button"]?.["role"]).toBeUndefined();
    expect(after["tabs-panel-account"]?.["aria-labelledby"]).toBeUndefined();
  });

  test("closed: attributes survive connect, re-render, push_patch, reconnect and navigation", async ({
    page,
  }) => {
    await ready(page);
    const s0 = await snap(page);
    expectUpgraded(s0);
    await page.waitForTimeout(1200); // timer patches
    expectSame(s0, await snap(page), "after timer patches");
    await rerender(page);
    expectSame(s0, await snap(page), "after a server re-render");
    await pushPatch(page);
    expectSame(s0, await snap(page), "after push_patch");
    await reconnect(page);
    expectSame(s0, await snap(page), "after a reconnect");
    await navigateAwayAndBack(page);
    expectSame(s0, await snap(page), "after live navigation away and back");
  });

  for (const [name, w] of Object.entries(widgets)) {
    test(`${name} open: attributes survive re-render, push_patch, reconnect and navigation`, async ({
      page,
    }) => {
      await ready(page);
      await w.open(page);
      await settle(page);
      const s0 = await snap(page);
      await w.expectOpen(page);

      await page.waitForTimeout(1200);
      expectSame(s0, await snap(page), "after timer patches");
      await rerender(page);
      expectSame(s0, await snap(page), "after a server re-render");
      await w.expectOpen(page);
      await pushPatch(page);
      expectSame(s0, await snap(page), "after push_patch");
      await w.expectOpen(page);
      await reconnect(page);
      expectSame(s0, await snap(page), "after a reconnect");
      await w.expectOpen(page);

      // Navigating away closes the widget (its state lives in the URL, and
      // the link back has none): the fresh copy must upgrade fully, and
      // opening it again must give the same attributes as before.
      await navigateAwayAndBack(page);
      expectUpgraded(await snap(page));
      await w.open(page);
      await settle(page);
      expectSame(s0, await snap(page), "after navigation away, back, and opening again");
      await rerender(page);
      expectSame(s0, await snap(page), "after a re-render on the new page");
      await w.expectOpen(page);
    });
  }

  test("dialog: typing in a live form keeps focus and caret; errors and stream rows update", async ({
    page,
  }) => {
    await ready(page);
    await widgets.dialog.open(page);
    const input = page.locator("#profile_name");
    await input.click();
    const rows0 = await page.locator("#rows li").count();

    await page.keyboard.type("a", { delay: 50 });
    await expect(page.locator(".form-error")).toHaveText("Name must be at least 3 characters");
    await page.waitForTimeout(1100); // a timer patch while typing
    await page.keyboard.type("bc", { delay: 50 });
    await expect(page.locator(".form-error")).toHaveCount(0);
    await expect(input).toBeFocused();

    // caret: move to the start and insert there, across server patches
    // arrow keys, not Home: WebKit on macOS does not move the caret with Home
    for (let i = 0; i < 3; i++) await page.keyboard.press("ArrowLeft");
    await page.waitForTimeout(1100);
    await page.keyboard.type("x");
    await expect(input).toHaveValue("xabc");
    expect(await input.evaluate((el: HTMLInputElement) => el.selectionStart)).toBe(1);
    await expect(input).toBeFocused();

    // clear it: the error comes back
    for (let i = 0; i < 3; i++) await page.keyboard.press("ArrowRight");
    for (let i = 0; i < 4; i++) await page.keyboard.press("Backspace");
    await expect(page.locator(".form-error")).toHaveText("Name is required");
    await expect(input).toBeFocused();

    // streamed rows keep arriving inside the open dialog
    await expect
      .poll(() => page.locator("#rows li").count(), { timeout: 5000 })
      .toBeGreaterThan(rows0 + 1);
    await widgets.dialog.expectOpen(page);
  });

  test("dialog: focus is trapped and returns to the trigger on Escape", async ({ page }) => {
    await ready(page);
    await page.focus("#dialog-trigger-button");
    await page.keyboard.press("Enter");
    await expect(page.locator("#dialog-content")).toHaveAttribute("data-open", "");
    const tab = "Tab";
    const shiftTab = "Shift+Tab";
    const inside = () =>
      page.evaluate(() => !!document.getElementById("dialog-content")!.contains(document.activeElement));
    expect(await inside()).toBe(true);
    for (let i = 0; i < 8; i++) {
      await page.keyboard.press(tab);
      expect(await inside(), `focus inside after Tab ${i + 1}`).toBe(true);
    }
    for (let i = 0; i < 4; i++) {
      await page.keyboard.press(shiftTab);
      expect(await inside(), `focus inside after Shift+Tab ${i + 1}`).toBe(true);
    }
    await rerender(page);
    expect(await inside(), "focus inside after a server re-render").toBe(true);

    await page.keyboard.press("Escape");
    await expect(page.locator("#dialog-content")).toBeHidden();
    await expect(page.locator("#dialog-trigger-button")).toBeFocused();
    await expect(page.locator("#server-dialog-open")).toHaveText("false");
  });

  test("popover: Escape closes it and returns focus to the trigger", async ({ page }) => {
    await ready(page);
    await widgets.popover.open(page);
    await rerender(page);
    await page.locator("#popover-input").focus();
    await page.keyboard.press("Escape");
    await expect(page.locator("#popover-content")).toBeHidden();
    await expect(page.locator("#popover-trigger-button")).toBeFocused();
  });

  test("server opens and closes the dialog and popover, and selects a tab, through the wrapper's data-*", async ({
    page,
  }) => {
    await ready(page);

    await page.click("#btn-server-open-dialog");
    await expect(page.locator("#dialog-root")).toHaveAttribute("data-lab-open", "true");
    await widgets.dialog.expectOpen(page);
    await domClick(page, "btn-server-close-dialog");
    await expect(page.locator("#dialog-root")).toHaveAttribute("data-lab-open", "false");
    await expect(page.locator("#dialog-content")).toBeHidden();

    await domClick(page, "btn-server-open-popover");
    await expect(page.locator("#popover-root")).toHaveAttribute("data-lab-open", "true");
    await widgets.popover.expectOpen(page);
    await domClick(page, "btn-server-close-popover");
    await expect(page.locator("#popover-root")).toHaveAttribute("data-lab-open", "false");
    await expect(page.locator("#popover-content")).toBeHidden();

    await domClick(page, "btn-server-tab");
    await expect(page.locator("#tabs-root")).toHaveAttribute("data-lab-value", "password");
    await widgets.tabs.expectOpen(page);

    // The user's own change reaches the server, and the server's state
    // follows it.
    await page.click("#tab-account");
    await expect(page.locator("#server-tab")).toHaveText("account");
  });
});
