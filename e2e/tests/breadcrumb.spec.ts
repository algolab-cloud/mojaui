// Breadcrumb (class A): no widget of its own, so this proves what the browser
// decides: the Tab order through the links, the current page that cannot be
// reached, the shadcn look, the menu on the ellipsis, the Kiswahili names, and
// axe on every example in both themes.
import { test, expect, expectAligned } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to links and buttons
// with Option+Tab. Elsewhere it is plain Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = [
  "basic",
  "ellipsis",
  "separator",
  "trail",
  "separators",
] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("breadcrumb", example, { theme });
        await expect(
          page.locator("nav[data-slot=breadcrumb]").first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("keyboard", () => {
  test("Tab walks the links in order and skips the current page", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("breadcrumb", "basic");
    const links = page.locator("a[data-slot=breadcrumb-link]");
    await expect(links).toHaveCount(2);

    await page.keyboard.press(tab);
    await expect(links.nth(0)).toBeFocused();
    await expect(links.nth(0)).toHaveText("Home");
    await page.keyboard.press(tab);
    await expect(links.nth(1)).toBeFocused();
    await expect(links.nth(1)).toHaveText("Components");

    // The current page and the separators never take focus.
    await page.keyboard.press(tab);
    await expect(page.locator("nav[data-slot=breadcrumb] :focus")).toHaveCount(
      0,
    );
    const tabindex = await page
      .locator("[data-slot=breadcrumb-page]")
      .getAttribute("tabindex");
    expect(tabindex).toBeNull();
  });

  test("Shift+Tab goes back through the links", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("breadcrumb", "basic");
    const links = page.locator("a[data-slot=breadcrumb-link]");
    await links.nth(1).focus();
    await page.keyboard.press(`Shift+${tab}`);
    await expect(links.nth(0)).toBeFocused();
  });

  test("Tab shows the 2px outline of the focus recipe, in both themes", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("breadcrumb", "basic", { theme });
      await page.keyboard.press(tabKey(browserName));
      const first = page.locator("a[data-slot=breadcrumb-link]").first();
      await expect(first).toBeFocused();
      const style = await first.evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          style: s.outlineStyle,
          width: s.outlineWidth,
          offset: s.outlineOffset,
        };
      });
      expect(style).toEqual({ style: "solid", width: "2px", offset: "2px" });
    });
  });
});

test.describe("shape", () => {
  test("the list is muted text with a 10px gap, the page is foreground", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await gotoExample("breadcrumb", "basic");

    const list = page.locator("[data-slot=breadcrumb-list]");
    const listStyle = await list.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        display: s.display,
        fontSize: s.fontSize,
        gap: s.columnGap,
        color: s.color,
      };
    });
    expect(listStyle.display).toBe("flex");
    expect(listStyle.fontSize).toBe("14px");
    // sm:gap-2.5 at 1440 wide: 10px
    expect(listStyle.gap).toBe("10px");

    const pageColor = await page
      .locator("[data-slot=breadcrumb-page]")
      .evaluate((el) => getComputedStyle(el).color);
    const linkColor = await page
      .locator("a[data-slot=breadcrumb-link]")
      .first()
      .evaluate((el) => getComputedStyle(el).color);
    // links are muted until hovered; the page is the foreground colour
    expect(linkColor).toBe(listStyle.color);
    expect(pageColor).not.toBe(linkColor);
  });

  test("a link turns to the foreground colour on hover", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("breadcrumb", "basic");
    const link = page.locator("a[data-slot=breadcrumb-link]").first();
    const before = await link.evaluate((el) => getComputedStyle(el).color);
    await link.hover();
    await expect
      .poll(() => link.evaluate((el) => getComputedStyle(el).color))
      .not.toBe(before);
    const pageColor = await page
      .locator("[data-slot=breadcrumb-page]")
      .evaluate((el) => getComputedStyle(el).color);
    await expect
      .poll(() => link.evaluate((el) => getComputedStyle(el).color))
      .toBe(pageColor);
  });

  test("separators are 14px chevrons, hidden from assistive technology", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("breadcrumb", "basic");
    const separators = page.locator("li[data-slot=breadcrumb-separator]");
    await expect(separators).toHaveCount(2);
    for (const separator of await separators.all()) {
      await expect(separator).toHaveAttribute("aria-hidden", "true");
      await expect(separator).toHaveAttribute("role", "presentation");
      const box = await separator.locator("svg").boundingBox();
      expect(box?.width).toBeCloseTo(14, 0);
      expect(box?.height).toBeCloseTo(14, 0);
    }
    // the accessibility tree has the two links and the page, not the separators
    await expect(page.getByRole("listitem")).toHaveCount(3);
  });

  test("the custom separator is Lucide's slash, not a chevron", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("breadcrumb", "separator");
    const paths = page.locator("li[data-slot=breadcrumb-separator] path");
    await expect(paths).toHaveCount(2);
    for (const path of await paths.all()) {
      await expect(path).toHaveAttribute("d", "M22 2 2 22");
    }
  });
});

test.describe("ellipsis and menu", () => {
  test("the trigger is in the tab order between the links and opens the menu", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("breadcrumb", "ellipsis");
    const trigger = page.locator("#breadcrumb-levels-button");
    await expect(trigger).toHaveAttribute("aria-haspopup", "menu");

    await page.keyboard.press(tab);
    await expect(
      page.locator("a[data-slot=breadcrumb-link]").first(),
    ).toBeFocused();
    await page.keyboard.press(tab);
    await expect(trigger).toBeFocused();
    await page.keyboard.press(tab);
    await expect(
      page.locator("a[data-slot=breadcrumb-link]").nth(1),
    ).toBeFocused();

    await trigger.focus();
    await page.keyboard.press("Enter");
    const content = page.locator("ui-menu-content");
    await expect(content).toBeVisible();
    await expect(page.getByRole("menuitem")).toHaveCount(3);
    await expectAligned(content, trigger, {
      side: "bottom",
      offset: 4,
      align: "start",
    });

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test("the ellipsis names its button in both languages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("breadcrumb", "ellipsis", { locale: "en" });
    await expect(
      page.getByRole("button", { name: "Show hidden levels" }),
    ).toBeVisible();
    const box = await page
      .locator("[data-slot=breadcrumb-ellipsis]")
      .boundingBox();
    // the example sizes it down to size-4, as shadcn's does
    expect(box?.width).toBeCloseTo(16, 0);

    await gotoExample("breadcrumb", "ellipsis", { locale: "sw" });
    await expect(
      page.getByRole("button", { name: "Onyesha ngazi zilizofichwa" }),
    ).toBeVisible();
  });
});

test.describe("languages", () => {
  test("the nav and the current page are named in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("breadcrumb", "basic", { locale: "en" });
    await expect(
      page.getByRole("navigation", { name: "Breadcrumb" }),
    ).toBeVisible();
    await expect(page.getByRole("link", { name: "Home" })).toBeVisible();
    await expect(page.locator("[aria-current=page]")).toHaveText("Breadcrumb");

    await gotoExample("breadcrumb", "basic", { locale: "sw" });
    await expect(
      page.getByRole("navigation", { name: "Njia ya ukurasa" }),
    ).toBeVisible();
    await expect(page.getByRole("link", { name: "Mwanzo" })).toBeVisible();
    await expect(
      page.getByRole("navigation", { name: "Breadcrumb" }),
    ).toHaveCount(0);
  });
});

test("the dots of a trail open the hidden levels and hand the focus on", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("breadcrumb", "trail");
  const trail = page.getByRole("navigation", { name: "Breadcrumb" }).first();
  await expect(trail.getByRole("link", { name: "Home" })).toBeVisible();
  const hidden = trail.getByText("Reports");
  await expect(hidden).toBeHidden();

  const dots = trail.getByRole("button", { name: "Show the full path" });
  await dots.focus();
  await page.keyboard.press("Enter");
  await expect(hidden).toBeVisible();
  await expect(dots).toBeHidden();
  await expect(trail.getByRole("link", { name: "Reports" })).toBeFocused();
  // one mark between any two of the five levels
  await expect(
    trail.locator("[data-slot=breadcrumb-separator]:visible"),
  ).toHaveCount(4);
});
