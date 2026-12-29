// Hover card (class C, strategy ignore): opens on hover and on keyboard focus
// after its delay, stays while the pointer crosses onto it, Escape closes it
// and keeps focus on the link, the server's open state with no echo, open
// across server ticks and a reconnect, placement, axe in both themes.
import type { Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["basic", "delays", "sizes"] as const;

// Safari does not Tab to links unless "Press Tab to highlight each item" is
// on, so on WebKit (macOS) the same move is Option+Tab. Elsewhere it is Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const card = (page: Page, id: string) =>
  page.locator(`ui-hover-card#${id} ui-hover-card-content`);
const link = (page: Page, id: string) => page.locator(`#${id}-link`);

// UI SDK defines its elements once the LiveView has joined; wait for it.
async function ready(page: Page, id: string) {
  // UI SDK marks the link the trigger binds.
  await expect(link(page, id)).toHaveAttribute(
    "data-slot",
    "hover-card-trigger",
  );
}

// Runs a button's phx-click (a push to the server) without a press or focus.
async function serverPush(page: Page, selector: string) {
  await page.evaluate((selector) => {
    const el = document.querySelector(selector)!;
    const event = el.getAttribute("phx-click");
    (window as any).liveSocket.execJS(
      el,
      JSON.stringify([["push", { event }]]),
    );
  }, selector);
}

async function settled(page: Page, id: string) {
  await expect
    .poll(() =>
      card(page, id).evaluate((c) => {
        if (c.hasAttribute("data-starting-style")) return false;
        const style = getComputedStyle(c);
        return (
          style.opacity === "1" &&
          (style.scale === "none" || style.scale === "1")
        );
      }),
    )
    .toBe(true);
}

// The attributes UI SDK owns on the parts.
async function snapshot(page: Page, id: string) {
  return page.evaluate((id) => {
    const root = document.querySelector(`ui-hover-card#${id}`)!;
    const owned = (name: string) =>
      name === "role" ||
      name === "hidden" ||
      name === "popover" ||
      name.startsWith("aria-") ||
      (name.startsWith("data-") && !name.startsWith("data-moja"));
    const pick = (el: Element | null) =>
      el
        ? Object.fromEntries(
            [...el.attributes]
              .filter((a) => owned(a.name))
              .map((a) => [a.name, a.value]),
          )
        : null;
    return {
      trigger: pick(root.querySelector("ui-hover-card-trigger")),
      link: pick(root.querySelector("a")),
      content: pick(root.querySelector("ui-hover-card-content")),
    };
  }, id);
}

test.describe("pointer and keyboard", () => {
  test("hover opens it after the delay, leaving closes it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("hover_card", "basic");
    await ready(page, "hover-card-basic");
    const content = card(page, "hover-card-basic");
    await expect(content).toBeHidden();

    await link(page, "hover-card-basic").hover();
    // The default delay is 700 ms: still closed shortly after.
    await page.waitForTimeout(250);
    await expect(content).toBeHidden();
    await expect(content).toBeVisible();
    await expect(content).toContainText("Joined December 2021");
    // Hovering leaves focus where it was.
    await expect(link(page, "hover-card-basic")).not.toBeFocused();

    await page.mouse.move(5, 600);
    await expect(content).toBeHidden();
  });

  test("moving the pointer onto the card keeps it open", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("hover_card", "delays");
    await ready(page, "hover-card-instant");
    const content = card(page, "hover-card-instant");
    await link(page, "hover-card-instant").hover();
    await expect(content).toBeVisible();
    await settled(page, "hover-card-instant");
    const b = (await content.boundingBox())!;
    await page.mouse.move(b.x + b.width / 2, b.y + b.height / 2, {
      steps: 8,
    });
    await page.waitForTimeout(400);
    await expect(content).toBeVisible();
    await page.mouse.move(5, 600, { steps: 4 });
    await expect(content).toBeHidden();
  });

  test("keyboard focus opens it, Escape closes it and focus stays", async ({
    browserName,
    page,
    gotoExample,
  }) => {
    await gotoExample("hover_card", "basic");
    await ready(page, "hover-card-basic");
    const content = card(page, "hover-card-basic");
    const a = link(page, "hover-card-basic");

    await page.keyboard.press(tabKey(browserName));
    await expect(a).toBeFocused();
    await expect(content).toBeVisible();

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(a).toBeFocused();
  });

  test("delays: no delay opens at once, a long one waits", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("hover_card", "delays");
    await ready(page, "hover-card-slow");

    await link(page, "hover-card-instant").hover();
    await expect(card(page, "hover-card-instant")).toBeVisible({
      timeout: 300,
    });
    await page.mouse.move(5, 600);
    await expect(card(page, "hover-card-instant")).toBeHidden();

    await link(page, "hover-card-slow").hover();
    await page.waitForTimeout(800);
    await expect(card(page, "hover-card-slow")).toBeHidden();
    await expect(card(page, "hover-card-slow")).toBeVisible();
    await expect(card(page, "hover-card-slow")).toContainText("1200");
  });

  test("the link stays a link", async ({ page, gotoExample }) => {
    await gotoExample("hover_card", "basic");
    await ready(page, "hover-card-basic");
    await link(page, "hover-card-basic").click();
    await expect(page).toHaveURL(/#amani$/);
  });
});

test.describe("server state", () => {
  test("the server opens and closes it with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("hover_card", "delays");
    await ready(page, "hover-card-server");
    const content = card(page, "hover-card-server");
    const state = page.locator("#hover-card-server-state");

    let before = await pushCount(page);
    await page.locator("#hover-card-server-open").click();
    await expect(content).toBeVisible();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the card open.");

    // Any press or focus outside a hover card closes it as the person's own
    // act (UI SDK's outside-press and focus-out), so the server's close is
    // sent without touching the page.
    before = await pushCount(page);
    await serverPush(page, "#hover-card-server-close");
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(state).toHaveText("The server sees the card closed.");
  });

  test("a person's open and close reach the server", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("hover_card", "delays");
    await ready(page, "hover-card-server");
    const content = card(page, "hover-card-server");
    const state = page.locator("#hover-card-server-state");

    await link(page, "hover-card-server").hover();
    await expect(content).toBeVisible();
    await expect(state).toHaveText("The server sees the card open.");
    await page.mouse.move(5, 600);
    await expect(content).toBeHidden();
    await expect(state).toHaveText("The server sees the card closed.");
  });

  test("open across server ticks and a reconnect", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("hover_card", "delays");
    await ready(page, "hover-card-server");
    const content = card(page, "hover-card-server");

    await page.locator("#hover-card-server-open").click();
    await expect(content).toBeVisible();
    await settled(page, "hover-card-server");
    const open = await snapshot(page, "hover-card-server");
    expect(open.link!["data-open"]).toBe("");

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    expect(await snapshot(page, "hover-card-server")).toEqual(open);

    // A reconnect mounts the example again, closed; the card follows the
    // server, which can open it again.
    await reconnect(page);
    await expect(content).toBeHidden();
    await expect(page.locator("#hover-card-server-state")).toHaveText(
      "The server sees the card closed.",
    );
    await page.locator("#hover-card-server-open").click();
    await expect(content).toBeVisible();
    await settled(page, "hover-card-server");
    await serverTickWhileOpen(page, { ticks: 1 });
    expect(await snapshot(page, "hover-card-server")).toEqual(open);

    await serverPush(page, "#hover-card-server-close");
    await expect(content).toBeHidden();
  });
});

test.describe("placement", () => {
  test("under the link, start edges lined up, 4 px away, w-64 by default", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("hover_card", "delays");
    await ready(page, "hover-card-instant");
    const content = card(page, "hover-card-instant");
    const a = link(page, "hover-card-instant");
    await a.hover();
    await settled(page, "hover-card-instant");
    await expectAligned(content, a, { side: "bottom", offset: 4 });
    const style = await content.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        width: el.getBoundingClientRect().width,
        radius: s.borderTopLeftRadius,
        padding: s.paddingTop,
      };
    });
    expect(style).toEqual({ width: 256, radius: corners.md, padding: "16px" });
  });
});

test.describe("text", () => {
  test("the card reads in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("hover_card", "basic", { locale: "sw" });
    await ready(page, "hover-card-basic");
    await link(page, "hover-card-basic").hover();
    await expect(card(page, "hover-card-basic")).toContainText(
      "Alijiunga Desemba 2021",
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
        await gotoExample("hover_card", example, { theme });
        const id = {
          basic: "hover-card-basic",
          delays: "hover-card-instant",
          sizes: "hover-card-size-sm",
        }[example];
        await ready(page, id);
        await axeCheck(page);
        await link(page, id).hover();
        await expect(card(page, id)).toBeVisible();
        await settled(page, id);
        await axeCheck(page);
      });
    }
  }
});

test("the sizes are 13, 16 and 20rem wide", async ({ page, gotoExample }) => {
  await gotoExample("hover_card", "sizes");
  for (const [name, width] of [
    ["Small", 208],
    ["Medium", 256],
    ["Large", 320],
  ] as const) {
    await page.getByRole("link", { name }).hover();
    const card = page.locator("ui-hover-card-content:visible");
    await expect(card).toHaveCount(1);
    await expect
      .poll(async () => Math.round((await card.boundingBox())!.width))
      .toBe(width);
    await page.keyboard.press("Escape");
    await expect(card).toHaveCount(0);
  }
});
