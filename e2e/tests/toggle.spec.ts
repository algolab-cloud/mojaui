// Toggle (class A): aria-pressed flips and reaches the server, the browser's own
// toggles hold across server patches, the shadcn sizes, disabled, the keyboard,
// and axe on every example in both themes.
import { test, expect, corners } from "../fixtures/moja";

const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["icon", "with_text", "outline", "sizes", "disabled", "server_set"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("toggle", example, { theme });
        await expect(page.locator("[data-slot=toggle]").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("owned by the browser", () => {
  test("a click flips aria-pressed, and the look follows it", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("toggle", "icon");
    const bold = page.locator("#toggle-bold");
    const background = () =>
      bold.evaluate((el) => getComputedStyle(el).backgroundColor);
    await expect(bold).toHaveAttribute("aria-pressed", "false");
    await page.mouse.move(0, 0);
    const off = await background();

    const before = await pushCount(page);
    await bold.click();
    await expect(bold).toHaveAttribute("aria-pressed", "true");
    await page.mouse.move(0, 0); // off the toggle, so hover is not what we measure
    await expect.poll(background).not.toBe(off);
    await bold.click();
    await expect(bold).toHaveAttribute("aria-pressed", "false");
    await page.mouse.move(0, 0);
    await expect.poll(background).toBe(off);

    // Nothing was sent to the server.
    expect(await pushCount(page)).toBe(before);
  });

  test("a press holds across server patches, and the others are not touched", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("toggle", "icon");
    const bold = page.locator("#toggle-bold");
    const italic = page.locator("#toggle-italic");
    await expect(italic).toHaveAttribute("aria-pressed", "true");

    await bold.click();
    await italic.click();
    await expect(bold).toHaveAttribute("aria-pressed", "true");
    await expect(italic).toHaveAttribute("aria-pressed", "false");

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(bold).toHaveAttribute("aria-pressed", "true");
    await expect(italic).toHaveAttribute("aria-pressed", "false");
    await expect(page.locator("#toggle-underline")).toHaveAttribute("aria-pressed", "false");
  });

  test("Tab reaches each toggle; Enter and Space flip it", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("toggle", "icon");
    const bold = page.locator("#toggle-bold");
    await page.keyboard.press(tab);
    await expect(bold).toBeFocused();

    await page.keyboard.press("Space");
    await expect(bold).toHaveAttribute("aria-pressed", "true");
    await page.keyboard.press("Enter");
    await expect(bold).toHaveAttribute("aria-pressed", "false");

    await page.keyboard.press(tab);
    await expect(page.locator("#toggle-italic")).toBeFocused();
    await expect
      .poll(() =>
        page.locator("#toggle-italic").evaluate((el) => {
          const s = getComputedStyle(el);
          return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
        }),
      )
      .toBe("solid 2px 2px");
  });

  test("a disabled toggle cannot be pressed, by click or key", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("toggle", "disabled");
    const toggle = page.locator("#toggle-disabled");
    await expect(toggle).toBeDisabled();
    await toggle.click({ force: true });
    await expect(toggle).toHaveAttribute("aria-pressed", "false");
    await expect(page.locator("#toggle-disabled-pressed")).toHaveAttribute("aria-pressed", "true");

    await page.keyboard.press(tabKey(browserName));
    await expect(page.locator("button:focus")).toHaveCount(0);
    const opacity = await toggle.evaluate((el) => getComputedStyle(el).opacity);
    expect(opacity).toBe("0.5");
  });
});

test.describe("owned by the server", () => {
  test("a click reaches the server once with the new state, and the server's state follows", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("toggle", "server_set");
    const toggle = page.locator("#toggle-server");
    const state = page.locator("#toggle-server-state");
    const changes = page.locator("#toggle-server-changes");
    await expect(toggle).toHaveAttribute("aria-pressed", "false");
    await expect(state).toContainText("not pressed");

    const before = await pushCount(page);
    await toggle.click();
    await expect(toggle).toHaveAttribute("aria-pressed", "true");
    await expect(state).toContainText("pressed");
    await expect(state).not.toContainText("not pressed");
    await expect(changes).toContainText("1");
    expect(await pushCount(page)).toBe(before + 1);

    await toggle.click();
    await expect(toggle).toHaveAttribute("aria-pressed", "false");
    await expect(changes).toContainText("2");
    expect(await pushCount(page)).toBe(before + 2);
  });

  test("the server presses and releases it, and the press holds across ticks", async ({
    page,
    gotoExample,
    pushCount,
    serverTickWhileOpen,
  }) => {
    await gotoExample("toggle", "server_set");
    const toggle = page.locator("#toggle-server");

    const before = await pushCount(page);
    await page.locator("#toggle-server-on").click();
    await expect(toggle).toHaveAttribute("aria-pressed", "true");
    // The button sent one event; the toggle itself sent none (no echo).
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#toggle-server-changes")).toContainText("0");

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(toggle).toHaveAttribute("aria-pressed", "true");

    await page.locator("#toggle-server-off").click();
    await expect(toggle).toHaveAttribute("aria-pressed", "false");
  });

  test("the keyboard flips it and reaches the server too", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("toggle", "server_set");
    const toggle = page.locator("#toggle-server");
    await page.keyboard.press(tabKey(browserName));
    await expect(toggle).toBeFocused();
    await page.keyboard.press("Space");
    await expect(toggle).toHaveAttribute("aria-pressed", "true");
    await expect(page.locator("#toggle-server-changes")).toContainText("1");
    // Focus stays on the toggle across the patch.
    await expect(toggle).toBeFocused();
  });
});

test.describe("shape", () => {
  test("the heights are 32, 36 and 40 and the toggles are at least that wide", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle", "sizes");
    const sizes: Record<string, number> = { sm: 32, default: 36, lg: 40 };
    for (const [size, edge] of Object.entries(sizes)) {
      const box = await page.locator(`#toggle-size-${size}`).boundingBox();
      expect(box?.height, `size ${size}`).toBeCloseTo(edge, 0);
      expect(box?.width, `size ${size}`).toBeGreaterThanOrEqual(edge - 0.5);
    }
  });

  test("the radius is 8px; the outline variant has a border and the default has none", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle", "outline");
    const outline = page.locator("#toggle-outline-italic");
    const style = await outline.evaluate((el) => {
      const s = getComputedStyle(el);
      return { radius: s.borderTopLeftRadius, border: s.borderTopWidth };
    });
    expect(style).toEqual({ radius: corners.md, border: "1px" });

    await gotoExample("toggle", "icon");
    const plain = await page
      .locator("#toggle-bold")
      .evaluate((el) => getComputedStyle(el).borderTopWidth);
    expect(plain).toBe("0px");
  });

  test("text next to an icon is laid out with the shadcn gap", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle", "with_text");
    const toggle = page.locator("#toggle-text-italic");
    const box = await toggle.boundingBox();
    expect(box?.height).toBeCloseTo(36, 0);
    const gap = await toggle.evaluate((el) => getComputedStyle(el).columnGap);
    expect(gap).toBe("8px");
  });
});

test.describe("languages", () => {
  test("icon toggles are named in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("toggle", "icon", { locale: "en" });
    await expect(page.getByRole("button", { name: "Bold", pressed: false })).toBeVisible();
    await expect(page.getByRole("button", { name: "Italic", pressed: true })).toBeVisible();

    await gotoExample("toggle", "icon", { locale: "sw" });
    await expect(page.getByRole("button", { name: "Nzito" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Bold" })).toHaveCount(0);
  });
});
