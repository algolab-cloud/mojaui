// Popover (class C, strategy attrs): the trigger's APG keys, focus in and
// back, the server's open state with no echo, a live form and content the
// server patches while it is open, ARIA across ticks, a reconnect and live
// navigation, placement against the trigger, axe in both themes.
import { test, expect, type Page, corners } from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "form",
  "server_open",
  "live_content",
  "placement",
] as const;

// Safari does not Tab to buttons unless "Press Tab to highlight each item" is
// on, so on WebKit (macOS) the same move is Option+Tab. Elsewhere it is Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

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
        !name.startsWith("data-moja") &&
        // where the content landed; checked by the geometry tests
        name !== "data-side" &&
        name !== "data-align");
    const parts = [
      `${id}-popover`,
      `${id}-trigger`,
      `${id}-trigger-button`,
      `${id}-content`,
      `${id}-title`,
      `${id}-description`,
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

// UI SDK defines its elements once the LiveView has joined; wait for it.
async function ready(page: Page, id: string) {
  await expect(page.locator(`#${id}-trigger-button`)).toHaveAttribute(
    "aria-haspopup",
    "dialog",
  );
}

// Wait until the open content has finished its opening transition.
async function settled(page: Page, id: string) {
  await expect
    .poll(() =>
      page.evaluate((id) => {
        const c = document.getElementById(`${id}-content`);
        if (!c || c.hasAttribute("data-starting-style")) return false;
        const style = getComputedStyle(c);
        return (
          style.opacity === "1" &&
          (style.scale === "none" || style.scale === "1")
        );
      }, id),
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
  test("Enter opens it, focus moves in, Escape returns it to the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("popover", "basic");
    await ready(page, "popover-basic");
    const trigger = page.locator("#popover-basic-trigger-button");
    const content = page.locator("#popover-basic-content");

    await expect(trigger).toHaveAttribute("aria-expanded", "false");
    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect(content).toBeVisible();
    await expect(trigger).toHaveAttribute("aria-expanded", "true");
    await expect(trigger).toHaveAttribute(
      "aria-controls",
      "popover-basic-content",
    );
    await expect(content).toHaveAttribute("role", "dialog");
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "popover-basic-title",
    );
    await expect(content).toHaveAttribute(
      "aria-describedby",
      "popover-basic-description",
    );
    await expect(
      page.getByRole("dialog", { name: "Dimensions" }),
    ).toBeVisible();

    // Focus moves to the first focusable element inside.
    await expect(page.locator("#popover-basic-width")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(page.locator("#popover-basic-max-width")).toBeFocused();

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
    await expect(trigger).toHaveAttribute("aria-expanded", "false");
  });

  test("Space opens and closes it from the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("popover", "basic");
    await ready(page, "popover-basic");
    const trigger = page.locator("#popover-basic-trigger-button");
    const content = page.locator("#popover-basic-content");

    await trigger.focus();
    await page.keyboard.press("Space");
    await expect(content).toBeVisible();
    // Shift+Tab from the first field returns to the trigger, which stays open.
    await expect(page.locator("#popover-basic-width")).toBeFocused();
    await page.keyboard.press("Shift+Tab");
    await expect(trigger).toBeFocused();
    await expect(content).toBeVisible();
    await page.keyboard.press("Space");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test("Tab from the last element leaves it and closes it", async ({
    browserName,
    page,
    gotoExample,
  }) => {
    await gotoExample("popover", "basic");
    await ready(page, "popover-basic");
    await page.locator("#popover-basic-trigger-button").click();
    const last = page.locator("#popover-basic-max-height");
    await last.focus();
    await page.keyboard.press(tabKey(browserName));
    await expect(page.locator("#popover-basic-content")).toBeHidden();
  });

  test("a press outside and a popover_close close it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("popover", "form");
    await ready(page, "popover-form");
    const trigger = page.locator("#popover-form-trigger-button");
    const content = page.locator("#popover-form-content");

    await trigger.click();
    await expect(content).toBeVisible();
    await page.mouse.click(5, 5);
    await expect(content).toBeHidden();

    await trigger.click();
    await expect(content).toBeVisible();
    await page.locator("#popover-form-close > button").click();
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
    await gotoExample("popover", "server_open");
    await ready(page, "popover-server");
    const content = page.locator("#popover-server-content");
    const state = page.locator("#popover-server-state");

    let before = await pushCount(page);
    await page.locator("#popover-server-open").click();
    await expect(content).toBeVisible();
    await page.waitForTimeout(300);
    // One push: the button's own click. No openchange echo.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the popover open.");

    before = await pushCount(page);
    await page.locator("#popover-server-close").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the popover closed.");
    await expect(page.locator("#popover-server-closes")).toHaveText(
      "Closed by the person: 0",
    );
  });

  test("a person's close reaches the server as open: false", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("popover", "server_open");
    await ready(page, "popover-server");
    const trigger = page.locator("#popover-server-trigger-button");
    const content = page.locator("#popover-server-content");
    const state = page.locator("#popover-server-state");
    const closes = page.locator("#popover-server-closes");

    // Opened from the trigger: the server hears open: true.
    await trigger.click();
    await expect(content).toBeVisible();
    await expect(state).toHaveText("The server sees the popover open.");

    // Escape.
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(state).toHaveText("The server sees the popover closed.");
    await expect(closes).toHaveText("Closed by the person: 1");

    // A press outside.
    await trigger.click();
    await expect(content).toBeVisible();
    await page.mouse.click(5, 5);
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 2");

    // The trigger again.
    await trigger.click();
    await expect(content).toBeVisible();
    await trigger.click();
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 3");
    await expect(state).toHaveText("The server sees the popover closed.");
  });

  test("MojaUI.JS opens and closes it in the browser only", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("popover", "server_open");
    await ready(page, "popover-server");
    const content = page.locator("#popover-server-content");

    const before = await pushCount(page);
    await page.locator("#popover-server-open-client").click();
    await expect(content).toBeVisible();
    await page.locator("#popover-server-close-client").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before);
    await expect(page.locator("#popover-server-state")).toHaveText(
      "The server sees the popover closed.",
    );
  });

  test("open across server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
    expectAligned,
  }) => {
    await gotoExample("popover", "server_open");
    await ready(page, "popover-server");
    const trigger = page.locator("#popover-server-trigger-button");
    const content = page.locator("#popover-server-content");
    const description = page.locator("#popover-server-description");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page, "popover-server");
    const open = await snapshot(page, "popover-server");
    expect(open["popover-server-content"]["role"]).toBe("dialog");
    expect(open["popover-server-content"]["aria-labelledby"]).toBe(
      "popover-server-title",
    );
    expect(open["popover-server-trigger-button"]["aria-controls"]).toBe(
      "popover-server-content",
    );
    const firstTick = await description.textContent();

    // Two server patches while open: the content is patched, the ARIA and the
    // position stay.
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await description.textContent()).not.toBe(firstTick);
    expect(await snapshot(page, "popover-server")).toEqual(open);
    await expectAligned(content, trigger, { side: "bottom", offset: 4 });

    // Closed by the person; the closed state survives ticks as well.
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    const closed = await snapshot(page, "popover-server");
    expect(closed["popover-server-trigger-button"]["aria-haspopup"]).toBe(
      "dialog",
    );
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "popover-server")).toEqual(closed);

    // A reconnect mounts the LiveView again (closed on the server).
    await reconnect(page);
    await expect.poll(() => snapshot(page, "popover-server")).toEqual(closed);
    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page, "popover-server");
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "popover-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();

    // Live navigation away and back.
    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#popover-server")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/popover\/server_open/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await ready(page, "popover-server");
    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page, "popover-server");
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "popover-server")).toEqual(open);
    await expectAligned(content, trigger, { side: "bottom", offset: 4 });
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
    await gotoExample("popover", "form");
    await ready(page, "popover-form");
    await page.locator("#popover-form-trigger-button").click();
    const name = page.locator("#popover-form-name");
    await expect(name).toBeFocused();

    await name.pressSequentially("a");
    await expect(page.locator("#popover-form-name-error")).toHaveText(
      "A label needs at least 2 characters.",
    );
    await expect(name).toHaveAttribute("aria-invalid", "true");

    await name.pressSequentially("mani");
    await expect(page.locator("#popover-form-name-error")).toHaveCount(0);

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
    await expect(page.locator("#popover-form-content")).toBeVisible();

    // A valid submit closes the popover from the server.
    await page.getByRole("button", { name: "Save" }).click();
    await expect(page.locator("#popover-form-content")).toBeHidden();
    await expect(page.locator("#popover-form-saved")).toHaveText(
      "Saved the label amaXni.",
    );
  });

  test("content the server patches updates while open, focus kept", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("popover", "live_content");
    await ready(page, "popover-live");
    await page.locator("#popover-live-trigger-button").click();
    const content = page.locator("#popover-live-content");
    await expect(content).toBeVisible();
    const note = page.locator("#popover-live-note");
    await note.focus();
    await note.pressSequentially("ring back");
    // The caret at the start (Home does not move it in Safari on macOS).
    await note.evaluate((el: HTMLInputElement) => el.setSelectionRange(0, 0));

    const rows = page.locator("#popover-live-rows > li");
    const description = page.locator("#popover-live-description");
    const firstRow = await rows.first().getAttribute("id");
    const firstText = await description.textContent();

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    // The server's new rows and text are in the open popover.
    expect(await rows.first().getAttribute("id")).not.toBe(firstRow);
    expect(await description.textContent()).not.toBe(firstText);
    // Focus and the caret are where the person left them.
    await expect(note).toBeFocused();
    expect(
      await note.evaluate((el: HTMLInputElement) => el.selectionStart),
    ).toBe(0);
    await page.keyboard.type("Please ");
    await expect(note).toHaveValue("Please ring back");
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "popover-live-title",
    );
  });
});

test.describe("placement", () => {
  test("bottom start by default, 4 px from the trigger, w-72", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("popover", "server_open");
    await ready(page, "popover-server");
    const trigger = page.locator("#popover-server-trigger-button");
    const content = page.locator("#popover-server-content");
    await trigger.click();
    await settled(page, "popover-server");
    await expectAligned(content, trigger, {
      side: "bottom",
      offset: 4,
      align: "start",
    });
    // shadcn's box: 288 px wide, rounded-md, 16 px padding, a 1 px border.
    const style = await content.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        width: el.getBoundingClientRect().width,
        radius: s.borderTopLeftRadius,
        padding: s.paddingTop,
        border: s.borderTopWidth,
      };
    });
    expect(style).toEqual({
      width: 288,
      radius: corners.md,
      padding: "16px",
      border: "1px",
    });
  });

  test("align start, center and end against the trigger", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("popover", "placement");
    for (const align of ["start", "center", "end"] as const) {
      const id = `popover-align-${align}`;
      await ready(page, id);
      const trigger = page.locator(`#${id}-trigger-button`);
      const content = page.locator(`#${id}-content`);
      await trigger.click();
      await settled(page, id);
      await expectAligned(content, trigger, {
        side: "bottom",
        offset: 4,
        align,
      });
      await expect(content).toHaveAttribute("data-align", align);
      await page.keyboard.press("Escape");
      await expect(content).toBeHidden();
    }
  });

  test("each side opens on its edge of the trigger, 4 px away", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("popover", "placement");
    for (const side of ["top", "right", "bottom", "left"] as const) {
      const id = `popover-side-${side}`;
      await ready(page, id);
      const trigger = page.locator(`#${id}-trigger-button`);
      const content = page.locator(`#${id}-content`);
      await trigger.click();
      await settled(page, id);
      await expect(content).toHaveAttribute("data-side", side);
      if (side === "top" || side === "bottom") {
        await expectAligned(content, trigger, { side, offset: 4 });
      } else {
        const t = (await trigger.boundingBox())!;
        const c = (await content.boundingBox())!;
        const gap =
          side === "right" ? c.x - (t.x + t.width) : t.x - (c.x + c.width);
        expect(Math.abs(gap - 4)).toBeLessThanOrEqual(1);
        // align start: the tops line up.
        expect(Math.abs(c.y - t.y)).toBeLessThanOrEqual(1);
      }
      await page.keyboard.press("Escape");
      await expect(content).toBeHidden();
    }
  });
});

test.describe("text", () => {
  test("the popover is named in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("popover", "basic", { locale: "sw" });
    await ready(page, "popover-basic");
    await page.getByRole("button", { name: "Fungua kidirisha" }).click();
    await expect(page.getByRole("dialog", { name: "Vipimo" })).toBeVisible();
    await expect(page.getByLabel("Upana", { exact: true })).toBeVisible();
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
        await gotoExample("popover", example, { theme });
        const trigger = page.locator('[id$="-trigger-button"]').first();
        await expect(trigger).toHaveAttribute("aria-haspopup", "dialog");
        await axeCheck(page);
        await trigger.click();
        const id = (await trigger.getAttribute("id"))!.replace(
          /-trigger-button$/,
          "",
        );
        await expect(page.locator(`#${id}-content`)).toBeVisible();
        await settled(page, id);
        await axeCheck(page);
      });
    }
  }
});
