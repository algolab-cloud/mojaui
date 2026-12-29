// Tabs (class C, strategy attrs): APG "Tabs" keys with automatic and manual
// activation, horizontal and vertical; the server's value with no echo; a
// person's choice reaching the server; panels the server keeps patching (a
// live form keeps focus and caret); ARIA across ticks, a reconnect and live
// navigation; nav_tabs as links with aria-current; axe in both themes.
import { test, expect, type Page, corners } from "../fixtures/moja";
import type { Locator } from "@playwright/test";

type Settle = {
  page: Page;
  serverTickWhileOpen: (
    page: Page,
    options: { ticks: number },
  ) => Promise<unknown>;
  reconnect: (page: Page) => Promise<unknown>;
};

const EXAMPLES = [
  "basic",
  "server_value",
  "live_panel",
  "vertical",
  "nav",
] as const;

// The attributes UI SDK owns on the parts (the ignore list), one map per part.
async function snapshot(page: Page, id: string, values: string[]) {
  return page.evaluate(
    ({ id, values }) => {
      const owned = (name: string) =>
        name === "role" ||
        name === "tabindex" ||
        name === "hidden" ||
        name === "inert" ||
        name.startsWith("aria-") ||
        (name.startsWith("data-") &&
          !name.startsWith("data-phx") &&
          !name.startsWith("data-moja"));
      const parts = [`${id}-tabs`, `${id}-list`];
      for (const v of values)
        parts.push(
          `${id}-trigger-${v}`,
          `${id}-trigger-${v}-button`,
          `${id}-content-${v}`,
        );
      const out: Record<string, Record<string, string>> = {};
      for (const part of parts) {
        const el = document.getElementById(part);
        if (!el) continue;
        out[part] = Object.fromEntries(
          [...el.attributes]
            .filter((a) => owned(a.name))
            .map((a) => [a.name, a.value]),
        );
      }
      return out;
    },
    { id, values },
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

const tab = (page: Page, id: string, value: string) =>
  page.locator(`#${id}-trigger-${value}-button`);
const panel = (page: Page, id: string, value: string) =>
  page.locator(`#${id}-content-${value}`);

async function expectSelected(page: Page, id: string, value: string) {
  await expect(tab(page, id, value)).toHaveAttribute("aria-selected", "true");
  await expect(panel(page, id, value)).toBeVisible();
}

// The raised box is the list's `::before`, which slides to the selected tab. A
// browser without CSS anchors raises the tab itself.
async function expectMarked(selected: Locator) {
  await expect
    .poll(() =>
      selected.evaluate((el) => {
        const raised = (style: CSSStyleDeclaration) =>
          style.boxShadow !== "none" &&
          style.backgroundColor !== "rgba(0, 0, 0, 0)";
        if (!CSS.supports("anchor-scope: --x"))
          return raised(getComputedStyle(el));
        const list = el.closest("[data-slide]") as HTMLElement;
        const mark = getComputedStyle(list, "::before");
        const box = el.getBoundingClientRect();
        const left = box.left - list.getBoundingClientRect().left;
        return (
          raised(mark) &&
          Math.abs(parseFloat(mark.left) - left) < 1 &&
          Math.abs(parseFloat(mark.width) - box.width) < 1
        );
      }),
    )
    .toBe(true);
}

test.describe("keyboard (APG Tabs)", () => {
  test("automatic activation: arrows select and wrap, Home and End, Tab into the panel", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tabs", "basic");
    const id = "tabs-basic";
    await expect(page.locator(`#${id}-list`)).toHaveAttribute(
      "role",
      "tablist",
    );
    await expect(tab(page, id, "account")).toHaveAttribute("role", "tab");
    await expect(tab(page, id, "account")).toHaveAttribute(
      "aria-controls",
      `${id}-content-account`,
    );
    await expect(panel(page, id, "account")).toHaveAttribute(
      "role",
      "tabpanel",
    );
    await expect(panel(page, id, "account")).toHaveAttribute(
      "aria-labelledby",
      `${id}-trigger-account-button`,
    );
    await expectSelected(page, id, "account");
    await expect(panel(page, id, "password")).toBeHidden();
    // The list is one tab stop: the selected tab.
    await expect(tab(page, id, "account")).toHaveAttribute("tabindex", "0");
    await expect(tab(page, id, "password")).toHaveAttribute("tabindex", "-1");

    await tab(page, id, "account").focus();
    await page.keyboard.press("ArrowRight");
    await expect(tab(page, id, "password")).toBeFocused();
    await expectSelected(page, id, "password");
    await expect(panel(page, id, "account")).toBeHidden();

    // Wraps at both ends.
    await page.keyboard.press("ArrowRight");
    await expect(tab(page, id, "account")).toBeFocused();
    await expectSelected(page, id, "account");
    await page.keyboard.press("ArrowLeft");
    await expect(tab(page, id, "password")).toBeFocused();
    await expectSelected(page, id, "password");

    await page.keyboard.press("Home");
    await expect(tab(page, id, "account")).toBeFocused();
    await expectSelected(page, id, "account");
    await page.keyboard.press("End");
    await expect(tab(page, id, "password")).toBeFocused();
    await expectSelected(page, id, "password");

    // Up and Down do nothing in a horizontal list.
    await page.keyboard.press("ArrowDown");
    await expect(tab(page, id, "password")).toBeFocused();

    // Tab leaves the list for the panel's first field; Shift+Tab comes back.
    await page.keyboard.press("Tab");
    await expect(page.locator("#tabs-basic-current")).toBeFocused();
    await page.keyboard.press("Shift+Tab");
    await expect(tab(page, id, "password")).toBeFocused();

    // A click selects.
    await tab(page, id, "account").click();
    await expectSelected(page, id, "account");
  });

  test("vertical, manual activation: Up and Down move, Enter and Space select, a disabled tab is reached but not selected", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tabs", "vertical");
    const id = "tabs-vertical";
    await expect(page.locator(`#${id}-list`)).toHaveAttribute(
      "aria-orientation",
      "vertical",
    );
    await expectSelected(page, id, "general");

    await tab(page, id, "general").focus();
    await page.keyboard.press("ArrowDown");
    await expect(tab(page, id, "security")).toBeFocused();
    // Manual: focus moved, the selection did not.
    await expectSelected(page, id, "general");
    await page.keyboard.press("Enter");
    await expectSelected(page, id, "security");

    // Left and Right do nothing in a vertical list.
    await page.keyboard.press("ArrowRight");
    await expect(tab(page, id, "security")).toBeFocused();

    // The disabled tab is focusable, never selected.
    await page.keyboard.press("ArrowDown");
    await expect(tab(page, id, "integrations")).toBeFocused();
    await expect(tab(page, id, "integrations")).toHaveAttribute(
      "aria-disabled",
      "true",
    );
    await page.keyboard.press("Space");
    await page.keyboard.press("Enter");
    await expectSelected(page, id, "security");
    await expect(panel(page, id, "integrations")).toBeHidden();

    // Wraps; Space selects too.
    await page.keyboard.press("ArrowDown");
    await expect(tab(page, id, "general")).toBeFocused();
    await page.keyboard.press("Space");
    await expectSelected(page, id, "general");
    await page.keyboard.press("ArrowUp");
    await expect(tab(page, id, "integrations")).toBeFocused();

    // The list sits beside the panels.
    const list = (await page.locator(`#${id}-list`).boundingBox())!;
    const shown = (await panel(page, id, "general").boundingBox())!;
    expect(shown.x).toBeGreaterThan(list.x + list.width - 1);
  });
});

test.describe("server state", () => {
  test("the server sets the value with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("tabs", "server_value");
    const id = "tabs-server";
    await expectSelected(page, id, "overview");

    let before = await pushCount(page);
    await page.locator("#tabs-server-set-reports").click();
    await expectSelected(page, id, "reports");
    await expect(page.locator("#tabs-server-value")).toHaveText("reports");
    await page.waitForTimeout(300);
    // One push: the button's own click. No valuechange echo.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#tabs-server-changes")).toHaveText("0");

    before = await pushCount(page);
    await page.locator("#tabs-server-set-overview").click();
    await expectSelected(page, id, "overview");
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#tabs-server-changes")).toHaveText("0");
  });

  test("a person's choice reaches the server once", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("tabs", "server_value");
    const id = "tabs-server";

    let before = await pushCount(page);
    await tab(page, id, "analytics").click();
    await expectSelected(page, id, "analytics");
    await expect(page.locator("#tabs-server-value")).toHaveText("analytics");
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#tabs-server-changes")).toHaveText("1");

    // An arrow key selects (automatic activation) and tells the server too.
    before = await pushCount(page);
    await page.keyboard.press("ArrowRight");
    await expectSelected(page, id, "reports");
    await expect(page.locator("#tabs-server-value")).toHaveText("reports");
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#tabs-server-changes")).toHaveText("2");
  });

  // `selected` and `hidden` in the server's markup are for the time before the
  // script. Afterwards no patch or rejoin may bring back or take away a panel.
  const only = async (page: Page, id: string, value: string) => {
    const shown = page.locator(`[id^="${id}-content-"]:visible`);
    await expect(shown).toHaveCount(1);
    await expect(shown).toHaveId(`${id}-content-${value}`);
  };
  const settled = async (
    { page, serverTickWhileOpen, reconnect }: Settle,
    id: string,
    value: string,
  ) => {
    await only(page, id, value);
    await serverTickWhileOpen(page, { ticks: 2 });
    await only(page, id, value);
    await reconnect(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await only(page, id, value);
  };

  test("one panel shows through server patches of `selected` and a reconnect", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    const on = { page, serverTickWhileOpen, reconnect };
    // `selected` follows the server's value here.
    await gotoExample("tabs", "server_value");
    await settled(on, "tabs-server", "overview");
    await page.locator("#tabs-server-set-reports").click();
    await settled(on, "tabs-server", "reports");
    // The rejoined server says "overview" again and the widget keeps its tab, so
    // the server has to move away and back for a change to reach it.
    await page.locator("#tabs-server-set-reports").click();
    await expect(page.locator("#tabs-server-value")).toHaveText("reports");
    await page.locator("#tabs-server-set-overview").click();
    await settled(on, "tabs-server", "overview");
    await tab(page, "tabs-server", "analytics").click();
    await settled(on, "tabs-server", "analytics");
  });

  test("one panel shows when `selected` stays on the first and that panel is patched", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    const on = { page, serverTickWhileOpen, reconnect };
    // Here it stays on the first panel, and only that panel is patched.
    await gotoExample("tabs", "live_panel");
    await tab(page, "tabs-live", "activity").click();
    await only(page, "tabs-live", "activity");
    await settled(on, "tabs-live", "activity");
    await tab(page, "tabs-live", "notes").click();
    await page.locator("#tabs-live-note").fill("ab");
    await settled(on, "tabs-live", "notes");
  });

  test("selection and ARIA survive server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("tabs", "server_value");
    const id = "tabs-server";
    const values = ["overview", "analytics", "reports"];
    await expectSelected(page, id, "overview");
    const first = await snapshot(page, id, values);
    // Sanity: UI SDK really upgraded the parts.
    expect(first[`${id}-list`]["role"]).toBe("tablist");
    expect(first[`${id}-trigger-overview-button`]["aria-selected"]).toBe(
      "true",
    );
    expect(first[`${id}-content-analytics`]["hidden"]).toBe("");

    // Two server patches: the panels are patched, the ARIA stays.
    const tick = page.locator("#tabs-server-overview-tick");
    const before = await tick.textContent();
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await tick.textContent()).not.toBe(before);
    expect(await snapshot(page, id, values)).toEqual(first);

    // Another tab, chosen by the person, survives ticks as well.
    await tab(page, id, "analytics").click();
    await expectSelected(page, id, "analytics");
    await page.waitForTimeout(200);
    const second = await snapshot(page, id, values);
    expect(second[`${id}-trigger-analytics-button`]["aria-selected"]).toBe(
      "true",
    );
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, id, values)).toEqual(second);
    await expect(panel(page, id, "analytics")).toBeVisible();

    // A reconnect mounts the LiveView again; the element keeps its tab.
    await reconnect(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, id, values)).toEqual(second);

    // Live navigation away and back: a fresh mount, the server's tab.
    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator(`#${id}`)).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/tabs\/server_value/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await expectSelected(page, id, "overview");
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, id, values)).toEqual(first);
    // Still a working widget.
    await tab(page, id, "reports").click();
    await expectSelected(page, id, "reports");
    await expect(page.locator("#tabs-server-value")).toHaveText("reports");
  });
});

test.describe("live panels", () => {
  test("typing keeps focus and the caret across validation and ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("tabs", "live_panel");
    const note = page.locator("#tabs-live-note");
    await note.click();
    await note.pressSequentially("ab");
    await expect(
      page.getByText("A note needs at least 3 characters."),
    ).toBeVisible();
    await note.pressSequentially("cd");
    await expect(
      page.getByText("A note needs at least 3 characters."),
    ).toHaveCount(0);

    // Caret inside the word; two server patches; type again.
    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowLeft");
    const elapsed = await page.locator("#tabs-live-elapsed").textContent();
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await page.locator("#tabs-live-elapsed").textContent()).not.toBe(
      elapsed,
    );
    await expect(note).toBeFocused();
    expect(
      await note.evaluate((el: HTMLInputElement) => el.selectionStart),
    ).toBe(2);
    await page.keyboard.type("X");
    await expect(note).toHaveValue("abXcd");
    await expectSelected(page, "tabs-live", "notes");

    // The hidden panel is patched too, and shows the latest rows.
    await tab(page, "tabs-live", "activity").click();
    await expectSelected(page, "tabs-live", "activity");
    const rows = page.locator("#tabs-live-rows > li").first();
    const latest = await rows.textContent();
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect(rows).not.toHaveText(latest!);
    await expect(panel(page, "tabs-live", "activity")).toHaveAttribute(
      "role",
      "tabpanel",
    );
  });
});

test.describe("nav_tabs", () => {
  test("links with aria-current, reached with Tab, patched by the server", async ({
    page,
    gotoExample,
    browserName,
  }) => {
    await gotoExample("tabs", "nav");
    const nav = page.getByRole("navigation", { name: "Settings" });
    await expect(nav).toBeVisible();
    await expect(page.locator("#tabs-nav [role=tab]")).toHaveCount(0);
    await expect(page.locator("#tabs-nav [role=tablist]")).toHaveCount(0);

    const profile = nav.getByRole("link", { name: "Profile" });
    const billing = nav.getByRole("link", { name: "Billing" });
    const team = nav.getByRole("link", { name: "Team" });
    await expect(profile).toHaveAttribute("aria-current", "page");
    await expect(billing).not.toHaveAttribute("aria-current", /.*/);

    // Links are separate tab stops. Safari (WebKit on macOS) moves between
    // links with Option+Tab, as the system setting has it by default.
    await profile.focus();
    await page.keyboard.press(browserName === "webkit" ? "Alt+Tab" : "Tab");
    await expect(billing).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/section=billing/);
    await expect(billing).toHaveAttribute("aria-current", "page");
    await expect(profile).not.toHaveAttribute("aria-current", /.*/);
    await expect(page.locator("#tabs-nav-section")).toHaveText(
      "Section: billing",
    );

    await team.click();
    await expect(page).toHaveURL(/section=team/);
    await expect(team).toHaveAttribute("aria-current", "page");
    await expectMarked(team);
  });
});

test.describe("shape", () => {
  test("shadcn's list: 36 px high, 3 px padding, the selected tab raised", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tabs", "basic");
    const list = page.locator("#tabs-basic-list");
    const box = (await list.boundingBox())!;
    expect(Math.round(box.height)).toBe(36);
    const style = await list.evaluate((el) => {
      const s = getComputedStyle(el);
      return { padding: s.paddingTop, radius: s.borderTopLeftRadius };
    });
    expect(style.padding).toBe("3px");
    expect(style.radius).toBe(corners.lg);
    const account = tab(page, "tabs-basic", "account");
    await expectMarked(account);
    expect(
      await account.evaluate((el) => getComputedStyle(el).borderTopLeftRadius),
    ).toBe(corners.md);
    await tab(page, "tabs-basic", "password").click();
    await expectMarked(tab(page, "tabs-basic", "password"));
  });
});

test.describe("text", () => {
  test("the examples in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("tabs", "basic", { locale: "sw" });
    await expect(
      page.getByRole("tablist", { name: "Mipangilio ya akaunti" }),
    ).toBeVisible();
    await expect(page.getByRole("tab", { name: "Akaunti" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    await expect(page.getByRole("tab", { name: "Nenosiri" })).toBeVisible();
  });
});

test.describe("accessibility", () => {
  for (const example of EXAMPLES) {
    for (const theme of ["light", "dark"] as const) {
      test(`axe: ${example}, ${theme}`, async ({
        page,
        gotoExample,
        axeCheck,
      }) => {
        test.slow();
        await gotoExample("tabs", example, { theme });
        if (example !== "nav")
          await expect(page.locator('[role="tab"]').first()).toBeVisible();
        await axeCheck(page);
      });
    }
  }
});
