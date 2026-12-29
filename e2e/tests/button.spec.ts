// Button (class A): no keyboard widget of its own, so this proves what the
// browser decides: the D7 focus outline, the shadcn heights, the link and
// loading behaviour, the Kiswahili text, and axe on every example in both themes.
import { test, expect, corners, staticPath } from "../fixtures/moja";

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

  test("the radius is rounded-md and the variants differ", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "variants");
    const radius = await page
      .locator("button")
      .first()
      .evaluate((el) => getComputedStyle(el).borderTopLeftRadius);
    expect(radius).toBe(corners.md);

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

test.describe("motion", () => {
  const scale = (el: Element) => getComputedStyle(el).scale;

  test("a held button is a little smaller, and comes back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("button", "default");
    const button = page.locator("[data-slot=button]").first();
    await button.hover();
    await page.mouse.down();
    await expect.poll(() => button.evaluate(scale)).toBe("0.97");
    await page.mouse.up();
    await expect.poll(() => button.evaluate(scale)).toBe("none");
  });

  test("a button with a popup beside it, or joined to others, keeps its size", async ({
    page,
    gotoExample,
  }) => {
    // Asked for by name: some engines end `:active` as soon as the menu opens.
    for (const name of ["dropdown_menu", "popover", "tooltip", "hover_card", "button_group"]) {
      await gotoExample(name, "basic");
      const press = await page
        .locator(":is(ui-menu-trigger, ui-popover-trigger, ui-tooltip-trigger, ui-hover-card-trigger, [data-slot=button-group]) :is(button, a)")
        .first()
        .evaluate((el) => getComputedStyle(el).getPropertyValue("--press").trim());
      expect(press, name).toBe("1");
    }
  });

  test("nothing shrinks under reduced motion", async ({ page, gotoExample }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("button", "default");
    const button = page.locator("[data-slot=button]").first();
    await button.hover();
    await page.mouse.down();
    // Longer than the press takes: at its first instant any button still has its size.
    await page.waitForTimeout(300);
    expect(await button.evaluate(scale)).toBe("1");
    await page.mouse.up();
  });
});

test.describe("states", () => {
  test("the label follows the server in place, and the width never changes", async ({
    page,
    gotoExample,
    axeCheck,
  }) => {
    await gotoExample("button", "states", { locale: "en" });
    const save = page.locator("#button-state-save");
    const width = () => save.evaluate((el) => (el as HTMLElement).offsetWidth);
    const before = await width();

    await expect(save).toHaveAccessibleName("Save changes");
    await axeCheck(page);
    await save.press("Enter");
    await expect(save).toHaveAccessibleName("Saving");
    await expect(save).toBeDisabled();
    expect(await width()).toBe(before);
    await expect(save).toHaveAccessibleName("Done");
    await expect(save).toBeEnabled();
    await axeCheck(page);
    expect(await width()).toBe(before);
    await expect(save).toHaveAccessibleName("Save changes");
    await expect(save.locator("[data-slot=button-state]:visible")).toHaveCount(1);
  });

  test("an error says so, in Kiswahili too", async ({ page, gotoExample }) => {
    await gotoExample("button", "states", { locale: "sw" });
    const send = page.locator("#button-state-send");
    await send.click();
    await expect(send).toHaveAccessibleName("Inatuma");
    await expect(send).toHaveAccessibleName("Haijatumwa");
  });

  test("a new label moves in, and is simply there under reduced motion", async ({
    page,
    gotoExample,
  }) => {
    const moving = () =>
      page.locator("#button-state-save").evaluate(async (el) => {
        let most = 0;
        const end = performance.now() + 700;
        (el as HTMLElement).click();
        while (performance.now() < end) {
          const labels = el.querySelectorAll("[data-slot=button-state]");
          const running = [...labels].flatMap((label) => label.getAnimations());
          most = Math.max(most, running.length);
          await new Promise(requestAnimationFrame);
        }
        return most;
      });
    await gotoExample("button", "states");
    expect(await moving()).toBeGreaterThan(0);
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("button", "states");
    expect(await moving()).toBe(0);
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
