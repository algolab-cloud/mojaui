// The option `hover`: what the browser decides, for every component that has it. The
// pointer and the keyboard move the same thing, nothing beside it moves, and nothing
// moves on a touch screen, with `--motion: 0` or under reduced motion.
import { test, expect, staticPath } from "../fixtures/moja";
import type { Locator, Page } from "@playwright/test";

// The example, what takes the pointer, what moves, and what takes the focus.
const MOVES = {
  "card lift": { at: "#card-lift", moves: "#card-lift", focus: "#card-lift a" },
  "item lift": { at: 'a[href="#lift"]', moves: 'a[href="#lift"]' },
  "item nudge": {
    at: 'a[href="#nudge"]',
    moves: 'a[href="#nudge"] [data-slot="item-actions"] svg',
  },
  "item tilt": {
    at: 'a[href="#nudge"]',
    moves: 'a[href="#nudge"] [data-slot="icon-tile"] svg',
  },
  "button nudge": {
    at: '[data-hover="nudge"]',
    moves: '[data-hover="nudge"] svg',
  },
  "button nudge-back": {
    at: '[data-hover="nudge-back"]',
    moves: '[data-hover="nudge-back"] svg',
  },
  "badge grow": { at: 'a[href="#late"]', moves: 'a[href="#late"]' },
  "avatar spread": {
    at: '[data-slot="avatar-group"]',
    moves: '[data-slot="avatar-group"] > :nth-child(3)',
    focus: null,
  },
  "avatar grow": {
    at: '[data-slot="avatar"][data-hover="grow"]',
    moves: '[data-slot="avatar"][data-hover="grow"]',
    focus: null,
  },
  "icon_tile grow": {
    at: '[data-slot="icon-tile"][data-hover="grow"]',
    moves: '[data-slot="icon-tile"][data-hover="grow"]',
    focus: null,
  },
  "icon_tile tilt": {
    at: '[data-slot="card"]',
    moves: '[data-slot="card"] svg',
    focus: null,
  },
  "empty spread": {
    at: '[data-slot="empty"]',
    moves: '[data-slot="empty-icon"] > :nth-child(2)',
    focus: "button",
  },
  "stat grow": {
    at: '[data-slot="stat"]',
    moves: ":has(> [data-stat-value]) >> nth=0",
    focus: null,
  },
} as Record<string, { at: string; moves: string; focus?: string | null }>;

const root = "#example-root ";
const first = (page: Page, css: string) => page.locator(root + css).first();
const boxOf = (el: Locator) =>
  el.evaluate((node) => {
    const { x, y, width, height } = node.getBoundingClientRect();
    return [x, y, width, height].map((n) => Math.round(n * 100) / 100);
  });
/** The box, once it has stood still for a while. */
async function still(el: Locator) {
  let last = await boxOf(el);
  for (let same = 0; same < 4;) {
    await el.page().waitForTimeout(60);
    const now = await boxOf(el);
    same = JSON.stringify(now) === JSON.stringify(last) ? same + 1 : 0;
    last = now;
  }
  return last;
}
const away = (page: Page) => page.mouse.move(1, 1);

for (const [name, { at, moves, focus }] of Object.entries(MOVES)) {
  const component = name.split(" ")[0];

  test.describe(name, () => {
    test("moves under the pointer and goes back", async ({
      page,
      gotoExample,
    }) => {
      await page.emulateMedia({ reducedMotion: "no-preference" });
      await gotoExample(component, "hover");
      const part = first(page, moves);
      await away(page);
      const rest = await still(part);
      await first(page, at).hover();
      expect(await still(part)).not.toEqual(rest);
      await away(page);
      expect(await still(part)).toEqual(rest);
    });

    if (focus !== null)
      test("the keyboard focus does the same", async ({
        page,
        gotoExample,
      }) => {
        await page.emulateMedia({ reducedMotion: "no-preference" });
        await gotoExample(component, "hover");
        const part = first(page, moves);
        await away(page);
        const rest = await still(part);
        await first(page, at).hover();
        const moved = await still(part);
        await away(page);
        await still(part);
        // a key first, so that the focus is one of the keyboard
        await page.keyboard.press("Shift");
        await first(page, focus ?? at).focus();
        expect(moved).not.toEqual(rest);
        expect(await still(part)).toEqual(moved);
      });

    test("stands still under reduced motion and with --motion: 0", async ({
      page,
      gotoExample,
    }) => {
      await page.emulateMedia({ reducedMotion: "reduce" });
      await gotoExample(component, "hover");
      const part = first(page, moves);
      await away(page);
      const rest = await still(part);
      await first(page, at).hover();
      expect(await still(part)).toEqual(rest);

      await page.emulateMedia({ reducedMotion: "no-preference" });
      await page.addStyleTag({ content: "html:root{--motion:0}" });
      expect(await still(part)).toEqual(rest);
    });
  });
}

test("nothing beside the one that moves is moved", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  for (const [component, at, beside] of [
    ["card", "#card-lift", "#card-light"],
    ["item", 'a[href="#lift"]', 'a[href="#nudge"]'],
    ["badge", 'a[href="#late"]', 'a[href="#paid"]'],
    ["button", '[data-hover="nudge-back"]', '[data-hover="nudge"]'],
    [
      "avatar",
      '[data-slot="avatar-group"]',
      '[data-slot="avatar"][data-hover="grow"]',
    ],
    ["empty", '[data-slot="empty"]', '[data-slot="empty-title"]'],
  ]) {
    await gotoExample(component, "hover");
    const next = first(page, beside);
    await away(page);
    const rest = await still(next);
    await first(page, at).hover();
    await page.waitForTimeout(350);
    expect(await boxOf(next), component).toEqual(rest);
  }
});

test("a card keeps still for a pointer on its lower edge", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("card", "hover");
  const card = first(page, "#card-lift");
  await away(page);
  const [x, y, , height] = await still(card);
  await page.mouse.move(x + 40, y + height - 1.5);
  await page.waitForTimeout(400);
  // The browser asks what is under the pointer when it moves, so it goes along the edge.
  // Without the strip the card falls and rises again under it.
  const tops: number[] = [];
  for (let step = 0; step < 25; step++) {
    await page.mouse.move(x + 41 + step, y + height - 1.5);
    await page.waitForTimeout(30);
    tops.push((await boxOf(card))[1]);
  }
  expect([...new Set(tops)]).toEqual([y - 4]);
});

test("an arrow and a group turn round in right-to-left text", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  for (const [component, at, moves] of [
    ["button", '[data-hover="nudge"]', '[data-hover="nudge"] svg'],
    [
      "avatar",
      '[data-slot="avatar-group"]',
      '[data-slot="avatar-group"] > :nth-child(3)',
    ],
  ]) {
    for (const dir of ["ltr", "rtl"]) {
      await gotoExample(component, "hover");
      await page.evaluate((to) => (document.documentElement.dir = to), dir);
      const part = first(page, moves);
      await away(page);
      const [rest] = await still(part);
      await first(page, at).hover();
      const [now] = await still(part);
      expect(Math.sign(now - rest), `${component} ${dir}`).toBe(
        dir === "rtl" ? -1 : 1,
      );
    }
  }
});

test("the light follows the pointer and the focus, and goes", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("card", "hover");
  const card = first(page, "#card-light");
  const light = () =>
    card.evaluate((el) => {
      const style = getComputedStyle(el, "::before");
      return [
        style.opacity,
        el.style.getPropertyValue("--light-x"),
        el.style.getPropertyValue("--light-y"),
      ];
    });
  await away(page);
  expect((await light())[0]).toBe("0");
  const rest = await still(card);
  await page.mouse.move(rest[0] + 60, rest[1] + 30);
  await expect.poll(light).toEqual(["1", "60px", "30px"]);
  await page.mouse.move(rest[0] + 90, rest[1] + 20);
  await expect.poll(light).toEqual(["1", "90px", "20px"]);
  expect(await boxOf(card)).toEqual(rest);
  await away(page);
  await expect.poll(async () => (await light())[0]).toBe("0");

  await page.keyboard.press("Shift");
  await card.locator("a").focus();
  await expect.poll(async () => (await light())[0]).toBe("1");
});

test("the other bars step back, and their words do not", async ({
  page,
  gotoExample,
}) => {
  for (const [component, row, bar] of [
    ["bar_list", "bar-list-item", "bar-list-fill"],
    ["time_chart", "time-chart-col", "time-chart-segment"],
  ]) {
    await gotoExample(component, "hover");
    const rows = page.locator(`${root}[data-slot="${row}"]`);
    const opacity = (n: number) =>
      rows
        .nth(n)
        .locator(`[data-slot="${bar}"]`)
        .first()
        .evaluate((el) => getComputedStyle(el).opacity);
    await away(page);
    await expect.poll(() => opacity(0)).toBe("1");
    await rows.nth(1).hover();
    await expect.poll(() => opacity(0)).toBe("0.35");
    expect(await opacity(1)).toBe("1");
    expect(
      await rows.nth(0).evaluate((el) => getComputedStyle(el).opacity),
    ).toBe("1");
    await away(page);
    await expect.poll(() => opacity(0)).toBe("1");
  }
});

test("a link in a navigation panel goes up, or moves its arrow", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("navigation_menu", "hover");
  await page.locator("#nav-hover-trigger-orders-button").press("Enter");
  for (const [at, moves] of [
    ['a[href="#lift"]', 'a[href="#lift"]'],
    ['a[href="#nudge"]', 'a[href="#nudge"] svg'],
  ]) {
    const part = page.locator(moves).first();
    await expect(part).toBeVisible();
    const rest = await still(part);
    await page.locator(at).first().hover();
    expect(await still(part)).not.toEqual(rest);
  }
});

test("a small picture of a carousel grows", async ({ page, gotoExample }) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("carousel", "thumbnails");
  const picture = page.locator('[data-slot="carousel-thumbnail"]').nth(2);
  await away(page);
  const rest = await still(picture);
  await picture.hover();
  expect((await still(picture))[2]).toBeGreaterThan(rest[2]);
});

test("a touch moves nothing", async ({ browser, browserName, baseURL }) => {
  test.skip(browserName === "firefox", "Firefox has no touch emulation here");
  const context = await browser.newContext({
    baseURL,
    hasTouch: true,
    isMobile: true,
    viewport: { width: 390, height: 800 },
    reducedMotion: "no-preference",
  });
  const page = await context.newPage();
  await page.goto(staticPath("/examples/card/hover"));
  const card = page.locator("#card-lift");
  await expect(card).toBeVisible();
  expect(await page.evaluate(() => matchMedia("(hover: hover)").matches)).toBe(
    false,
  );
  const rest = await still(card);
  const box = (await card.boundingBox())!;
  await page.touchscreen.tap(box.x + 20, box.y + box.height - 8);
  expect(await still(card)).toEqual(rest);
  await context.close();
});

test("no example has a serious or critical finding, also while it is raised", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  test.setTimeout(180_000);
  await forEachTheme(async (theme) => {
    for (const component of [
      "avatar",
      "badge",
      "bar_list",
      "button",
      "card",
      "empty",
      "icon_tile",
      "item",
      "navigation_menu",
      "stat",
      "time_chart",
    ]) {
      await gotoExample(component, "hover", { theme });
      if (component === "navigation_menu")
        await page.locator("#nav-hover-trigger-orders-button").press("Enter");
      await page.locator(`${root}[data-hover]`).last().hover();
      await axeCheck(page);
    }
  });
});
