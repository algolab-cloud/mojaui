// Toggle group (class C, strategy ignore): the toolbar keys of UI SDK's group
// (one tab stop, arrows move focus without pressing, Enter and Space press),
// single and multiple values, the server's value with no echo, one push per
// press, pressed state and ARIA across ticks, a reconnect and live
// navigation, disabled items, icon-only names, shadcn's joined shape, axe in
// both themes.
import { test, expect, type Page, corners } from "../fixtures/moja";

const EXAMPLES = [
  "single",
  "multiple",
  "outline",
  "icons",
  "disabled",
] as const;

const item = (page: Page, group: string, value: string) =>
  page.locator(`#${group} ui-toggle[value="${value}"] > button`);

async function pressed(page: Page, group: string) {
  return page.evaluate(
    (group) =>
      [
        ...document.querySelectorAll(
          `#${group} ui-toggle > button[aria-pressed="true"]`,
        ),
      ].map((b) => b.parentElement!.getAttribute("value")),
    group,
  );
}

// The attributes UI SDK owns on the group and its buttons.
async function snapshot(page: Page, group: string) {
  return page.evaluate((group) => {
    const owned = (name: string) =>
      name === "role" ||
      name === "tabindex" ||
      name.startsWith("aria-") ||
      (name.startsWith("data-") &&
        !name.startsWith("data-phx") &&
        !name.startsWith("data-moja"));
    const pick = (el: Element) =>
      Object.fromEntries(
        [...el.attributes]
          .filter((a) => owned(a.name))
          .map((a) => [a.name, a.value]),
      );
    const root = document.getElementById(group)!;
    const out: Record<string, Record<string, string>> = { group: pick(root) };
    for (const b of root.querySelectorAll("ui-toggle > button"))
      out[b.parentElement!.getAttribute("value")!] = pick(b);
    return out;
  }, group);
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

test.describe("keyboard", () => {
  test("one tab stop, arrows move focus without pressing, Enter and Space press", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle_group", "multiple");
    const g = "toggle-group-multiple";
    await expect(page.locator(`#${g}`)).toHaveAttribute("role", "group");
    await expect(
      page.getByRole("group", { name: "Text formatting" }),
    ).toBeVisible();
    await expect.poll(() => pressed(page, g)).toEqual(["bold"]);

    // Tab enters on the pressed button; it is the only tab stop.
    await expect(item(page, g, "italic")).toHaveAttribute("tabindex", "-1");
    await expect(item(page, g, "bold")).toHaveAttribute("tabindex", "0");
    // From the top of the page, under load the first Tab can land before
    // the page has settled its focus start point, so retry the pair.
    await expect(async () => {
      await page.locator("body").click({ position: { x: 1, y: 1 } });
      await page.keyboard.press("Tab");
      await expect(item(page, g, "bold")).toBeFocused({ timeout: 1000 });
    }).toPass();

    await page.keyboard.press("ArrowRight");
    await expect(item(page, g, "italic")).toBeFocused();
    await expect.poll(() => pressed(page, g)).toEqual(["bold"]);
    await page.keyboard.press("Space");
    await expect.poll(() => pressed(page, g)).toEqual(["bold", "italic"]);

    await page.keyboard.press("End");
    await expect(item(page, g, "underline")).toBeFocused();
    await page.keyboard.press("Enter");
    await expect
      .poll(() => pressed(page, g))
      .toEqual(["bold", "italic", "underline"]);

    // Wraps; Home; a second press releases.
    await page.keyboard.press("ArrowRight");
    await expect(item(page, g, "bold")).toBeFocused();
    await page.keyboard.press("ArrowLeft");
    await expect(item(page, g, "underline")).toBeFocused();
    await page.keyboard.press("Home");
    await expect(item(page, g, "bold")).toBeFocused();
    await page.keyboard.press("Space");
    await expect.poll(() => pressed(page, g)).toEqual(["italic", "underline"]);
    await expect(page.locator("#toggle-group-multiple-value")).toHaveText(
      "italic, underline",
    );

    // Tab leaves the group.
    await page.keyboard.press("Tab");
    const inside = await page.evaluate(
      (g) => document.getElementById(g)!.contains(document.activeElement),
      g,
    );
    expect(inside).toBe(false);
  });

  test("single: one pressed at a time, a second press releases it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle_group", "single");
    const g = "toggle-group-single";
    const value = page.locator("#toggle-group-single-value");
    await expect.poll(() => pressed(page, g)).toEqual(["week"]);

    await item(page, g, "day").click();
    await expect.poll(() => pressed(page, g)).toEqual(["day"]);
    await expect(value).toHaveText("day");

    await item(page, g, "day").click();
    await expect.poll(() => pressed(page, g)).toEqual([]);
    await expect(value).toHaveText("");

    await item(page, g, "month").focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => pressed(page, g)).toEqual(["month"]);
    await expect(value).toHaveText("month");
  });
});

test.describe("server state", () => {
  test("the server sets the value with no event sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("toggle_group", "single");
    const g = "toggle-group-single";

    let before = await pushCount(page);
    await page.locator("#toggle-group-single-set-month").click();
    await expect(item(page, g, "month")).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    await expect.poll(() => pressed(page, g)).toEqual(["month"]);
    await page.waitForTimeout(300);
    // One push: the button's own click. No valuechange echo.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#toggle-group-single-changes")).toHaveText("0");

    before = await pushCount(page);
    await page.locator("#toggle-group-single-clear").click();
    await expect.poll(() => pressed(page, g)).toEqual([]);
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#toggle-group-single-changes")).toHaveText("0");
  });

  test("a press reaches the server once, as a string", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("toggle_group", "single");
    const g = "toggle-group-single";

    // One push per press: the group's valuechange, not the toggle's
    // pressedchange as well.
    const before = await pushCount(page);
    await item(page, g, "day").click();
    await expect(page.locator("#toggle-group-single-value")).toHaveText("day");
    await page.waitForTimeout(300);
    expect((await pushCount(page)) - before).toBe(1);
    await expect(page.locator("#toggle-group-single-changes")).toHaveText("1");
  });

  test("pressed state and ARIA survive server ticks, a reconnect and live navigation", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("toggle_group", "single");
    const g = "toggle-group-single";

    await item(page, g, "day").click();
    await expect(page.locator("#toggle-group-single-value")).toHaveText("day");
    const chosen = await snapshot(page, g);
    expect(chosen.group["role"]).toBe("group");
    expect(chosen.day["aria-pressed"]).toBe("true");
    expect(chosen.day["data-pressed"]).toBe("");

    await serverTickWhileOpen(page, { ticks: 2 });
    expect(await snapshot(page, g)).toEqual(chosen);

    // A reconnect mounts the LiveView again; the element keeps its value.
    await reconnect(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await expect.poll(() => snapshot(page, g)).toEqual(chosen);

    // Live navigation away and back: a fresh mount, the server's value.
    await liveNavigate(page, "/examples/icon/basic");
    await expect(page).toHaveURL(/\/examples\/icon\/basic/);
    await expect(page.locator(`#${g}`)).toHaveCount(0);
    await page.goBack();
    await expect(page).toHaveURL(/\/examples\/toggle_group\/single/);
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await expect.poll(() => pressed(page, g)).toEqual(["week"]);
    const fresh = await snapshot(page, g);
    expect(fresh.week["aria-pressed"]).toBe("true");
    await serverTickWhileOpen(page, { ticks: 1 });
    expect(await snapshot(page, g)).toEqual(fresh);
    await item(page, g, "month").click();
    await expect(page.locator("#toggle-group-single-value")).toHaveText(
      "month",
    );
  });
});

test.describe("disabled", () => {
  test("a disabled item is reached with the arrows but not pressed; a disabled group presses nothing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle_group", "disabled");
    const g = "toggle-group-disabled-item";
    await item(page, g, "bold").focus();
    await page.keyboard.press("ArrowRight");
    await expect(item(page, g, "italic")).toBeFocused();
    await expect(item(page, g, "italic")).toHaveAttribute(
      "aria-disabled",
      "true",
    );
    await page.keyboard.press("Space");
    await expect.poll(() => pressed(page, g)).toEqual(["bold"]);

    const all = "toggle-group-disabled-all";
    await item(page, all, "day").click({ force: true });
    await expect.poll(() => pressed(page, all)).toEqual(["week"]);
    await expect(item(page, all, "day")).toHaveAttribute(
      "aria-disabled",
      "true",
    );
    const opacity = await item(page, all, "day").evaluate(
      (el) => getComputedStyle(el).opacity,
    );
    expect(opacity).toBe("0.5");
  });
});

test.describe("icons and text", () => {
  test("icon-only buttons are named by label; the icon is hidden", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle_group", "icons");
    await expect(
      page.getByRole("button", { name: "Sort ascending" }),
    ).toHaveAttribute("aria-pressed", "true");
    await expect(
      page.getByRole("button", { name: "Sort descending" }),
    ).toHaveAttribute("aria-pressed", "false");
    await expect(
      page.locator("#toggle-group-sort ui-toggle-icon svg").first(),
    ).toHaveAttribute("aria-hidden", "true");
    await expect(page.getByRole("button", { name: "Visible" })).toBeVisible();
  });

  test("in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("toggle_group", "icons", { locale: "sw" });
    await expect(
      page.getByRole("group", { name: "Mpangilio wa kupanga" }),
    ).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Panga kwa kupanda" }),
    ).toHaveAttribute("aria-pressed", "true");
  });
});

test.describe("shape", () => {
  test("shadcn's joined row: h-9, rounded outer corners, one border between items", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle_group", "outline");
    const g = "toggle-group-outline-default";
    const first = item(page, g, "left");
    const middle = item(page, g, "center");
    const last = item(page, g, "right");
    const [a, b, c] = await Promise.all(
      [first, middle, last].map((l) => l.boundingBox()),
    );
    expect(Math.round(a!.height)).toBe(36);
    // The items touch.
    expect(Math.abs(b!.x - (a!.x + a!.width))).toBeLessThanOrEqual(0.5);
    expect(Math.abs(c!.x - (b!.x + b!.width))).toBeLessThanOrEqual(0.5);
    const style = (l: typeof first) =>
      l.evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          ss: s.borderStartStartRadius,
          se: s.borderStartEndRadius,
          bs: s.borderInlineStartWidth,
          be: s.borderInlineEndWidth,
        };
      });
    expect(await style(first)).toEqual({
      ss: corners.md,
      se: "0px",
      bs: "1px",
      be: "1px",
    });
    expect(await style(middle)).toEqual({
      ss: "0px",
      se: "0px",
      bs: "0px",
      be: "1px",
    });
    expect(await style(last)).toEqual({
      ss: "0px",
      se: corners.md,
      bs: "0px",
      be: "1px",
    });

    const sm = await item(
      page,
      "toggle-group-outline-sm",
      "left",
    ).boundingBox();
    const lg = await item(
      page,
      "toggle-group-outline-lg",
      "left",
    ).boundingBox();
    expect(Math.round(sm!.height)).toBe(32);
    expect(Math.round(lg!.height)).toBe(40);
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
        await gotoExample("toggle_group", example, { theme });
        await expect(page.locator('[role="group"]').first()).toBeVisible();
        await axeCheck(page);
      });
    }
  }
});
