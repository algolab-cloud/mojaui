// Alert dialog (class C, strategy attrs): APG "Alert Dialog" keys, initial
// focus on the cancel button, no dismissal from outside, the server's open
// state with no echo, an action that is a live event, typing inside while the
// server patches, reconnect and live navigation, axe in both themes.
import { test, expect, type Page } from "../fixtures/moja";

const EXAMPLES = ["basic", "server_open", "live_action"] as const;

// The attributes UI SDK owns on the parts (the ignore list), one map per part.
async function snapshot(page: Page, id: string) {
  return page.evaluate((id) => {
    const owned = (name: string) =>
      name === "role" ||
      name === "tabindex" ||
      name === "popover" ||
      name === "open" ||
      name === "inert" ||
      name === "hidden" ||
      name.startsWith("aria-") ||
      (name.startsWith("data-") &&
        !name.startsWith("data-phx") &&
        !name.startsWith("data-moja"));
    const parts = [
      `${id}-dialog`,
      `${id}-trigger`,
      `${id}-trigger-button`,
      `${id}-backdrop`,
      `${id}-content`,
      `${id}-title`,
      `${id}-description`,
      `${id}-cancel`,
    ];
    const out: Record<string, Record<string, string>> = {};
    for (const part of parts) {
      const el = document.getElementById(part);
      if (!el) continue;
      out[part] = Object.fromEntries(
        [...el.attributes]
          .filter((a) => owned(a.name))
          .map((a) => [a.name, a.value])
      );
    }
    return out;
  }, id);
}

// Wait until the open dialog has finished its opening transition.
async function settled(page: Page) {
  await expect
    .poll(() =>
      page.evaluate(() => {
        const c = document.querySelector('[role="alertdialog"]');
        if (!c || c.hasAttribute("data-starting-style")) return false;
        const style = getComputedStyle(c);
        return (
          style.opacity === "1" &&
          (style.scale === "none" || style.scale === "1")
        );
      })
    )
    .toBe(true);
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

test.describe("keyboard and focus", () => {
  test("opens on the cancel button, traps focus, and Escape returns it to the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert_dialog", "basic");
    const trigger = page.locator("#alert-basic-trigger-button");
    const content = page.locator("#alert-basic-content");

    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "alertdialog");
    await expect(content).toHaveAttribute("aria-modal", "true");
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "alert-basic-title"
    );
    await expect(content).toHaveAttribute(
      "aria-describedby",
      "alert-basic-description"
    );
    await expect(
      page.getByRole("alertdialog", { name: "Are you absolutely sure?" })
    ).toBeVisible();

    // Focus starts on the least destructive answer.
    await expect(page.locator("#alert-basic-cancel > button")).toBeFocused();

    const inside = () =>
      page.evaluate(() =>
        document
          .getElementById("alert-basic-content")!
          .contains(document.activeElement)
      );
    for (let i = 0; i < 5; i++) {
      await page.keyboard.press("Tab");
      expect(await inside()).toBe(true);
    }
    for (let i = 0; i < 3; i++) {
      await page.keyboard.press("Shift+Tab");
      expect(await inside()).toBe(true);
    }

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test("a press outside leaves it open; cancel and action close it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert_dialog", "basic");
    const trigger = page.locator("#alert-basic-trigger-button");
    const content = page.locator("#alert-basic-content");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await page.mouse.click(10, 10);
    await page.mouse.click(1400, 880);
    await page.waitForTimeout(300);
    await expect(content).toBeVisible();

    await page.locator("#alert-basic-cancel > button").click();
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();

    await trigger.click();
    await expect(content).toBeVisible();
    await page.locator("#alert-basic-action > button").click();
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });
});

test.describe("server state", () => {
  test("the server opens and closes it with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("alert_dialog", "server_open");
    const content = page.locator("#alert-server-content");
    const state = page.locator("#alert-server-state");

    let before = await pushCount(page);
    await page.locator("#alert-server-open").click();
    await expect(content).toBeVisible();
    await expect(page.locator("#alert-server-cancel > button")).toBeFocused();
    await page.waitForTimeout(300);
    // One push: the button's own click. No openchange echo.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the dialog open.");

    before = await pushCount(page);
    await page.locator("#alert-server-close").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the dialog closed.");
    await expect(page.locator("#alert-server-closes")).toHaveText(
      "Closed by the person: 0"
    );
  });

  test("a person's close reaches the server as open: false; outside presses do not", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("alert_dialog", "server_open");
    const content = page.locator("#alert-server-content");
    const state = page.locator("#alert-server-state");
    const closes = page.locator("#alert-server-closes");

    await page.locator("#alert-server-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(state).toHaveText("The server sees the dialog open.");

    // A press outside sends nothing and changes nothing.
    await settled(page);
    const before = await pushCount(page);
    await page.mouse.click(10, 10);
    await page.waitForTimeout(300);
    await expect(content).toBeVisible();
    expect(await pushCount(page)).toBe(before);

    // Escape.
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(state).toHaveText("The server sees the dialog closed.");
    await expect(closes).toHaveText("Closed by the person: 1");

    // The cancel button.
    await page.locator("#alert-server-trigger-button").click();
    await expect(content).toBeVisible();
    await page.locator("#alert-server-cancel > button").click();
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 2");
    await expect(state).toHaveText("The server sees the dialog closed.");
  });

  test("MojaUI.JS opens and closes it in the browser only", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("alert_dialog", "server_open");
    const content = page.locator("#alert-server-content");

    const before = await pushCount(page);
    await page.locator("#alert-server-open-client").click();
    await expect(content).toBeVisible();
    await page.locator("#alert-server-close-client").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before);
    await expect(page.locator("#alert-server-state")).toHaveText(
      "The server sees the dialog closed."
    );
  });

  test("open across server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("alert_dialog", "server_open");
    const content = page.locator("#alert-server-content");
    const description = page.locator("#alert-server-description");

    await page.locator("#alert-server-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "alert-server-title"
    );
    await page.waitForTimeout(400);
    const open = await snapshot(page, "alert-server");
    expect(open["alert-server-content"]["role"]).toBe("alertdialog");
    expect(open["alert-server-trigger-button"]["aria-controls"]).toBe(
      "alert-server-content"
    );
    const firstTick = await description.textContent();

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await description.textContent()).not.toBe(firstTick);
    expect(await snapshot(page, "alert-server")).toEqual(open);

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect
      .poll(
        async () =>
          "inert" in
          (
            await snapshot(page, "alert-server")
          )["alert-server-content"]
      )
      .toBe(false);
    const closed = await snapshot(page, "alert-server");
    expect(closed["alert-server-trigger-button"]["aria-haspopup"]).toBe(
      "dialog"
    );
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "alert-server")).toEqual(closed);

    await reconnect(page);
    await expect.poll(() => snapshot(page, "alert-server")).toEqual(closed);
    await page.locator("#alert-server-trigger-button").click();
    await expect(content).toBeVisible();
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "alert-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#alert-server")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/alert_dialog\/server_open/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await page.locator("#alert-server-trigger-button").click();
    await expect(content).toBeVisible();
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "alert-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(page.locator("#alert-server-trigger-button")).toBeFocused();
  });
});

test.describe("a live action", () => {
  test("typing keeps focus and the caret; the action is a live event and closes it", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("alert_dialog", "live_action");
    const content = page.locator("#alert-live-content");
    const name = page.locator("#alert-live-name");
    const del = page.locator("#alert-live-delete");

    await page.locator("#alert-live-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(page.locator("#alert-live-cancel > button")).toBeFocused();
    await expect(del).toBeDisabled();

    await name.focus();
    await name.pressSequentially("gardn");
    await expect(name).toHaveValue("gardn");
    await page.keyboard.press("ArrowLeft");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(name).toBeFocused();
    expect(
      await name.evaluate((el: HTMLInputElement) => el.selectionStart)
    ).toBe(4);
    await page.keyboard.type("e");
    await expect(name).toHaveValue("garden");
    // The server enables the action once the name matches.
    await expect(del).toBeEnabled();
    await expect(content).toBeVisible();

    await del.click();
    await expect(content).toBeHidden();
    await expect(page.locator("#alert-live-deleted")).toHaveText(
      "Deleted on the server: 1"
    );
    await expect(page.locator("#alert-live-state")).toHaveText(
      "The server sees the dialog closed."
    );
    await expect(page.locator("#alert-live-trigger-button")).toBeFocused();
  });
});

test.describe("text", () => {
  test("named in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("alert_dialog", "basic", { locale: "sw" });
    await page.locator("#alert-basic-trigger-button").click();
    await expect(
      page.getByRole("alertdialog", { name: "Una uhakika kabisa?" })
    ).toBeVisible();
    await expect(page.getByRole("button", { name: "Ghairi" })).toBeFocused();
  });
});

test.describe("accessibility", () => {
  for (const example of EXAMPLES) {
    for (const theme of ["light", "dark"] as const) {
      test(`axe: ${example}, closed and open, ${theme}`, async ({
        page,
        gotoExample,
        axeCheck,
      }) => {
        test.slow();
        await gotoExample("alert_dialog", example, { theme });
        await axeCheck(page);
        await page.locator('[id$="-trigger-button"]').first().click();
        await expect(page.locator('[role="alertdialog"]')).toBeVisible();
        await settled(page);
        await axeCheck(page);
      });
    }
  }
});
