// Button group (class A): the buttons, input and text merge into one control.
// Bounding boxes touch, only the outer corners are round, horizontal and
// vertical, in left-to-right and right-to-left, with a dropdown menu among them;
// axe in both themes on every example.
import type { Locator, Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

// The outer corner, as a number.
const R = parseFloat(corners.md);

const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["basic", "with_input", "with_dropdown", "vertical", "nested"] as const;

/** Corner radii as [top-left, top-right, bottom-right, bottom-left], in px. */
async function radii(el: Locator): Promise<number[]> {
  return el.evaluate((node) => {
    const s = getComputedStyle(node);
    return [
      s.borderTopLeftRadius,
      s.borderTopRightRadius,
      s.borderBottomRightRadius,
      s.borderBottomLeftRadius,
    ].map((v) => parseFloat(v));
  });
}

async function box(el: Locator) {
  const b = await el.boundingBox();
  if (!b) throw new Error("not visible");
  return b;
}

/** The buttons (or the controls) that are the direct children of a group. */
const children = (page: Page, group: string) =>
  page.locator(`${group} > :is(button, input, [data-slot=button-group-text], [data-slot=dropdown-menu])`);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("button_group", example, { theme });
        await expect(page.locator("[role=group]").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("horizontal", () => {
  test("the buttons touch, and only the outer corners are round", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "basic");
    const group = page.locator("#group-basic");
    await expect(group).toHaveAttribute("role", "group");
    await expect(group).toHaveAttribute("aria-label", "Message actions");

    const buttons = group.locator("> button");
    await expect(buttons).toHaveCount(3);
    const boxes = [await box(buttons.nth(0)), await box(buttons.nth(1)), await box(buttons.nth(2))];

    // Each button starts where the one before it ends.
    for (let i = 0; i < 2; i++) {
      expect(boxes[i + 1].x).toBeCloseTo(boxes[i].x + boxes[i].width, 0);
      expect(boxes[i + 1].y).toBeCloseTo(boxes[i].y, 0);
      expect(boxes[i + 1].height).toBeCloseTo(boxes[i].height, 0);
    }
    for (const b of boxes) expect(b.height).toBeCloseTo(36, 0);

    expect(await radii(buttons.nth(0))).toEqual([R, 0, 0, R]);
    expect(await radii(buttons.nth(1))).toEqual([0, 0, 0, 0]);
    expect(await radii(buttons.nth(2))).toEqual([0, R, R, 0]);

    // One border between two buttons, not two.
    const borders = await buttons.evaluateAll((els) =>
      els.map((el) => {
        const s = getComputedStyle(el);
        return [s.borderInlineStartWidth, s.borderInlineEndWidth];
      }),
    );
    expect(borders).toEqual([
      ["1px", "1px"],
      ["0px", "1px"],
      ["0px", "1px"],
    ]);
  });

  test("a separator is a one-pixel line as tall as the buttons", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "basic");
    const group = page.locator("#group-separator");
    const separator = group.locator("[role=separator]");
    await expect(separator).toHaveAttribute("aria-orientation", "vertical");
    const [line, button] = [await box(separator), await box(group.locator("> button").first())];
    expect(line.width).toBeCloseTo(1, 0);
    expect(line.height).toBeCloseTo(button.height, 0);

    // The two buttons have no border of their own to merge: they sit either
    // side of the line.
    const buttons = group.locator("> button");
    const second = await box(buttons.nth(1));
    expect(second.x).toBeCloseTo(line.x + line.width, 0);
  });

  test("an input takes the free width and joins the button", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "with_input");
    const group = page.locator("#group-search");
    const [g, input, button] = [
      await box(group),
      await box(group.locator("> input")),
      await box(group.locator("> button")),
    ];
    expect(input.x + input.width).toBeCloseTo(button.x, 0);
    expect(input.width + button.width).toBeCloseTo(g.width, 0);
    expect(input.height).toBeCloseTo(36, 0);
    expect(button.width).toBeCloseTo(36, 0);

    expect(await radii(group.locator("> input"))).toEqual([R, 0, 0, R]);
    expect(await radii(group.locator("> button"))).toEqual([0, R, R, 0]);
  });

  test("text, input and text join in a row", async ({ page, gotoExample }) => {
    await gotoExample("button_group", "with_input");
    const group = page.locator("#group-address");
    const parts = children(page, "#group-address");
    await expect(parts).toHaveCount(3);
    const boxes = [await box(parts.nth(0)), await box(parts.nth(1)), await box(parts.nth(2))];
    expect(boxes[1].x).toBeCloseTo(boxes[0].x + boxes[0].width, 0);
    expect(boxes[2].x).toBeCloseTo(boxes[1].x + boxes[1].width, 0);
    expect(await radii(parts.nth(0))).toEqual([R, 0, 0, R]);
    expect(await radii(parts.nth(1))).toEqual([0, 0, 0, 0]);
    expect(await radii(parts.nth(2))).toEqual([0, R, R, 0]);
    await expect(group.locator("[data-slot=button-group-text]").first()).toHaveText("https://");
  });

  test("a dropdown menu among the buttons is merged too, and still opens", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "with_dropdown");
    const group = page.locator("#group-dropdown");
    const follow = group.locator("> button");
    const trigger = group.locator("[data-slot=dropdown-menu] button");
    await expect(trigger).toHaveAttribute("aria-haspopup", "menu");

    const [a, b] = [await box(follow), await box(trigger)];
    expect(b.x).toBeCloseTo(a.x + a.width, 0);
    expect(b.height).toBeCloseTo(a.height, 0);
    await expect.poll(() => radii(follow)).toEqual([R, 0, 0, R]);
    await expect.poll(() => radii(trigger)).toEqual([0, R, R, 0]);
    expect(await trigger.evaluate((el) => getComputedStyle(el).borderInlineStartWidth)).toBe("0px");

    await trigger.click();
    await expect(page.getByRole("menuitem", { name: "Mute conversation" })).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(page.getByRole("menuitem", { name: "Mute conversation" })).toBeHidden();
  });

  test("it mirrors in a right-to-left page", async ({ page, gotoExample }) => {
    await gotoExample("button_group", "basic");
    await page.evaluate(() => {
      document.documentElement.dir = "rtl";
    });
    const buttons = page.locator("#group-basic > button");
    const [first, second] = [await box(buttons.nth(0)), await box(buttons.nth(1))];
    // The first button is now at the right, and the second ends where it starts.
    expect(second.x + second.width).toBeCloseTo(first.x, 0);
    // `transition-all` animates the corners that the direction change flips.
    await expect.poll(() => radii(buttons.nth(0))).toEqual([0, R, R, 0]);
    await expect.poll(() => radii(buttons.nth(2))).toEqual([R, 0, 0, R]);
  });
});

test.describe("vertical", () => {
  test("the buttons stack and touch, and only the outer corners are round", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "vertical");
    const group = page.locator("#group-vertical");
    await expect(group).toHaveAttribute("data-orientation", "vertical");
    const buttons = group.locator("> button");
    const [a, b] = [await box(buttons.nth(0)), await box(buttons.nth(1))];
    expect(b.y).toBeCloseTo(a.y + a.height, 0);
    expect(b.x).toBeCloseTo(a.x, 0);
    expect(a.width).toBeCloseTo(36, 0);

    expect(await radii(buttons.nth(0))).toEqual([R, R, 0, 0]);
    expect(await radii(buttons.nth(1))).toEqual([0, 0, R, R]);
    expect(
      await buttons.nth(1).evaluate((el) => getComputedStyle(el).borderTopWidth),
    ).toBe("0px");
  });
});

test.describe("nested", () => {
  test("groups inside a group are spaced by a gap, each with round outer corners", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "nested");
    const inner = page.locator("#group-nested > [data-slot=button-group]");
    await expect(inner).toHaveCount(3);
    const boxes = [await box(inner.nth(0)), await box(inner.nth(1)), await box(inner.nth(2))];
    for (let i = 0; i < 2; i++) {
      expect(boxes[i + 1].x - (boxes[i].x + boxes[i].width)).toBeCloseTo(8, 0);
    }

    // A group of one keeps all four corners round; the other two merge inside.
    const single = inner.nth(0).locator("> button");
    expect(await radii(single)).toEqual([R, R, R, R]);
    const pair = inner.nth(2).locator("> button");
    expect(await radii(pair.nth(0))).toEqual([R, 0, 0, R]);
    expect(await radii(pair.nth(1))).toEqual([0, R, R, 0]);
    const search = inner.nth(1);
    expect(await radii(search.locator("> input"))).toEqual([R, 0, 0, R]);
    expect(await radii(search.locator("> button"))).toEqual([0, R, R, 0]);
  });
});

test.describe("keyboard and focus", () => {
  test("Tab moves through the buttons in order, with a focus outline above its neighbours", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("button_group", "basic");
    const buttons = page.locator("#group-basic > button");
    await page.keyboard.press(tab);
    await expect(buttons.nth(0)).toBeFocused();
    await page.keyboard.press(tab);
    await expect(buttons.nth(1)).toBeFocused();

    // The focused button is raised so its outline is not hidden by the next one.
    const style = await buttons.nth(1).evaluate((el) => {
      const s = getComputedStyle(el);
      return { z: s.zIndex, position: s.position, outline: `${s.outlineStyle} ${s.outlineWidth}` };
    });
    expect(style.position).toBe("relative");
    expect(style.z).toBe("10");
    await expect.poll(() => buttons.nth(1).evaluate((el) => getComputedStyle(el).outlineWidth)).toBe("2px");
  });
});

test.describe("languages", () => {
  test("the group and its buttons are named in both languages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button_group", "vertical", { locale: "en" });
    await expect(page.getByRole("group", { name: "Zoom" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Zoom in" })).toBeVisible();

    await gotoExample("button_group", "vertical", { locale: "sw" });
    await expect(page.getByRole("group", { name: "Kukuza" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Kuza" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Zoom in" })).toHaveCount(0);
  });
});
