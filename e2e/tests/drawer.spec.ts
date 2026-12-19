// Drawer (class C, UI SDK's drawer from the bottom, strategy attrs): APG
// "Dialog (Modal)" keys, focus, the bottom sheet's shape (rounded top, a
// handle bar, flush to the bottom), the server's open state with no echo, a
// live form and live buttons inside, reconnect and live navigation, axe in
// both themes.
import { test, expect, type Page } from "../fixtures/moja";

const EXAMPLES = ["basic", "form", "server_open"] as const;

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
      `${id}-drawer`,
      `${id}-trigger`,
      `${id}-trigger-button`,
      `${id}-backdrop`,
      `${id}-viewport`,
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
          .map((a) => [a.name, a.value])
      );
    }
    return out;
  }, id);
}

// Wait until the open drawer has come to rest.
async function settled(page: Page) {
  await expect
    .poll(() =>
      page.evaluate(() => {
        const c = document.querySelector<HTMLElement>(
          "ui-drawer-content[data-open]"
        );
        if (!c || c.hasAttribute("data-starting-style")) return false;
        const t = getComputedStyle(c).translate;
        return (
          (t === "none" || t === "0px" || t === "0px 0px") &&
          c.style.getPropertyValue("--drawer-progress") === "1"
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

async function edges(page: Page, id: string) {
  return page.evaluate((id) => {
    const c = document.getElementById(`${id}-content`)!;
    const s = getComputedStyle(c);
    const r = c.getBoundingClientRect();
    return {
      side: c.getAttribute("data-side"),
      left: r.left,
      right: r.right,
      top: r.top,
      bottom: r.bottom,
      width: r.width,
      height: r.height,
      borders: [
        s.borderTopWidth,
        s.borderRightWidth,
        s.borderBottomWidth,
        s.borderLeftWidth,
      ],
      radius: s.borderRadius,
      backdrop: getComputedStyle(document.getElementById(`${id}-backdrop`)!)
        .backgroundColor,
    };
  }, id);
}

test.describe("keyboard and focus", () => {
  test("focus moves in, is trapped, and Escape returns it to the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("drawer", "basic");
    const trigger = page.locator("#drawer-basic-trigger-button");
    const content = page.locator("#drawer-basic-content");

    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "dialog");
    await expect(content).toHaveAttribute("aria-modal", "true");
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "drawer-basic-title"
    );
    await expect(content).toHaveAttribute(
      "aria-describedby",
      "drawer-basic-description"
    );
    await expect(page.getByRole("dialog", { name: "Move goal" })).toBeVisible();
    await expect(page.locator("#drawer-basic-less")).toBeFocused();

    const inside = () =>
      page.evaluate(() =>
        document
          .getElementById("drawer-basic-content")!
          .contains(document.activeElement)
      );
    for (let i = 0; i < 6; i++) {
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

  test("a drawer_close and the overlay close it; buttons inside are live", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("drawer", "basic");
    const trigger = page.locator("#drawer-basic-trigger-button");
    const content = page.locator("#drawer-basic-content");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    // The server answers the buttons while the drawer is open.
    await page.locator("#drawer-basic-more").click();
    await expect(page.locator("#drawer-basic-goal")).toHaveText("360");
    await page.locator("#drawer-basic-less").click();
    await page.locator("#drawer-basic-less").click();
    await expect(page.locator("#drawer-basic-goal")).toHaveText("340");
    await expect(content).toBeVisible();
    await page.locator("#drawer-basic-close > button").click();
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await page.mouse.click(10, 10);
    await expect(content).toBeHidden();
  });
});

test.describe("shape", () => {
  test("flush to the bottom, rounded at the top, with a handle bar", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("drawer", "basic");
    const viewport = page.viewportSize()!;
    await page.locator("#drawer-basic-trigger-button").click();
    await settled(page);
    const e = await edges(page, "drawer-basic");
    expect(e.side).toBe("bottom");
    expect(e.bottom).toBeCloseTo(viewport.height, 0);
    expect(e.left).toBeCloseTo(0, 0);
    expect(e.width).toBeCloseTo(viewport.width, 0);
    expect(e.height).toBeLessThanOrEqual(viewport.height * 0.8 + 1);
    // border-t only; rounded-t-lg (10px), square at the bottom.
    expect(e.borders).toEqual(["1px", "0px", "0px", "0px"]);
    const radius = await page
      .locator("#drawer-basic-content")
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return [
          s.borderTopLeftRadius,
          s.borderTopRightRadius,
          s.borderBottomRightRadius,
          s.borderBottomLeftRadius,
        ];
      });
    expect(radius).toEqual(["10px", "10px", "0px", "0px"]);
    expect(e.backdrop).toMatch(
      /^(rgba\(0, 0, 0, 0\.5\)|oklab\(0 0 0 \/ 0\.5\)|color\(srgb 0 0 0 \/ 0\.5\))$/
    );
    const handle = page.locator("#drawer-basic-handle");
    await expect(handle).toBeVisible();
    await expect(handle).toHaveAttribute("aria-hidden", "true");
    const hb = (await handle.boundingBox())!;
    expect(hb.width).toBeCloseTo(100, 0);
    expect(hb.height).toBeCloseTo(8, 0);
    expect(hb.x + hb.width / 2).toBeCloseTo(viewport.width / 2, 0);
  });
});

test.describe("server state", () => {
  test("the server opens and closes it with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("drawer", "server_open");
    const content = page.locator("#drawer-server-content");
    const state = page.locator("#drawer-server-state");

    let before = await pushCount(page);
    await page.locator("#drawer-server-open").click();
    await expect(content).toBeVisible();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the drawer open.");

    before = await pushCount(page);
    await page.locator("#drawer-server-close").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the drawer closed.");
    await expect(page.locator("#drawer-server-closes")).toHaveText(
      "Closed by the person: 0"
    );
  });

  test("a person's close reaches the server as open: false", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("drawer", "server_open");
    const content = page.locator("#drawer-server-content");
    const state = page.locator("#drawer-server-state");
    const closes = page.locator("#drawer-server-closes");
    const trigger = page.locator("#drawer-server-trigger-button");

    await trigger.click();
    await expect(content).toBeVisible();
    await expect(state).toHaveText("The server sees the drawer open.");

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(state).toHaveText("The server sees the drawer closed.");
    await expect(closes).toHaveText("Closed by the person: 1");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await page.mouse.click(10, 10);
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 2");

    await trigger.click();
    await expect(content).toBeVisible();
    // A drag downwards from the handle.
    await settled(page);
    const handle = (await page.locator("#drawer-server-handle").boundingBox())!;
    const x = handle.x + handle.width / 2;
    const y = handle.y + handle.height / 2;
    await page.mouse.move(x, y);
    await page.mouse.down();
    // Stay inside the viewport: Firefox drops a pointerup outside it.
    const bottom = page.viewportSize()!.height - 2;
    for (let i = 1; i <= 10; i++)
      await page.mouse.move(x, y + ((bottom - y) * i) / 10);
    await page.mouse.up();
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 3");
    await expect(state).toHaveText("The server sees the drawer closed.");
  });

  test("MojaUI.JS opens and closes it in the browser only", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("drawer", "server_open");
    const content = page.locator("#drawer-server-content");

    const before = await pushCount(page);
    await page.locator("#drawer-server-open-client").click();
    await expect(content).toBeVisible();
    await page.locator("#drawer-server-close-client").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before);
    await expect(page.locator("#drawer-server-state")).toHaveText(
      "The server sees the drawer closed."
    );
  });

  test("open across server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("drawer", "server_open");
    const content = page.locator("#drawer-server-content");
    const description = page.locator("#drawer-server-description");
    const trigger = page.locator("#drawer-server-trigger-button");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    const open = await snapshot(page, "drawer-server");
    expect(open["drawer-server-content"]["role"]).toBe("dialog");
    expect(open["drawer-server-trigger-button"]["aria-controls"]).toBe(
      "drawer-server-content"
    );
    // The server-rendered viewport is still the content's parent.
    expect(await content.evaluate((el) => el.parentElement!.id)).toBe(
      "drawer-server-viewport"
    );
    const firstTick = await description.textContent();

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await description.textContent()).not.toBe(firstTick);
    expect(await snapshot(page, "drawer-server")).toEqual(open);
    const box = (await content.boundingBox())!;
    expect(box.width).toBeGreaterThan(300);

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect
      .poll(
        async () =>
          "inert" in
          (
            await snapshot(page, "drawer-server")
          )["drawer-server-content"]
      )
      .toBe(false);
    const closed = await snapshot(page, "drawer-server");
    expect(closed["drawer-server-trigger-button"]["aria-haspopup"]).toBe(
      "dialog"
    );
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "drawer-server")).toEqual(closed);

    await reconnect(page);
    await expect.poll(() => snapshot(page, "drawer-server")).toEqual(closed);
    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "drawer-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#drawer-server")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/drawer\/server_open/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "drawer-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });
});

test.describe("live content", () => {
  test("typing keeps focus and the caret across validation and ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("drawer", "form");
    await page.locator("#drawer-form-trigger-button").click();
    const name = page.locator("#drawer-form-name");
    await expect(name).toBeFocused();

    await name.pressSequentially("a");
    await expect(page.locator("#drawer-form-name-error")).toHaveText(
      "Name must be at least 2 characters."
    );
    await expect(name).toHaveAttribute("aria-invalid", "true");

    await name.pressSequentially("mani");
    await expect(page.locator("#drawer-form-name-error")).toHaveCount(0);

    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowLeft");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(name).toBeFocused();
    expect(
      await name.evaluate((el: HTMLInputElement) => el.selectionStart)
    ).toBe(3);
    await page.keyboard.type("X");
    await expect(name).toHaveValue("amaXni");
    await expect(page.locator("#drawer-form-content")).toBeVisible();

    await page.locator("#drawer-form-email").fill("a@example.com");
    await page.getByRole("button", { name: "Send invite" }).click();
    await expect(page.locator("#drawer-form-content")).toBeHidden();
    await expect(page.locator("#drawer-form-saved")).toHaveText(
      "Invited amaXni."
    );
  });
});

test.describe("text", () => {
  test("named in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("drawer", "basic", { locale: "sw" });
    await page.locator("#drawer-basic-trigger-button").click();
    await expect(
      page.getByRole("dialog", { name: "Lengo la mazoezi" })
    ).toBeVisible();
    await expect(page.locator("#drawer-basic-less")).toHaveAccessibleName(
      "Punguza"
    );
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
        await gotoExample("drawer", example, { theme });
        await axeCheck(page);
        await page.locator('[id$="-trigger-button"]').first().click();
        await expect(page.locator('[role="dialog"]')).toBeVisible();
        await settled(page);
        await axeCheck(page);
      });
    }
  }
});
