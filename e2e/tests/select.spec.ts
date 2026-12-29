// Select (M1-07): APG select-only combobox keys, typeahead, focus return,
// form wiring, server-owned value with no echo, open across server patches,
// reconnect, axe in both themes, and shadcn's geometry (the list is as wide
// as the trigger, lined up with its start edge, 4 px below it; a trigger and
// an input in one column are the same box).
import { test, expect } from "../fixtures/moja";
import type { Locator, Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "form",
  "groups",
  "server_value",
  "many_options",
  "filter",
] as const;

const parts = (page: Page, id: string) => ({
  el: page.locator(`ui-select#${id}`),
  trigger: page.locator(`#${id}-trigger`),
  // What the trigger shows: UI SDK's value part (the label or the placeholder).
  shown: page.locator(`#${id}-trigger [data-slot="select-value"]`),
  list: page.locator(`#${id}-content`),
  option: (name: string) =>
    page.locator(`#${id}-content`).getByRole("option", { name, exact: true }),
});

const valueOf = (el: Locator) => el.evaluate((e: any) => e.value);

// The option that has focus (UI SDK moves focus into the list).
const focusedOption = (page: Page) =>
  page.evaluate(() => {
    const a = document.activeElement;
    return a && a.getAttribute("role") === "option"
      ? (a.textContent || "").trim()
      : null;
  });

test.describe("keyboard (APG select-only combobox)", () => {
  test("the button has its name before the script arrives", async ({
    page,
  }) => {
    await page.route(/\.js(\?|$)/, (route) => route.abort());
    for (const [example, id, name] of [
      ["select/basic", "basic-fruit", "Fruit"],
      ["field/select", "field-select", "Choose one"],
    ]) {
      await page.goto(`/examples/${example}?locale=en`);
      await expect(page.locator("ui-select:not(:defined)")).toHaveCount(1);
      await expect(page.locator(`#${id}-trigger`)).toHaveAccessibleName(name);
    }
  });

  test("roles and names", async ({ page, gotoExample }) => {
    await gotoExample("select", "basic");
    const { trigger, list } = parts(page, "basic-fruit");
    await expect(trigger).toHaveRole("combobox");
    await expect(trigger).toHaveAccessibleName("Fruit");
    await expect(trigger).toHaveAttribute("aria-expanded", "false");
    await trigger.click();
    await expect(list).toHaveRole("listbox");
    await expect(trigger).toHaveAttribute("aria-expanded", "true");
  });

  for (const key of ["Enter", "Space", "ArrowDown", "ArrowUp"]) {
    test(`${key} on the trigger opens the list`, async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("select", "basic");
      const { trigger, list } = parts(page, "basic-fruit");
      await trigger.focus();
      await page.keyboard.press(key);
      await expect(list).toBeVisible();
      await expect.poll(() => focusedOption(page)).not.toBeNull();
    });
  }

  test("arrows, Home and End move; Enter chooses, closes and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { el, trigger, list, shown } = parts(page, "basic-fruit");
    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => focusedOption(page)).toBe("Apple");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focusedOption(page)).toBe("Banana");
    await page.keyboard.press("End");
    await expect.poll(() => focusedOption(page)).toBe("Pineapple");
    await page.keyboard.press("Home");
    await expect.poll(() => focusedOption(page)).toBe("Apple");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => focusedOption(page)).toBe("Mango");
    await page.keyboard.press("ArrowUp");
    await expect.poll(() => focusedOption(page)).toBe("Banana");
    await page.keyboard.press("Enter");

    await expect(list).toBeHidden();
    await expect(trigger).toBeFocused();
    await expect(shown).toHaveText("Banana");
    expect(await valueOf(el)).toBe("banana");

    // Opening again focuses the chosen option, which carries the check.
    await page.keyboard.press("Enter");
    await expect.poll(() => focusedOption(page)).toBe("Banana");
    const chosen = parts(page, "basic-fruit").option("Banana");
    await expect(chosen).toHaveAttribute("aria-selected", "true");
    await expect(
      chosen.locator('[data-slot="select-item-indicator"] svg'),
    ).toBeVisible();
  });

  test("Escape closes without choosing and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { el, trigger, list, shown } = parts(page, "basic-fruit");
    await trigger.focus();
    await page.keyboard.press("ArrowDown");
    await expect(list).toBeVisible();
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Escape");
    await expect(list).toBeHidden();
    await expect(trigger).toBeFocused();
    expect(await valueOf(el)).toBeNull();
    await expect(shown).toHaveText("Select a fruit");
  });

  test("Tab closes the list without choosing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { el, trigger, list } = parts(page, "basic-fruit");
    await trigger.focus();
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await expect(list).toBeVisible();
    await page.keyboard.press("Tab");
    await expect(list).toBeHidden();
    expect(await valueOf(el)).toBeNull();
  });

  test("disabled options are skipped", async ({ page, gotoExample }) => {
    await gotoExample("select", "groups");
    const { trigger } = parts(page, "groups-food");
    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => focusedOption(page)).toBe("Apple");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    // Mango is disabled: the next stop is Carrot, across the separator.
    await expect.poll(() => focusedOption(page)).toBe("Carrot");
    await expect(page.getByRole("group", { name: "Vegetables" })).toBeVisible();
  });
});

test.describe("typeahead", () => {
  test("in the open list, typing moves to the matching option", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { trigger } = parts(page, "basic-fruit");
    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => focusedOption(page)).toBe("Apple");
    await page.keyboard.type("pi");
    await expect.poll(() => focusedOption(page)).toBe("Pineapple");
  });

  test("on the closed trigger, typing chooses the matching option", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { el, trigger, list, shown } = parts(page, "basic-fruit");
    await trigger.focus();
    await page.keyboard.type("m");
    await expect(shown).toHaveText("Mango");
    expect(await valueOf(el)).toBe("mango");
    await expect(list).toBeHidden();
  });

  test("200 options: typing jumps far down the list", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "many_options");
    const { el, trigger, list, shown } = parts(page, "many-item");
    await expect(list.getByRole("option", { includeHidden: true })).toHaveCount(
      200,
    );
    await trigger.focus();
    await page.keyboard.press("Enter");
    await expect.poll(() => focusedOption(page)).toBe("Item 1");
    await page.keyboard.type("Item 150", { delay: 20 });
    await expect.poll(() => focusedOption(page)).toBe("Item 150");
    // The focused option was scrolled into the list's view.
    await expect(parts(page, "many-item").option("Item 150")).toBeInViewport();
    await page.keyboard.press("Enter");
    expect(await valueOf(el)).toBe("item-150");
    await expect(shown).toHaveText("Item 150");
  });
});

test.describe("geometry (shadcn)", () => {
  test("the list is as wide as the trigger, start-aligned, 4 px below", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("select", "basic");
    const { trigger, list } = parts(page, "basic-fruit");
    await trigger.click();
    await expect(list).toBeVisible();
    await expectAligned(list, trigger, {
      side: "bottom",
      offset: 4,
      align: "start",
      matchWidth: true,
    });
  });

  test("an input and a trigger stacked in a form are the same box, and the list lines up", async ({
    page,
    gotoExample,
    expectAligned,
    expectSameBox,
  }) => {
    await gotoExample("select", "form");
    const input = page.locator("#form-name");
    const { trigger, list } = parts(page, "form-fruit");
    // The library's own <.input> (M1-10), not a hand-written one.
    await expect(input).toHaveAttribute("data-slot", "input");
    await expectSameBox(input, trigger);
    const [a, b] = [await input.boundingBox(), await trigger.boundingBox()];
    expect(Math.abs(a!.x - b!.x)).toBeLessThanOrEqual(1);
    expect(b!.height).toBeCloseTo(36, 0);

    // Same padding, radius and border as the input.
    const box = (l: Locator) =>
      l.evaluate((e) => {
        const s = getComputedStyle(e);
        return [
          s.paddingInlineStart,
          s.paddingInlineEnd,
          s.borderTopLeftRadius,
          s.borderTopWidth,
          s.borderTopColor,
        ];
      });
    expect(await box(trigger)).toEqual(await box(input));

    await trigger.click();
    await expect(list).toBeVisible();
    await expectAligned(list, trigger, {
      offset: 4,
      align: "start",
      matchWidth: true,
    });
  });

  test("the trigger draws Lucide chevron-down and nothing else", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { trigger } = parts(page, "basic-fruit");
    const icons = trigger.locator("svg");
    await expect(icons).toHaveCount(1);
    await expect(icons.locator("path")).toHaveAttribute("d", "m6 9 6 6 6-6");
    await expect(icons).toHaveClass(/size-4/);
    await expect(icons).toHaveClass(/opacity-50/);
    // No UA or UI SDK marker on the trigger or its value.
    const markers = await trigger.evaluate((b) =>
      [b, ...b.querySelectorAll("*")].flatMap((e) =>
        ["::before", "::after", "::marker"]
          .map((p) => getComputedStyle(e, p).content)
          .filter((c) => c && c !== "none" && c !== "normal"),
      ),
    );
    expect(markers).toEqual([]);
  });
});

test.describe("forms", () => {
  test("a choice reaches phx-change and submits with the form", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "form");
    const { trigger, option } = parts(page, "form-fruit");
    await trigger.click();
    await option("Orange").click();
    await expect(page.locator("#form-chosen")).toHaveText("orange");
    const submitted = await page.evaluate(() =>
      new FormData(
        document.getElementById("fruit-form") as HTMLFormElement,
      ).get("fruit"),
    );
    expect(submitted).toBe("orange");
  });

  test("the value is kept after a reconnect and sent to the new process", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("select", "form");
    const { el, trigger, option, shown } = parts(page, "form-fruit");
    await trigger.click();
    await option("Banana").click();
    await expect(page.locator("#form-chosen")).toHaveText("banana");

    await reconnect(page);

    await expect(shown).toHaveText("Banana");
    expect(await valueOf(el)).toBe("banana");
    // The new LiveView process learns the value again (form recovery cannot
    // read a custom element, so the runtime re-sends it).
    await expect(page.locator("#form-chosen")).toHaveText("banana");
  });
});

test.describe("server state", () => {
  test("a value set by the server shows, and is not sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("select", "server_value");
    const { el, trigger, shown } = parts(page, "server-fruit");
    const before = await pushCount(page);

    await page.locator("#server-set-mango").click();
    await expect(page.locator("#server-value")).toHaveText("mango");
    await expect(shown).toHaveText("Mango");
    await expect.poll(() => valueOf(el)).toBe("mango");
    await page.waitForTimeout(300);

    // One push: the button's own click. No change event came back.
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#server-changes")).toHaveText("0");

    await page.locator("#server-clear").click();
    await expect.poll(() => valueOf(el)).toBeNull();
    await expect(shown).toHaveText("Select a fruit");
    await expect(page.locator("#server-changes")).toHaveText("0");
  });

  test("a user's choice reaches on_change", async ({ page, gotoExample }) => {
    await gotoExample("select", "server_value");
    const { trigger, option } = parts(page, "server-fruit");
    await trigger.click();
    await option("Pineapple").click();
    await expect(page.locator("#server-value")).toHaveText("pineapple");
    await expect(page.locator("#server-changes")).toHaveText("1");
  });

  test("the list stays open across two server ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    expectAligned,
  }) => {
    await gotoExample("select", "server_value");
    const { trigger, list } = parts(page, "server-fruit");
    await trigger.click();
    await page.keyboard.press("ArrowDown");
    await expect(list).toBeVisible();
    // Wait for the key to move focus onto an option before reading it.
    await expect.poll(() => focusedOption(page)).not.toBeNull();
    const focused = await focusedOption(page);

    await serverTickWhileOpen(page);

    await expect(list).toBeVisible();
    await expect(trigger).toHaveAttribute("aria-expanded", "true");
    expect(await focusedOption(page)).toBe(focused);
    await expectAligned(list, trigger, { offset: 4, matchWidth: true });
  });
});

test.describe("an All option, and errors", () => {
  test("the empty value shows its label and is sent as an empty string", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "filter");
    const { el, trigger, option, shown } = parts(page, "status");
    const chosen = page.locator("#filter-chosen");
    await expect(shown).toHaveText("Paid");
    await trigger.click();
    await option("All").click();
    await expect(shown).toHaveText("All");
    await expect(chosen).toHaveText('""');
    await expect(trigger).toBeFocused();

    // Back to a value, then the server sets "".
    await trigger.click();
    await option("Not paid").click();
    await expect(chosen).toHaveText('"unpaid"');
    await page.locator("#filter-reset").click();
    await expect(shown).toHaveText("All");
    await expect.poll(() => valueOf(el)).toBe("");
    await trigger.click();
    await expect(option("All")).toHaveAttribute("aria-selected", "true");
  });

  test("an error shows on the button and leaves the focus there", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "filter");
    const status = parts(page, "status");
    const method = parts(page, "method");
    await method.trigger.click();
    await method.option("Cash").click();
    await expect(method.trigger).not.toHaveAttribute("aria-invalid", /.*/);

    const root = page.locator('[data-moja-id="method"]');
    const rootId = await root.getAttribute("id");
    await status.trigger.click();
    await status.option("Not paid").click();
    await expect(method.trigger).toHaveAttribute("aria-invalid", "true");
    await expect(method.trigger).toHaveAttribute(
      "aria-describedby",
      "method-error",
    );

    // Choosing another method clears it; the focus never left the button.
    await method.trigger.click();
    await method.option("Card").click();
    await expect(method.trigger).not.toHaveAttribute("aria-invalid", /.*/);
    await expect(method.trigger).toBeFocused();
    await method.trigger.click();
    await method.option("Cash").click();
    await expect(method.trigger).toHaveAttribute("aria-invalid", "true");
    await expect(method.trigger).toBeFocused();
    expect(await root.getAttribute("id")).toBe(rootId);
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
        // Two axe runs; slow in an emulated container.
        test.slow();
        await gotoExample("select", example, { theme });
        await axeCheck(page);
        const trigger = page.locator('[data-slot="select-trigger"]').first();
        await trigger.click();
        await expect(page.getByRole("listbox")).toBeVisible();
        await axeCheck(page);
      });
    }
  }

  test("Kiswahili: the placeholder and the options", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic", { locale: "sw" });
    const { trigger, option, shown } = parts(page, "basic-fruit");
    await expect(shown).toHaveText("Chagua tunda");
    await trigger.click();
    await expect(option("Nanasi")).toBeVisible();
  });
});

test.describe("visual @visual", () => {
  test("basic, open, next to shadcn's demo @visual", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("select", "basic");
    const { trigger, list } = parts(page, "basic-fruit");
    await expect(page).toHaveScreenshot("select-basic-closed.png");
    await trigger.click();
    await expect(list).toBeVisible();
    await expect(page).toHaveScreenshot("select-basic-open.png");
  });
});
