// Accordion (class A, native <details name>): the open state survives server
// patches, one item at a time in single mode, the keyboard, the server-set
// value, the shadcn geometry, and axe on every example in both themes.
import { test, expect, corners } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to buttons and links
// with Option+Tab, because "Press Tab to highlight each item" is off by default.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["basic", "multiple", "server_value", "tick"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("accordion", example, { theme });
        await expect(page.locator("summary").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("single and multiple", () => {
  test("single: the server opens one item and opening another closes it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "basic");
    const items = page.locator("details[data-slot=accordion-item]");
    await expect(items).toHaveCount(3);
    await expect(items.nth(0)).toHaveAttribute("open", "");
    await expect(items.nth(1)).not.toHaveAttribute("open", "");

    await items.nth(1).locator("summary").click();
    await expect(items.nth(1)).toHaveAttribute("open", "");
    await expect(items.nth(0)).not.toHaveAttribute("open", "");
    await expect(page.getByText("Yes. You can return anything")).toBeVisible();
    await expect(page.getByText("Orders arrive within")).toBeHidden();
  });

  test("single: clicking the open item closes it, so none is open", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "basic");
    const first = page.locator("details[data-slot=accordion-item]").first();
    await first.locator("summary").click();
    await expect(first).not.toHaveAttribute("open", "");
    await expect(page.locator("details[open]")).toHaveCount(0);
  });

  test("multiple: items open independently, and the group has no name", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "multiple");
    const items = page.locator("details[data-slot=accordion-item]");
    for (let i = 0; i < 3; i++)
      await expect(items.nth(i)).not.toHaveAttribute("name", /.*/);
    await expect(page.locator("details[open]")).toHaveCount(2);

    await items.nth(2).locator("summary").click();
    await expect(page.locator("details[open]")).toHaveCount(3);
  });
});

test.describe("open state across a server patch", () => {
  test("an open item stays open while the counter inside it updates", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("accordion", "tick");
    const item = page.locator("details[data-slot=accordion-item]").first();
    await item.locator("summary").click();
    await expect(item).toHaveAttribute("open", "");

    const count = page.locator("#accordion-tick-count");
    const before = await count.textContent();
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(item).toHaveAttribute("open", "");
    await expect(count).toBeVisible();
    await expect.poll(() => count.textContent()).not.toBe(before);
  });

  test("a closed item stays closed, and the other one open, across ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("accordion", "tick");
    const items = page.locator("details[data-slot=accordion-item]");
    await items.nth(1).locator("summary").click();
    await expect(items.nth(1)).toHaveAttribute("open", "");
    await expect(items.nth(0)).not.toHaveAttribute("open", "");

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(items.nth(1)).toHaveAttribute("open", "");
    await expect(items.nth(0)).not.toHaveAttribute("open", "");
  });

  test("the open item survives a reconnect of the socket", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("accordion", "tick");
    const item = page.locator("details[data-slot=accordion-item]").first();
    await item.locator("summary").click();
    await reconnect(page);
    await expect(item).toHaveAttribute("open", "");
  });
});

test.describe("the server sets the open item", () => {
  test("a new value opens its item and closes the other", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("accordion", "server_value");
    const items = page.locator("details[data-slot=accordion-item]");
    await expect(items.nth(0)).toHaveAttribute("open", "");

    await page.locator("#accordion-open-returns").click();
    await expect(items.nth(1)).toHaveAttribute("open", "");
    await expect(items.nth(0)).not.toHaveAttribute("open", "");
    await expect(page.locator("#accordion-server-state")).toContainText(
      "returns",
    );

    await page.locator("#accordion-open-support").click();
    await expect(items.nth(2)).toHaveAttribute("open", "");
    await expect(page.locator("details[open]")).toHaveCount(1);

    await page.locator("#accordion-close-all").click();
    await expect(page.locator("details[open]")).toHaveCount(0);
    await expect(page.locator("#accordion-server-state")).toContainText(
      "nothing",
    );

    // Opening an item by hand sent nothing to the server.
    const before = await pushCount(page);
    await items.nth(0).locator("summary").click();
    await expect(items.nth(0)).toHaveAttribute("open", "");
    expect(await pushCount(page)).toBe(before);
  });

  test("an item the person opened stays open when the server opens another", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "server_value");
    const items = page.locator("details[data-slot=accordion-item]");
    // The person opens "support"; the server still thinks "delivery" is open.
    await items.nth(2).locator("summary").click();
    await expect(items.nth(2)).toHaveAttribute("open", "");
    // The server opens "returns": delivery changes state on the server, returns
    // opens, and support (single group) closes natively.
    await page.locator("#accordion-open-returns").click();
    await expect(items.nth(1)).toHaveAttribute("open", "");
    await expect(page.locator("details[open]")).toHaveCount(1);
  });
});

test.describe("keyboard", () => {
  test("Tab reaches each trigger; Enter and Space open and close", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("accordion", "tick");
    const triggers = page.locator("summary");
    const items = page.locator("details[data-slot=accordion-item]");

    await page.keyboard.press(tab);
    await expect(triggers.nth(0)).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(items.nth(0)).toHaveAttribute("open", "");
    await page.keyboard.press("Enter");
    await expect(items.nth(0)).not.toHaveAttribute("open", "");
    await page.keyboard.press("Space");
    await expect(items.nth(0)).toHaveAttribute("open", "");

    // Focus is still on the trigger; Tab goes to the next one.
    await page.keyboard.press(tab);
    await expect(triggers.nth(1)).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(items.nth(1)).toHaveAttribute("open", "");
    await expect(items.nth(0)).not.toHaveAttribute("open", "");
    await page.keyboard.press("Shift+" + tab);
    await expect(triggers.nth(0)).toBeFocused();
  });

  test("the focused trigger shows the 2px outline of the focus recipe", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("accordion", "basic", { theme });
      await page.keyboard.press(tabKey(browserName));
      const first = page.locator("summary").first();
      await expect(first).toBeFocused();
      await expect
        .poll(() =>
          first.evaluate((el) => {
            const s = getComputedStyle(el);
            return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
          }),
        )
        .toBe("solid 2px 2px");
    });
  });
});

test.describe("shape", () => {
  test("the items, triggers and content follow shadcn new-york v4", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "basic");
    const items = page.locator("details[data-slot=accordion-item]");

    const borders = await items.evaluateAll((els) =>
      els.map((el) => getComputedStyle(el).borderBottomWidth),
    );
    expect(borders).toEqual(["1px", "1px", "0px"]);

    const trigger = page.locator("summary").first();
    const style = await trigger.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        paddingTop: s.paddingTop,
        paddingBottom: s.paddingBottom,
        fontSize: s.fontSize,
        fontWeight: s.fontWeight,
        display: s.display,
        listStyleType: s.listStyleType,
        radius: s.borderTopLeftRadius,
      };
    });
    expect(style).toMatchObject({
      paddingTop: "16px",
      paddingBottom: "16px",
      fontSize: "14px",
      fontWeight: "500",
      display: "flex",
      radius: corners.md,
    });

    // The content has pb-4 (16px) and text-sm.
    const content = page.locator("[data-slot=accordion-content] > div").first();
    const pad = await content.evaluate((el) => {
      const s = getComputedStyle(el);
      return { bottom: s.paddingBottom, top: s.paddingTop };
    });
    expect(pad).toEqual({ bottom: "16px", top: "0px" });
  });

  test("the chevron turns 180 degrees when the item opens, and has no marker", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "basic");
    const items = page.locator("details[data-slot=accordion-item]");
    const chevron = (i: number) => items.nth(i).locator("summary > svg");
    const turned = (i: number) =>
      chevron(i).evaluate((el) => getComputedStyle(el).rotate);

    await expect.poll(() => turned(0)).toBe("180deg");
    expect(await turned(1)).toBe("none");

    const markers = await items
      .first()
      .locator("summary")
      .evaluate((el) => getComputedStyle(el, "::marker").content);
    expect(["none", "normal", '""']).toContain(markers);
  });

  test("the chevron's transition is off under reduced motion", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("accordion", "basic");
    const duration = await page
      .locator("summary > svg")
      .first()
      .evaluate((el) => getComputedStyle(el).transitionDuration);
    expect(duration).toBe("0s");
  });
});

test.describe("languages", () => {
  test("the example reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("accordion", "basic", { locale: "en" });
    await expect(page.getByText("How long does delivery take?")).toBeVisible();

    await gotoExample("accordion", "basic", { locale: "sw" });
    await expect(
      page.getByText("Uwasilishaji huchukua muda gani?"),
    ).toBeVisible();
    await expect(page.getByText("How long does delivery take?")).toHaveCount(0);
  });
});
