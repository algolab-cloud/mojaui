// Item (class A): the shadcn row as the browser draws it, the link item (hover,
// the D7 focus outline, Enter), the variants and sizes, the list roles, the
// Kiswahili text, and axe on every example in both themes.
import { test, expect, corners, staticPath } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to links and buttons with
// Option+Tab. Elsewhere it is plain Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["list", "outline", "links"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("item", example, { theme });
        await expect(page.locator('[data-slot="item"]').first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shape", () => {
  test("an item is a 16px-padded row with rounded-md corners, and the outline variant has a border", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "outline");
    const outline = page
      .locator('[data-slot="item"][data-variant="outline"]')
      .first();
    const style = await outline.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        radius: s.borderTopLeftRadius,
        padding: s.paddingTop,
        gap: s.columnGap,
        border: s.borderTopWidth,
        borderColor: s.borderTopColor,
      };
    });
    expect(style.radius).toBe(corners.md);
    expect(style.padding).toBe("16px");
    expect(style.gap).toBe("16px");
    expect(style.border).toBe("1px");
    expect(style.borderColor).not.toBe("rgba(0, 0, 0, 0)");
  });

  test("the muted variant has a fill and no visible border; sm is tighter", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "outline");
    const muted = await page
      .locator('[data-slot="item"][data-variant="muted"]')
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return { fill: s.backgroundColor, border: s.borderTopColor };
      });
    expect(muted.fill).not.toBe("rgba(0, 0, 0, 0)");
    expect(muted.border).toBe("rgba(0, 0, 0, 0)");

    const small = await page
      .locator('[data-slot="item"][data-size="sm"]')
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return { v: s.paddingTop, h: s.paddingLeft, gap: s.columnGap };
      });
    expect(small).toEqual({ v: "12px", h: "16px", gap: "10px" });
  });

  test("the icon media is a 32px tile with a border and a 16px icon", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "list");
    const media = page.locator('[data-slot="item-media"]').first();
    const box = await media.boundingBox();
    expect(box?.width).toBeCloseTo(32, 0);
    expect(box?.height).toBeCloseTo(32, 0);
    expect((await media.locator("svg").boundingBox())?.width).toBeCloseTo(
      16,
      0,
    );
    expect(
      await media.evaluate((el) => getComputedStyle(el).borderTopWidth),
    ).toBe("1px");
  });

  test("the content takes the free room and the actions sit at the end", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "list");
    const item = page.locator('[data-slot="item"]').first();
    const itemBox = await item.boundingBox();
    const actions = await item
      .locator('[data-slot="item-actions"]')
      .boundingBox();
    // 16px of padding and the 1px (transparent) border are between the actions and the end edge
    expect(
      itemBox!.x + itemBox!.width - (actions!.x + actions!.width),
    ).toBeCloseTo(17, 0);
    const title = item.locator('[data-slot="item-title"]');
    expect(await title.evaluate((el) => getComputedStyle(el).fontWeight)).toBe(
      "500",
    );
  });

  test("the separator is a 1px line across the group", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "list");
    const group = await page.locator('[data-slot="item-group"]').boundingBox();
    const separator = await page
      .locator('[data-slot="item-separator"]')
      .boundingBox();
    expect(separator?.height).toBeCloseTo(1, 0);
    expect(separator?.width).toBeCloseTo(group!.width, 0);
  });
});

test.describe("list roles", () => {
  test("the group is a list of listitems, each holding an item", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "list");
    // The toaster on every example page is a `region` holding an empty list.
    const main = page.locator("main");
    await expect(main.getByRole("list")).toHaveCount(1);
    await expect(main.getByRole("listitem")).toHaveCount(2);
    await expect(
      main.getByRole("listitem").first().locator('[data-slot="item"]'),
    ).toHaveCount(1);
  });
});

test.describe("links", () => {
  test("the whole row is a link", async ({ page, gotoExample }) => {
    await gotoExample("item", "links");
    const links = page.getByRole("link");
    await expect(links).toHaveCount(2);
    await expect(links.first()).toHaveAttribute("href", "#plain");
    await expect(links.first()).toHaveAttribute("data-slot", "item");
    // the click target is the item, not only its text
    const box = await links.first().boundingBox();
    expect(box!.width).toBeGreaterThan(300);
  });

  test("a link item dims its background on hover", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "links");
    const link = page.getByRole("link").first();
    const before = await link.evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    await link.hover();
    await expect
      .poll(() => link.evaluate((el) => getComputedStyle(el).backgroundColor))
      .not.toBe(before);
  });

  test("a plain item does not change on hover", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "outline");
    const item = page
      .locator('[data-slot="item"][data-variant="outline"]')
      .first();
    const before = await item.evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    await item.hover({ position: { x: 4, y: 4 } });
    // transition-colors is 100ms
    await page.waitForTimeout(250);
    expect(
      await item.evaluate((el) => getComputedStyle(el).backgroundColor),
    ).toBe(before);
  });

  test("Tab shows the 2px focus outline on a link item, in both themes", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("item", "links", { theme });
      await page.keyboard.press(tabKey(browserName));
      const first = page.getByRole("link").first();
      await expect(first).toBeFocused();
      await expect
        .poll(() =>
          first.evaluate((el) => {
            const s = getComputedStyle(el);
            return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
          }),
        )
        .toBe("solid 2px 2px");
      const style = await first.evaluate((el) => {
        const s = getComputedStyle(el);
        return { color: s.outlineColor, shadow: s.boxShadow };
      });
      expect(style.color).not.toBe("rgba(0, 0, 0, 0)");
      expect(style.shadow).not.toMatch(/\b3px\b/);
    });
  });

  test("Enter follows a navigate link", async ({ page, gotoExample }) => {
    await gotoExample("item", "links");
    const link = page.locator(`a[href="${staticPath("/components/item")}"]`);
    await expect(link).toHaveCount(1);
    await link.focus();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/\/components\/item/);
  });
});

test.describe("languages", () => {
  test("the list reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("item", "list", { locale: "en" });
    await expect(page.getByText("Notifications")).toBeVisible();
    await gotoExample("item", "list", { locale: "sw" });
    await expect(page.getByText("Arifa")).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Simamia" }).first(),
    ).toBeVisible();
    await expect(page.getByText("Notifications")).toHaveCount(0);
  });
});
