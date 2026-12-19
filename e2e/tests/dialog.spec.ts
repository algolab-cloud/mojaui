// Dialog (class C, strategy attrs): APG "Dialog (Modal)" keys, focus, the
// server's open state with no echo, a live form, a stream and server ticks
// inside the open dialog, reconnect and live navigation, axe in both themes.
import { test, expect, type Page } from "../fixtures/moja";

const EXAMPLES = ["basic", "form", "server_open", "stream", "scroll"] as const;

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
      `${id}-close-x`,
      `${id}-close-x-button`,
    ];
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
  }, id);
}

// Wait until the open dialog has finished its opening transition.
async function settled(page: Page) {
  await expect
    .poll(() =>
      page.evaluate(() => {
        const c = document.querySelector('[role="dialog"]');
        if (!c || c.hasAttribute("data-starting-style")) return false;
        const style = getComputedStyle(c);
        return (
          style.opacity === "1" &&
          (style.scale === "none" || style.scale === "1")
        );
      }),
    )
    .toBe(true);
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

test.describe("keyboard and focus", () => {
  test("focus moves in, is trapped, and Escape returns it to the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dialog", "basic");
    const trigger = page.locator("#dialog-basic-trigger-button");
    const content = page.locator("#dialog-basic-content");

    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "dialog");
    await expect(content).toHaveAttribute("aria-modal", "true");
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "dialog-basic-title",
    );
    await expect(content).toHaveAttribute(
      "aria-describedby",
      "dialog-basic-description",
    );
    // The dialog's accessible name comes from its title.
    await expect(
      page.getByRole("dialog", { name: "Edit profile" }),
    ).toBeVisible();

    // Focus moves into the dialog.
    await expect(page.locator("#dialog-basic-name")).toBeFocused();

    const inside = () =>
      page.evaluate(() =>
        document
          .getElementById("dialog-basic-content")!
          .contains(document.activeElement),
      );
    for (let i = 0; i < 8; i++) {
      await page.keyboard.press("Tab");
      expect(await inside()).toBe(true);
    }
    for (let i = 0; i < 4; i++) {
      await page.keyboard.press("Shift+Tab");
      expect(await inside()).toBe(true);
    }

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test("the close button and a dialog_close close it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dialog", "basic");
    const trigger = page.locator("#dialog-basic-trigger-button");
    const content = page.locator("#dialog-basic-content");

    await trigger.click();
    await expect(content).toBeVisible();
    await page.getByRole("button", { name: "Close" }).click();
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();

    await trigger.click();
    await expect(content).toBeVisible();
    await page.locator("#dialog-basic-close > button").click();
    await expect(content).toBeHidden();
  });
});

test.describe("server state", () => {
  test("the server opens and closes it with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("dialog", "server_open");
    const content = page.locator("#dialog-server-content");
    const state = page.locator("#dialog-server-state");

    let before = await pushCount(page);
    await page.locator("#dialog-server-open").click();
    await expect(content).toBeVisible();
    await expect(page.locator("#dialog-server-close")).toBeFocused();
    await page.waitForTimeout(300);
    // One push: the button's own click. No openchange echo.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the dialog open.");

    before = await pushCount(page);
    await page.locator("#dialog-server-close").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the dialog closed.");
    await expect(page.locator("#dialog-server-closes")).toHaveText(
      "Closed by the person: 0",
    );
  });

  test("a person's close reaches the server as open: false", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dialog", "server_open");
    const content = page.locator("#dialog-server-content");
    const state = page.locator("#dialog-server-state");
    const closes = page.locator("#dialog-server-closes");

    // Opened from the trigger: the server hears open: true.
    await page.locator("#dialog-server-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(state).toHaveText("The server sees the dialog open.");

    // Escape.
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(state).toHaveText("The server sees the dialog closed.");
    await expect(closes).toHaveText("Closed by the person: 1");

    // A press on the overlay.
    await page.locator("#dialog-server-trigger-button").click();
    await expect(content).toBeVisible();
    await page.mouse.click(10, 10);
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 2");

    // The close button in the corner.
    await page.locator("#dialog-server-trigger-button").click();
    await expect(content).toBeVisible();
    await page.locator("#dialog-server-close-x-button").click();
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 3");
    await expect(state).toHaveText("The server sees the dialog closed.");
  });

  test("MojaUI.JS opens and closes it in the browser only", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("dialog", "server_open");
    const content = page.locator("#dialog-server-content");
    const state = page.locator("#dialog-server-state");

    // A property write fires no UI SDK event, so nothing is pushed.
    const before = await pushCount(page);
    await page.locator("#dialog-server-open-client").click();
    await expect(content).toBeVisible();
    await page.locator("#dialog-server-close-client").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before);
    await expect(state).toHaveText("The server sees the dialog closed.");
    await expect(page.locator("#dialog-server-closes")).toHaveText(
      "Closed by the person: 0",
    );
  });

  test("open across server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("dialog", "server_open");
    const content = page.locator("#dialog-server-content");
    const description = page.locator("#dialog-server-description");

    await page.locator("#dialog-server-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(page.locator("#dialog-server-content")).toHaveAttribute(
      "aria-labelledby",
      "dialog-server-title",
    );
    await page.waitForTimeout(400);
    const open = await snapshot(page, "dialog-server");
    expect(open["dialog-server-content"]["role"]).toBe("dialog");
    expect(open["dialog-server-trigger-button"]["aria-controls"]).toBe(
      "dialog-server-content",
    );
    const firstTick = await description.textContent();

    // Two server patches while open: the content is patched, the ARIA stays.
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await description.textContent()).not.toBe(firstTick);
    expect(await snapshot(page, "dialog-server")).toEqual(open);

    // Closed by the person; the closed state survives ticks as well.
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    // Wait for the closing transition to finish (UI SDK drops `inert`).
    await expect
      .poll(
        async () =>
          "inert" in
          (await snapshot(page, "dialog-server"))["dialog-server-content"],
      )
      .toBe(false);
    const closed = await snapshot(page, "dialog-server");
    expect(closed["dialog-server-trigger-button"]["aria-haspopup"]).toBe(
      "dialog",
    );
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "dialog-server")).toEqual(closed);

    // A reconnect mounts the LiveView again (closed on the server).
    await reconnect(page);
    await expect.poll(() => snapshot(page, "dialog-server")).toEqual(closed);
    await page.locator("#dialog-server-trigger-button").click();
    await expect(content).toBeVisible();
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "dialog-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();

    // Live navigation away and back.
    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#dialog-server")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/dialog\/server_open/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await page.locator("#dialog-server-trigger-button").click();
    await expect(content).toBeVisible();
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "dialog-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(page.locator("#dialog-server-trigger-button")).toBeFocused();
  });
});

test.describe("live content", () => {
  test("typing keeps focus and the caret across validation and ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("dialog", "form");
    await page.locator("#dialog-form-trigger-button").click();
    const name = page.locator("#dialog-form-name");
    await expect(name).toBeFocused();

    await name.pressSequentially("a");
    await expect(page.locator("#dialog-form-name-error")).toHaveText(
      "Name must be at least 2 characters.",
    );
    await expect(name).toHaveAttribute("aria-invalid", "true");

    await name.pressSequentially("mani");
    await expect(page.locator("#dialog-form-name-error")).toHaveCount(0);

    // Put the caret inside the word, let the server patch twice, type again.
    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowLeft");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(name).toBeFocused();
    expect(
      await name.evaluate((el: HTMLInputElement) => el.selectionStart),
    ).toBe(3);
    await page.keyboard.type("X");
    await expect(name).toHaveValue("amaXni");
    await expect(page.locator("#dialog-form-content")).toBeVisible();

    // A valid submit closes the dialog from the server.
    await page.locator("#dialog-form-email").fill("a@example.com");
    await page.getByRole("button", { name: "Send invite" }).click();
    await expect(page.locator("#dialog-form-content")).toBeHidden();
    await expect(page.locator("#dialog-form-saved")).toHaveText(
      "Invited amaXni.",
    );
  });

  test("streamed rows appear while it is open", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("dialog", "stream");
    await page.locator("#dialog-stream-trigger-button").click();
    const rows = page.locator("#dialog-stream-rows > li");
    await serverTickWhileOpen(page, { ticks: 1 });
    const before = await rows.count();
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(page.locator("#dialog-stream-content")).toBeVisible();
    expect(await rows.count()).toBeGreaterThanOrEqual(before + 2);
    await expect(page.locator("#dialog-stream-content")).toHaveAttribute(
      "role",
      "dialog",
    );
  });

  test("long content scrolls inside the dialog, which fits the viewport", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dialog", "scroll");
    await page.locator("#dialog-scroll-trigger-button").click();
    const content = page.locator("#dialog-scroll-content");
    await expect(content).toBeVisible();
    const box = (await content.boundingBox())!;
    const viewport = page.viewportSize()!;
    expect(box.y).toBeGreaterThanOrEqual(0);
    expect(box.y + box.height).toBeLessThanOrEqual(viewport.height);
    const body = page.locator("#dialog-scroll-body");
    expect(await body.evaluate((el) => el.scrollHeight > el.clientHeight)).toBe(
      true,
    );
    await page.locator("#dialog-scroll-accept > button").click();
    await expect(content).toBeHidden();
  });
});

test.describe("text", () => {
  test("the close button is named in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("dialog", "basic", { locale: "sw" });
    await page.locator("#dialog-basic-trigger-button").click();
    await expect(page.getByRole("button", { name: "Funga" })).toBeVisible();
    await expect(
      page.getByRole("dialog", { name: "Hariri wasifu" }),
    ).toBeVisible();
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
        // axe runs twice; slow in an emulated engine.
        test.slow();
        await gotoExample("dialog", example, { theme });
        await axeCheck(page);
        await page.locator('[id$="-trigger-button"]').first().click();
        await expect(page.locator('[role="dialog"]')).toBeVisible();
        await settled(page);
        await axeCheck(page);
      });
    }
  }
});
