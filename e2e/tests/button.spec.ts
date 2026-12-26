// Button (class A): no keyboard widget of its own, so this proves what the
// browser decides: the D7 focus outline, the shadcn heights, the link and
// loading behaviour, the Kiswahili text, and axe on every example in both themes.
import { test, expect, staticPath } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to buttons and links
// with Option+Tab, because "Press Tab to highlight each item" is off by default.
// Elsewhere it is plain Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["variants", "sizes", "icon", "loading", "link"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("button", example, { theme });
        await expect(page.locator("#example button, #example a").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("focus", () => {
  test("Tab shows the 2px outline of the focus recipe, in both themes", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("button", "variants", { theme });

      await page.keyboard.press(tabKey(browserName));
      const first = page.locator("button").first();
      await expect(first).toBeFocused();

      // `transition-all` animates the outline in, so wait for its end state.
      await expect
        .poll(() =>
          first.evaluate((el) => {
            const s = getComputedStyle(el);
            return `${s.outlineWidth} ${s.outlineOffset}`;
          }),
        )
        .toBe("2px 2px");
      const style = await first.evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          style: s.outlineStyle,
          offset: s.outlineOffset,
          color: s.outlineColor,
          boxShadow: s.boxShadow,
        };
      });
      expect(style.style).toBe("solid");
      expect(style.offset).toBe("2px");
      expect(style.color).not.toBe("rgba(0, 0, 0, 0)");
      // the old shadcn ring (a box-shadow spread) must not be what shows
      expect(style.boxShadow).not.toMatch(/\b3px\b/);
    });
  });

  test("a mouse click does not draw the outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "variants");
    const first = page.locator("button").first();
    await first.click();
    const style = await first.evaluate(
      (el) => getComputedStyle(el).outlineStyle,
    );
    expect(style).toBe("none");
  });

  test("Tab skips disabled and loading buttons and the disabled link", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("button", "loading");
    await page.keyboard.press(tab);
    await expect(page.locator("button:focus")).toHaveCount(0);

    await gotoExample("button", "link");
    const focusable = page.locator("a[href]");
    await expect(focusable).toHaveCount(3);
    for (let i = 0; i < 3; i++) await page.keyboard.press(tab);
    await expect(focusable.nth(2)).toBeFocused();
    await page.keyboard.press(tab);
    await expect(page.locator("a[aria-disabled=true]")).not.toBeFocused();
  });
});

test.describe("shapes", () => {
  test("heights and squares follow shadcn new-york v4", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "sizes");
    const heights: Record<string, number> = {
      xs: 24,
      sm: 32,
      default: 36,
      lg: 40,
    };
    for (const [size, height] of Object.entries(heights)) {
      const box = await page
        .locator(`button[data-size="${size}"]`)
        .first()
        .boundingBox();
      expect(box?.height, `size ${size}`).toBeCloseTo(height, 0);
    }

    await gotoExample("button", "icon");
    const squares: Record<string, number> = {
      "icon-xs": 24,
      "icon-sm": 32,
      icon: 36,
      "icon-lg": 40,
    };
    for (const [size, edge] of Object.entries(squares)) {
      const box = await page
        .locator(`button[data-size="${size}"]`)
        .first()
        .boundingBox();
      expect(box?.width, `size ${size} width`).toBeCloseTo(edge, 0);
      expect(box?.height, `size ${size} height`).toBeCloseTo(edge, 0);
    }
  });

  test("the radius is 8px (rounded-md) and the variants differ", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "variants");
    const radius = await page
      .locator("button")
      .first()
      .evaluate((el) => getComputedStyle(el).borderTopLeftRadius);
    expect(radius).toBe("8px");

    const fills = await page
      .locator('button[data-variant]:not([disabled])')
      .evaluateAll((els) =>
        els.map((el) => getComputedStyle(el).backgroundColor),
      );
    // default, secondary, destructive and outline/ghost/link: not all one colour
    expect(new Set(fills).size).toBeGreaterThan(2);
  });
});

test.describe("links", () => {
  test("Enter follows a navigate link", async ({ page, gotoExample }) => {
    await gotoExample("button", "link");
    const link = page.locator(`a[href="${staticPath("/components/button")}"]`);
    await link.focus();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/\/components\/button/);
  });

  test("a disabled link has no href and does not respond to a click", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "link");
    const disabled = page.locator("a[aria-disabled=true]");
    await expect(disabled).toHaveCount(1);
    await expect(disabled).not.toHaveAttribute("href", /.*/);
    await expect(disabled).toHaveAttribute("role", "link");
    const opacity = await disabled.evaluate((el) => getComputedStyle(el).opacity);
    expect(opacity).toBe("0.5");
    const events = await disabled.evaluate(
      (el) => getComputedStyle(el).pointerEvents,
    );
    expect(events).toBe("none");
  });
});

test.describe("loading", () => {
  test("a loading button is disabled and busy, with a spinner that turns", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "loading");
    const button = page.locator("button[aria-busy=true]").first();
    await expect(button).toBeDisabled();
    await expect(button.locator("svg")).toHaveCount(1);
    const animation = await button
      .locator("svg")
      .evaluate((el) => getComputedStyle(el).animationName);
    expect(animation).toBe("spin");
  });

  test("the spinner stops under reduced motion", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("button", "loading");
    const animation = await page
      .locator("button[aria-busy=true] svg")
      .first()
      .evaluate((el) => getComputedStyle(el).animationName);
    expect(animation).toBe("none");
  });

  test("the hidden word is read in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "loading", { locale: "en" });
    await expect(
      page.locator("button[aria-busy=true] .sr-only").first(),
    ).toHaveText("Loading");

    await gotoExample("button", "loading", { locale: "sw" });
    await expect(
      page.locator("button[aria-busy=true] .sr-only").first(),
    ).toHaveText("Inapakia");
    await expect(page.getByRole("button", { name: /Inahifadhi/ }).first()).toBeVisible();
  });
});

test.describe("accessible names", () => {
  test("icon buttons are named by their label, in both languages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "icon", { locale: "en" });
    await expect(
      page.getByRole("button", { name: "Add item" }).first(),
    ).toBeVisible();

    await gotoExample("button", "icon", { locale: "sw" });
    await expect(
      page.getByRole("button", { name: "Ongeza kipengee" }).first(),
    ).toBeVisible();
    await expect(page.getByRole("button", { name: "Add item" })).toHaveCount(0);
  });
});
