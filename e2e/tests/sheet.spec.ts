// Sheet (class C, UI SDK's drawer with a side, strategy attrs): APG "Dialog
// (Modal)" keys, focus, the four sides (square, flush, border on the inner
// edge only, logical in a right-to-left page), the server's open state with
// no echo, a live form, reconnect and live navigation, axe in both themes.
import { test, expect, type Page } from "../fixtures/moja";

const EXAMPLES = ["basic", "sides", "form", "server_open", "scroll"] as const;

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
      `${id}-sheet`,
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

// Wait until the open sheet has come to rest.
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
    await gotoExample("sheet", "basic");
    const trigger = page.locator("#sheet-basic-trigger-button");
    const content = page.locator("#sheet-basic-content");

    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "dialog");
    await expect(content).toHaveAttribute("aria-modal", "true");
    await expect(content).toHaveAttribute(
      "aria-labelledby",
      "sheet-basic-title"
    );
    await expect(content).toHaveAttribute(
      "aria-describedby",
      "sheet-basic-description"
    );
    await expect(
      page.getByRole("dialog", { name: "Edit profile" })
    ).toBeVisible();
    await expect(page.locator("#sheet-basic-name")).toBeFocused();

    const inside = () =>
      page.evaluate(() =>
        document
          .getElementById("sheet-basic-content")!
          .contains(document.activeElement)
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

  test("the close button, a sheet_close and the overlay close it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sheet", "basic");
    const trigger = page.locator("#sheet-basic-trigger-button");
    const content = page.locator("#sheet-basic-content");

    await trigger.click();
    await expect(content).toBeVisible();
    await page.getByRole("button", { name: "Close" }).first().click();
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();

    await trigger.click();
    await expect(content).toBeVisible();
    await page.locator("#sheet-basic-close > button").click();
    await expect(content).toBeHidden();

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await page.mouse.click(10, 10);
    await expect(content).toBeHidden();
  });
});

test.describe("sides", () => {
  test("each side: flush to its edge, square, a border on the inner edge only", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sheet", "sides");
    const viewport = page.viewportSize()!;
    const expected = {
      start: { side: "left", borders: ["0px", "1px", "0px", "0px"] },
      end: { side: "right", borders: ["0px", "0px", "0px", "1px"] },
      top: { side: "top", borders: ["0px", "0px", "1px", "0px"] },
      bottom: { side: "bottom", borders: ["1px", "0px", "0px", "0px"] },
    } as const;

    for (const [side, want] of Object.entries(expected)) {
      const id = `sheet-side-${side}`;
      const trigger = page.locator(`#${id}-trigger-button`);
      await trigger.click();
      await expect(page.locator(`#${id}-content`)).toBeVisible();
      await settled(page);
      const e = await edges(page, id);
      expect(e.side, side).toBe(want.side);
      expect(e.borders, side).toEqual(want.borders);
      expect(e.radius, side).toBe("0px");
      // bg-black/50
      expect(e.backdrop, side).toMatch(
        /^(rgba\(0, 0, 0, 0\.5\)|oklab\(0 0 0 \/ 0\.5\)|color\(srgb 0 0 0 \/ 0\.5\))$/
      );
      if (want.side === "left" || want.side === "right") {
        // w-3/4, at most sm:max-w-sm (24rem), full height.
        expect(e.width, side).toBeCloseTo(
          Math.min(viewport.width * 0.75, 384),
          0
        );
        expect(e.top, side).toBeCloseTo(0, 0);
        expect(e.bottom, side).toBeCloseTo(viewport.height, 0);
        if (want.side === "left") expect(e.left, side).toBeCloseTo(0, 0);
        else expect(e.right, side).toBeCloseTo(viewport.width, 0);
      } else {
        expect(e.width, side).toBeCloseTo(viewport.width, 0);
        expect(e.left, side).toBeCloseTo(0, 0);
        if (want.side === "top") expect(e.top, side).toBeCloseTo(0, 0);
        else expect(e.bottom, side).toBeCloseTo(viewport.height, 0);
      }
      await page.keyboard.press("Escape");
      await expect(page.locator(`#${id}-content`)).toBeHidden();
      await expect(trigger).toBeFocused();
    }
  });

  test("start and end follow a right-to-left page", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sheet", "sides");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl")
    );
    const viewport = page.viewportSize()!;

    await page.locator("#sheet-side-start-trigger-button").click();
    await settled(page);
    let e = await edges(page, "sheet-side-start");
    expect(e.side).toBe("right");
    expect(e.right).toBeCloseTo(viewport.width, 0);
    expect(e.borders).toEqual(["0px", "0px", "0px", "1px"]);
    // The close button sits at the inline end: the left, in this page.
    const close = (await page
      .locator("#sheet-side-start-close-x-button")
      .boundingBox())!;
    expect(close.x - e.left).toBeLessThan(40);
    await page.keyboard.press("Escape");
    await expect(page.locator("#sheet-side-start-content")).toBeHidden();

    await page.locator("#sheet-side-end-trigger-button").click();
    await settled(page);
    e = await edges(page, "sheet-side-end");
    expect(e.side).toBe("left");
    expect(e.left).toBeCloseTo(0, 0);
    expect(e.borders).toEqual(["0px", "1px", "0px", "0px"]);
  });
});

test.describe("server state", () => {
  test("the server opens and closes it with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("sheet", "server_open");
    const content = page.locator("#sheet-server-content");
    const state = page.locator("#sheet-server-state");

    let before = await pushCount(page);
    await page.locator("#sheet-server-open").click();
    await expect(content).toBeVisible();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the sheet open.");

    before = await pushCount(page);
    await page.locator("#sheet-server-close").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the sheet closed.");
    await expect(page.locator("#sheet-server-closes")).toHaveText(
      "Closed by the person: 0"
    );
  });

  test("a person's close reaches the server as open: false", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sheet", "server_open");
    const content = page.locator("#sheet-server-content");
    const state = page.locator("#sheet-server-state");
    const closes = page.locator("#sheet-server-closes");
    const trigger = page.locator("#sheet-server-trigger-button");

    await trigger.click();
    await expect(content).toBeVisible();
    await expect(state).toHaveText("The server sees the sheet open.");

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(state).toHaveText("The server sees the sheet closed.");
    await expect(closes).toHaveText("Closed by the person: 1");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await page.mouse.click(10, 10);
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 2");

    await trigger.click();
    await expect(content).toBeVisible();
    await page.locator("#sheet-server-close-x-button").click();
    await expect(content).toBeHidden();
    await expect(closes).toHaveText("Closed by the person: 3");
    await expect(state).toHaveText("The server sees the sheet closed.");
  });

  test("MojaUI.JS opens and closes it in the browser only", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("sheet", "server_open");
    const content = page.locator("#sheet-server-content");

    const before = await pushCount(page);
    await page.locator("#sheet-server-open-client").click();
    await expect(content).toBeVisible();
    await page.locator("#sheet-server-close-client").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(before);
    await expect(page.locator("#sheet-server-state")).toHaveText(
      "The server sees the sheet closed."
    );
  });

  test("open across server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("sheet", "server_open");
    const content = page.locator("#sheet-server-content");
    const description = page.locator("#sheet-server-description");
    const trigger = page.locator("#sheet-server-trigger-button");

    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    const open = await snapshot(page, "sheet-server");
    expect(open["sheet-server-content"]["role"]).toBe("dialog");
    expect(open["sheet-server-trigger-button"]["aria-controls"]).toBe(
      "sheet-server-content"
    );
    // The server-rendered viewport is still the content's parent.
    expect(await content.evaluate((el) => el.parentElement!.id)).toBe(
      "sheet-server-viewport"
    );
    const firstTick = await description.textContent();

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await description.textContent()).not.toBe(firstTick);
    expect(await snapshot(page, "sheet-server")).toEqual(open);
    const box = (await content.boundingBox())!;
    expect(box.width).toBeGreaterThan(300);

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect
      .poll(
        async () =>
          "inert" in
          (
            await snapshot(page, "sheet-server")
          )["sheet-server-content"]
      )
      .toBe(false);
    const closed = await snapshot(page, "sheet-server");
    expect(closed["sheet-server-trigger-button"]["aria-haspopup"]).toBe(
      "dialog"
    );
    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, "sheet-server")).toEqual(closed);

    await reconnect(page);
    await expect.poll(() => snapshot(page, "sheet-server")).toEqual(closed);
    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "sheet-server")).toEqual(open);
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();

    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator("#sheet-server")).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/sheet\/server_open/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await trigger.click();
    await expect(content).toBeVisible();
    await settled(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, "sheet-server")).toEqual(open);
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
    await gotoExample("sheet", "form");
    await page.locator("#sheet-form-trigger-button").click();
    const name = page.locator("#sheet-form-name");
    await expect(name).toBeFocused();

    await name.pressSequentially("a");
    await expect(page.locator("#sheet-form-name-error")).toHaveText(
      "Name must be at least 2 characters."
    );
    await expect(name).toHaveAttribute("aria-invalid", "true");

    await name.pressSequentially("mani");
    await expect(page.locator("#sheet-form-name-error")).toHaveCount(0);

    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowLeft");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(name).toBeFocused();
    expect(
      await name.evaluate((el: HTMLInputElement) => el.selectionStart)
    ).toBe(3);
    await page.keyboard.type("X");
    await expect(name).toHaveValue("amaXni");
    await expect(page.locator("#sheet-form-content")).toBeVisible();

    await page.locator("#sheet-form-email").fill("a@example.com");
    await page.getByRole("button", { name: "Send invite" }).click();
    await expect(page.locator("#sheet-form-content")).toBeHidden();
    await expect(page.locator("#sheet-form-saved")).toHaveText(
      "Invited amaXni."
    );
  });

  test("long content scrolls inside the sheet, which fills the height", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sheet", "scroll");
    await page.locator("#sheet-scroll-trigger-button").click();
    const content = page.locator("#sheet-scroll-content");
    await expect(content).toBeVisible();
    await settled(page);
    const box = (await content.boundingBox())!;
    const viewport = page.viewportSize()!;
    expect(box.y).toBeCloseTo(0, 0);
    expect(box.height).toBeCloseTo(viewport.height, 0);
    const body = page.locator("#sheet-scroll-body");
    expect(await body.evaluate((el) => el.scrollHeight > el.clientHeight)).toBe(
      true
    );
    // The footer stays in view.
    const accept = (await page
      .locator("#sheet-scroll-accept > button")
      .boundingBox())!;
    expect(accept.y + accept.height).toBeLessThanOrEqual(viewport.height);
    await page.locator("#sheet-scroll-accept > button").click();
    await expect(content).toBeHidden();
  });
});

test.describe("text", () => {
  test("the close button is named in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sheet", "basic", { locale: "sw" });
    await page.locator("#sheet-basic-trigger-button").click();
    await expect(
      page.locator("#sheet-basic-close-x-button")
    ).toHaveAccessibleName("Funga");
    await expect(
      page.getByRole("dialog", { name: "Hariri wasifu" })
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
        test.slow();
        await gotoExample("sheet", example, { theme });
        await axeCheck(page);
        await page.locator('[id$="-trigger-button"]').first().click();
        await expect(page.locator('[role="dialog"]')).toBeVisible();
        await settled(page);
        await axeCheck(page);
      });
    }
  }
});
