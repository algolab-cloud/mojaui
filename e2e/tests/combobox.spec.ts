// Combobox (M3-03): APG combobox keys in the search field, the server-search
// protocol of docs/decisions/M0-03-server-search.md (debounce, sequence
// numbers, stale replies dropped), the form wiring inside <.field>, a
// server-owned value with no echo, open across server patches, ARIA after a
// reconnect and a live navigation, axe in both themes, and shadcn's geometry
// (the popup is as wide as the button, lined up with its start edge, 4 px
// below it; the button and an input in one column are the same box).
import { test, expect, corners } from "../fixtures/moja";
import type { Locator, Page } from "@playwright/test";

const EXAMPLES = [
  "static",
  "server_search",
  "form",
  "multiple",
  "filter",
] as const;

const parts = (page: Page, id: string) => ({
  el: page.locator(`ui-combobox#${id}`),
  button: page.locator(`#${id}-trigger`),
  shown: page.locator(`#${id}-trigger [data-moja-combobox-value]`),
  popup: page.locator(`#${id}-content`),
  search: page.locator(`#${id}-search`),
  list: page.locator(`#${id}-list`),
  empty: page.locator(`#${id}-empty`),
  status: page.locator(`#${id}-status`),
  option: (name: string) =>
    page.locator(`#${id}-list`).getByRole("option", { name, exact: true }),
  options: page.locator(`#${id}-list [role="option"]`),
});

const valueOf = (el: Locator) => el.evaluate((e: any) => e.value);

// The highlighted option: UI SDK keeps focus in the search field and points
// aria-activedescendant at it.
const highlighted = (page: Page, id: string) =>
  page.evaluate((id) => {
    const input = document.getElementById(`${id}-search`);
    const active = input?.getAttribute("aria-activedescendant");
    const option = active && document.getElementById(active);
    return option ? (option.textContent || "").trim() : null;
  }, id);

const optionTexts = (page: Page, id: string) =>
  page.evaluate(
    (id) =>
      [...document.querySelectorAll(`#${id}-list [role="option"]`)]
        .filter((o) => (o as HTMLElement).getClientRects().length > 0)
        .map((o) => (o.textContent || "").trim()),
    id,
  );

// The runtime's sequence bookkeeping for one element (runtime.js `state`).
const seqState = (page: Page, id: string) =>
  page.evaluate((id) => {
    const st = (window as any).__mojaUI.state(document.getElementById(id));
    return { sent: st.sent, applied: st.applied, dropped: st.dropped };
  }, id);

async function expectAria(page: Page, id: string) {
  const { button, search, list, popup } = parts(page, id);
  await expect(button).toHaveAttribute("aria-expanded", "false");
  await button.click();
  await expect(popup).toBeVisible();
  await expect(search).toBeFocused();
  await expect(search).toHaveRole("combobox");
  await expect(search).toHaveAttribute("aria-autocomplete", "list");
  await expect(search).toHaveAttribute("aria-expanded", "true");
  await expect(search).toHaveAttribute("aria-controls", `${id}-list`);
  await expect(button).toHaveAttribute("aria-expanded", "true");
  await expect(list).toHaveRole("listbox");
  await page.keyboard.press("ArrowDown");
  await expect.poll(() => highlighted(page, id)).not.toBeNull();
  await page.keyboard.press("Escape");
  await expect(popup).toBeHidden();
  await expect(button).toBeFocused();
}

test.describe("keyboard (APG combobox)", () => {
  test("roles and names", async ({ page, gotoExample }) => {
    await gotoExample("combobox", "static");
    const { button, search, list } = parts(page, "static-fruit");
    await expect(button).toHaveAttribute("type", "button");
    await expect(button).toHaveAttribute("aria-expanded", "false");
    await expect(button).toHaveText("Select a fruit");
    await button.click();
    await expect(search).toHaveRole("combobox");
    await expect(search).toHaveAccessibleName("Fruit");
    await expect(search).toHaveAttribute("placeholder", "Search fruits…");
    await expect(list).toHaveRole("listbox");
    await expect(list).toHaveAccessibleName("Fruit");
  });

  for (const key of ["Enter", "Space", "ArrowDown"]) {
    test(`${key} on the button opens the list and focuses the search`, async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("combobox", "static");
      const { button, popup, search } = parts(page, "static-fruit");
      await button.focus();
      await page.keyboard.press(key);
      await expect(popup).toBeVisible();
      await expect(search).toBeFocused();
    });
  }

  test("typing filters; arrows, Home and End move; Enter chooses, closes and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "static");
    const id = "static-fruit";
    const { el, button, popup, search, shown, option } = parts(page, id);
    await button.focus();
    await page.keyboard.press("Enter");
    await expect(search).toBeFocused();
    await expect.poll(() => optionTexts(page, id)).toHaveLength(6);

    await page.keyboard.type("an");
    await expect
      .poll(() => optionTexts(page, id))
      .toEqual(["Banana", "Mango", "Orange"]);
    // The first match is highlighted while typing; focus stays in the field.
    await expect.poll(() => highlighted(page, id)).toBe("Banana");
    await page.keyboard.press("ArrowDown");
    await expect.poll(() => highlighted(page, id)).toBe("Mango");
    await page.keyboard.press("End");
    await expect.poll(() => highlighted(page, id)).toBe("Orange");
    await page.keyboard.press("Home");
    await expect.poll(() => highlighted(page, id)).toBe("Banana");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowUp");
    await expect.poll(() => highlighted(page, id)).toBe("Mango");
    await expect(search).toBeFocused();
    await expect(option("Mango")).toHaveAttribute("data-highlighted", "");
    await page.keyboard.press("Enter");

    await expect(popup).toBeHidden();
    await expect(button).toBeFocused();
    await expect(shown).toHaveText("Mango");
    expect(await valueOf(el)).toBe("mango");

    // Opening again starts with an empty search; the chosen option is marked.
    await page.keyboard.press("Enter");
    await expect(search).toHaveValue("");
    await expect.poll(() => optionTexts(page, id)).toHaveLength(6);
    await expect(option("Mango")).toHaveAttribute("aria-selected", "true");
    await expect(
      option("Mango").locator('[data-slot="combobox-item-indicator"] svg'),
    ).toBeVisible();
    await expect(
      option("Apple").locator('[data-slot="combobox-item-indicator"]'),
    ).toBeHidden();
  });

  test("Escape closes without choosing and returns focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "static");
    const { el, button, popup, shown } = parts(page, "static-fruit");
    await button.focus();
    await page.keyboard.press("Enter");
    await page.keyboard.type("pine");
    await page.keyboard.press("Escape");
    await expect(popup).toBeHidden();
    await expect(button).toBeFocused();
    expect(await valueOf(el)).toBeNull();
    await expect(shown).toHaveText("Select a fruit");
  });

  test("Tab closes the list without choosing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "static");
    const { el, button, popup } = parts(page, "static-fruit");
    await button.focus();
    await page.keyboard.press("Enter");
    await page.keyboard.press("ArrowDown");
    await expect(popup).toBeVisible();
    await page.keyboard.press("Tab");
    await expect(popup).toBeHidden();
    expect(await valueOf(el)).toBeNull();
  });

  test("a click on an option chooses it", async ({ page, gotoExample }) => {
    await gotoExample("combobox", "static");
    const { el, button, popup, shown, option } = parts(page, "static-fruit");
    await button.click();
    await option("Passion fruit").click();
    await expect(popup).toBeHidden();
    await expect(shown).toHaveText("Passion fruit");
    expect(await valueOf(el)).toBe("passion");
  });

  test("no match shows the empty text", async ({ page, gotoExample }) => {
    await gotoExample("combobox", "static");
    const { button, empty } = parts(page, "static-fruit");
    await button.click();
    await page.keyboard.type("zzz");
    await expect(empty).toBeVisible();
    await expect(empty).toHaveText("No fruit found.");
  });
});

test.describe("geometry (shadcn)", () => {
  test("the popup is as wide as the button, start-aligned, 4 px below", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("combobox", "static");
    const { button, popup } = parts(page, "static-fruit");
    await button.click();
    await expect(popup).toBeVisible();
    await expectAligned(popup, button, {
      side: "bottom",
      offset: 4,
      align: "start",
      matchWidth: true,
    });
  });

  test("an input and the button stacked in a form are the same box", async ({
    page,
    gotoExample,
    expectAligned,
    expectSameBox,
  }) => {
    await gotoExample("combobox", "form");
    const input = page.locator("#order_name");
    const { button, popup } = parts(page, "order_fruit");
    await expect(input).toHaveAttribute("data-slot", "input");
    await expectSameBox(input, button);
    const [a, b] = [await input.boundingBox(), await button.boundingBox()];
    expect(Math.abs(a!.x - b!.x)).toBeLessThanOrEqual(1);
    expect(b!.height).toBeCloseTo(36, 0);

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
    expect(await box(button)).toEqual(await box(input));

    await button.click();
    await expect(popup).toBeVisible();
    await expectAligned(popup, button, {
      offset: 4,
      align: "start",
      matchWidth: true,
    });
  });

  test("Lucide chevrons-up-down on the button, check on the chosen item, shadcn's item box", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "static");
    const { button, option } = parts(page, "static-fruit");
    const icons = button.locator("svg");
    await expect(icons).toHaveCount(1);
    await expect(icons.locator("path").first()).toHaveAttribute(
      "d",
      "m7 15 5 5 5-5",
    );
    await expect(icons).toHaveClass(/opacity-50/);
    const markers = await button.evaluate((b) =>
      [b, ...b.querySelectorAll("*")].flatMap((e) =>
        ["::before", "::after", "::marker"]
          .map((p) => getComputedStyle(e, p).content)
          .filter((c) => c && c !== "none" && c !== "normal"),
      ),
    );
    expect(markers).toEqual([]);

    await button.click();
    await page.keyboard.press("ArrowDown");
    const item = option("Apple");
    await expect(item).toHaveAttribute("data-highlighted", "");
    const style = await item.evaluate((e) => {
      const s = getComputedStyle(e);
      const probe = document.createElement("div");
      probe.className = "bg-accent";
      document.body.append(probe);
      const accent = getComputedStyle(probe).backgroundColor;
      probe.remove();
      return {
        radius: s.borderTopLeftRadius,
        padding: [s.paddingTop, s.paddingInlineStart],
        background: s.backgroundColor,
        accent,
        outline: s.outlineStyle,
      };
    });
    expect(style.radius).toBe(corners.sm);
    expect(style.padding).toEqual(["6px", "8px"]);
    expect(style.background).toBe(style.accent);
    expect(style.outline).toBe("none");
  });
});

test.describe("server search (M0-03)", () => {
  test("replies that arrive out of order: the list ends on the last query", async ({
    page,
    gotoExample,
  }) => {
    // The example answers a shorter query later (600 ms per letter short of
    // five), so typed letter by letter the replies arrive newest first.
    await gotoExample("combobox", "server_search");
    const id = "search-town";
    const { el, button, search, status } = parts(page, id);
    await button.click();
    await expect(search).toBeFocused();
    for (const letter of "mbe") {
      await page.keyboard.type(letter);
      await page.waitForTimeout(350); // past the 250 ms debounce
    }
    await expect(el).toHaveAttribute("status", "loading");
    await expect(status).toHaveText("Loading");

    // The newest reply (for "mbe") lands first and is shown.
    await expect
      .poll(() => optionTexts(page, id), { timeout: 5000 })
      .toEqual(["Mbeya", "Njombe"]);
    await expect(el).toHaveAttribute("status", "idle");
    // Then the replies for "mb" and "m" land, and are dropped.
    await expect(page.locator("#search-replies")).toHaveText("3", {
      timeout: 5000,
    });
    await page.waitForTimeout(100);
    expect(await optionTexts(page, id)).toEqual(["Mbeya", "Njombe"]);
    expect(await seqState(page, id)).toEqual({
      sent: 3,
      applied: 3,
      dropped: 2,
    });
    await expect(page.locator("#search-searches")).toHaveText("3");
  });

  test("the debounce sends one search for a burst of typing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "server_search");
    const id = "search-town";
    const { button } = parts(page, id);
    await button.click();
    await page.keyboard.type("tabora", { delay: 30 });
    await expect
      .poll(() => optionTexts(page, id), { timeout: 5000 })
      .toEqual(["Tabora"]);
    await expect(page.locator("#search-searches")).toHaveText("1");
  });

  test("a search result is chosen with the keyboard and reaches on_change", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "server_search");
    const id = "search-town";
    const { el, button, shown } = parts(page, id);
    await button.click();
    await page.keyboard.type("moro", { delay: 30 });
    await expect
      .poll(() => optionTexts(page, id), { timeout: 5000 })
      .toEqual(["Morogoro"]);
    await expect.poll(() => highlighted(page, id)).toBe("Morogoro");
    await page.keyboard.press("Enter");
    await expect(button).toBeFocused();
    await expect(shown).toHaveText("Morogoro");
    expect(await valueOf(el)).toBe("morogoro");
    await expect(page.locator("#search-value")).toHaveText("morogoro");
    await expect(page.locator("#search-changes")).toHaveText("1");
  });

  test("no results and loading, in English", async ({ page, gotoExample }) => {
    await gotoExample("combobox", "server_search");
    const id = "search-town";
    const { button, empty, status } = parts(page, id);
    await button.click();
    await page.keyboard.type("q");
    await expect(status).toBeVisible();
    await expect(status).toHaveText("Loading");
    await expect(empty).toBeHidden();
    await expect(empty).toBeVisible({ timeout: 5000 });
    await expect(empty).toHaveText("No results");
    await expect(status).toBeHidden();
  });

  test("no results and loading, in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "server_search", { locale: "sw" });
    const id = "search-town";
    const { button, empty, status, search } = parts(page, id);
    await expect(button).toHaveText("Chagua mji");
    await button.click();
    await expect(search).toHaveAttribute("placeholder", "Tafuta miji…");
    await page.keyboard.type("q");
    await expect(status).toHaveText("Inapakia");
    await expect(empty).toBeVisible({ timeout: 5000 });
    await expect(empty).toHaveText("Hakuna matokeo");
    expect(await page.content()).not.toContain("No results");
  });
});

test.describe("server state", () => {
  test("a value set by the server shows its label, and is not sent back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("combobox", "server_search");
    const id = "search-town";
    const { el, button, shown } = parts(page, id);
    // Narrow the results first, so the server's value is not among them.
    await button.click();
    await page.keyboard.type("mbe", { delay: 30 });
    await expect
      .poll(() => optionTexts(page, id), { timeout: 5000 })
      .toEqual(["Mbeya", "Njombe"]);
    await page.keyboard.press("Escape");
    await expect(page.locator("#search-replies")).toHaveText("1");

    const before = await pushCount(page);
    await page.locator("#search-set-wete").click();
    await expect(page.locator("#search-value")).toHaveText("wete");
    await expect(shown).toHaveText("Wete");
    await expect.poll(() => valueOf(el)).toBe("wete");
    await page.waitForTimeout(300);
    // One push: the button's own click. No change event came back.
    expect(await pushCount(page)).toBe(before + 1);
    await expect(page.locator("#search-changes")).toHaveText("0");

    await page.locator("#search-clear").click();
    await expect.poll(() => valueOf(el)).toBeNull();
    await expect(shown).toHaveText("Select a town");
    await expect(button).toHaveAttribute("data-placeholder", "");
    await expect(page.locator("#search-changes")).toHaveText("0");
  });

  test("open across two server ticks, with the query, focus and ARIA kept", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    expectAligned,
  }) => {
    await gotoExample("combobox", "server_search");
    const id = "search-town";
    const { button, popup, search } = parts(page, id);
    await button.click();
    await page.keyboard.type("ki", { delay: 30 });
    await expect
      .poll(() => optionTexts(page, id), { timeout: 5000 })
      .toEqual(["Kibaha", "Kibondo", "Kigoma", "Kilosa", "Kilwa"]);
    await page.keyboard.press("ArrowDown");
    const before = await highlighted(page, id);

    await serverTickWhileOpen(page);

    await expect(popup).toBeVisible();
    await expect(search).toBeFocused();
    await expect(search).toHaveValue("ki");
    await expect(search).toHaveRole("combobox");
    await expect(search).toHaveAttribute("aria-expanded", "true");
    await expect(search).toHaveAttribute("aria-controls", `${id}-list`);
    await expect(button).toHaveAttribute("aria-expanded", "true");
    expect(await highlighted(page, id)).toBe(before);
    await expectAligned(popup, button, { offset: 4, matchWidth: true });
  });

  test("ARIA survives a reconnect", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("combobox", "server_search");
    await reconnect(page);
    await expectAria(page, "search-town");
  });

  test("ARIA survives a live navigation away and back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "server_search");
    await page.evaluate(() =>
      (window as any).liveSocket.js().navigate("/examples/combobox/static"),
    );
    await expect(page.locator("#static-fruit-trigger")).toBeVisible();
    await expect(page.locator("#search-town-trigger")).toHaveCount(0);
    await expectAria(page, "static-fruit");
    await page.goBack();
    await expect(page.locator("#search-town-trigger")).toBeVisible();
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await expectAria(page, "search-town");
    // And the server search still works on the remounted element.
    await parts(page, "search-town").button.click();
    await page.keyboard.type("moro", { delay: 30 });
    await expect
      .poll(() => optionTexts(page, "search-town"), { timeout: 5000 })
      .toEqual(["Morogoro"]);
  });
});

test.describe("forms", () => {
  test("an option with an empty value: shown, sent, and set by the server", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "filter");
    const { el, button, shown, option } = parts(page, "filter-town");
    const chosen = page.locator("#filter-chosen");
    await expect(shown).toHaveText("All towns");
    await button.click();
    await option("Moshi").click();
    await expect(chosen).toHaveText('"moshi"');
    await button.click();
    await option("All towns").click();
    await expect(shown).toHaveText("All towns");
    await expect(chosen).toHaveText('""');

    await button.click();
    await option("Moshi").click();
    await expect(chosen).toHaveText('"moshi"');
    await page.locator("#filter-reset").click();
    await expect(shown).toHaveText("All towns");
    await expect.poll(() => el.evaluate((e: any) => e.value)).toBe("");
    await button.click();
    await expect(option("All towns")).toHaveAttribute("aria-selected", "true");
  });

  test("inside a field: label, description, and errors only after use", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "form");
    const id = "order_fruit";
    const { button, search } = parts(page, id);
    await expect(button).toHaveAttribute(
      "aria-describedby",
      `${id}-description`,
    );
    await expect(button).not.toHaveAttribute("aria-invalid", /.*/);
    await expect(page.locator(`#${id}-error`)).toHaveCount(0);
    await button.click();
    await expect(search).toHaveAccessibleName("Favourite fruit");
    await page.keyboard.press("Escape");

    // Submitting with nothing chosen shows the error on the button.
    await page.getByRole("button", { name: "Save" }).click();
    await expect(page.locator(`#${id}-error`)).toBeVisible();
    await expect(button).toHaveAttribute("aria-invalid", "true");
    await expect(button).toHaveAttribute(
      "aria-describedby",
      `${id}-description ${id}-error`,
    );
    const border = await button.evaluate(
      (b) => getComputedStyle(b).borderTopColor,
    );
    const destructive = await page.evaluate(() => {
      const probe = document.createElement("div");
      probe.style.border = "1px solid var(--destructive)";
      document.body.append(probe);
      const c = getComputedStyle(probe).borderTopColor;
      probe.remove();
      return c;
    });
    expect(border).toBe(destructive);

    // Choosing a value clears the error, without mounting the combobox again.
    const rootId = await page
      .locator('[data-moja-id="order_fruit"]')
      .getAttribute("id");
    await button.click();
    await parts(page, id).option("Orange").click();
    await expect(page.locator("#order-chosen")).toHaveText("orange");
    await expect(page.locator(`#${id}-error`)).toHaveCount(0);
    await expect(button).not.toHaveAttribute("aria-invalid", /.*/);
    await expect(button).toHaveAttribute(
      "aria-describedby",
      `${id}-description`,
    );
    expect(
      await page.locator('[data-moja-id="order_fruit"]').getAttribute("id"),
    ).toBe(rootId);
    await expect(button).toBeFocused();
  });

  test("the search text and the focus survive patches; typing never reaches phx-change", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    pushCount,
  }) => {
    await gotoExample("combobox", "form");
    const id = "order_fruit";
    const { button, search, popup } = parts(page, id);
    // A change in another field patches the form.
    await page.locator("#order_name").fill("Asha");
    await expect(page.locator("#order_name")).toHaveValue("Asha");
    await button.click();
    const before = await pushCount(page);
    await page.keyboard.type("an", { delay: 30 });
    await serverTickWhileOpen(page);
    await expect(popup).toBeVisible();
    await expect(search).toBeFocused();
    await expect(search).toHaveValue("an");
    expect(await pushCount(page)).toBe(before);
    await expect
      .poll(() => optionTexts(page, id))
      .toEqual(["Banana", "Mango", "Orange"]);
  });

  test("a choice reaches phx-change and submits with the form", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "form");
    const { button, option } = parts(page, "order_fruit");
    await button.click();
    await option("Banana").click();
    await expect(page.locator("#order-chosen")).toHaveText("banana");
    const submitted = await page.evaluate(() =>
      new FormData(
        document.getElementById("order-form") as HTMLFormElement,
      ).get("order[fruit]"),
    );
    expect(submitted).toBe("banana");
    await page.getByRole("button", { name: "Save" }).click();
    await expect(page.locator("#order-saved")).toHaveText("banana");
  });

  for (const pause of [0, 60, 120])
    test(`pressed again ${pause} ms after a choice, the field has the focus`, async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("combobox", "form");
      const { button, search, popup, option } = parts(page, "order_fruit");
      await button.click();
      await option("Banana").evaluate(async (el, pause) => {
        (el as HTMLElement).click();
        await new Promise((go) => setTimeout(go, pause));
        document.getElementById("order_fruit-trigger")!.click();
      }, pause);
      await expect(popup).toBeVisible();
      await expect(search).toBeFocused();
      await page.keyboard.type("man");
      await expect(search).toHaveValue("man");
    });

  test("the value is kept after a reconnect and sent to the new process", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("combobox", "form");
    const { el, button, option, shown } = parts(page, "order_fruit");
    await button.click();
    await option("Pineapple").click();
    await expect(page.locator("#order-chosen")).toHaveText("pineapple");

    await reconnect(page);

    await expect(shown).toHaveText("Pineapple");
    expect(await valueOf(el)).toBe("pineapple");
    await expect(page.locator("#order-chosen")).toHaveText("pineapple");
    await expectAria(page, "order_fruit");
  });
});

test.describe("multiple", () => {
  test("choosing toggles values, keeps the list open, and reaches the server", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "multiple");
    const id = "multiple-fruit";
    const { el, button, popup, shown, option } = parts(page, id);
    await expect(shown).toHaveText("Mango");
    expect(await valueOf(el)).toEqual(["mango"]);
    await button.click();
    await option("Apple").click();
    await expect(popup).toBeVisible();
    await expect(page.locator("#multiple-value")).toHaveText("mango, apple");
    await expect(shown).toHaveText("Mango, Apple");
    await page.keyboard.type("ban");
    await page.keyboard.press("Enter");
    await expect(page.locator("#multiple-value")).toHaveText(
      "mango, apple, banana",
    );
    await option("Mango").click();
    await expect(page.locator("#multiple-value")).toHaveText("apple, banana");
    await page.keyboard.press("Escape");
    await expect(popup).toBeHidden();
    await expect(shown).toHaveText("Apple, Banana");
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
        test.slow();
        await gotoExample("combobox", example, { theme });
        await axeCheck(page);
        await page.locator("ui-combobox-trigger > button").first().click();
        await expect(page.getByRole("listbox")).toBeVisible();
        await axeCheck(page);
      });
    }
  }
});

test.describe("typed into directly", () => {
  test("typing filters, the first match is marked, Enter takes it; ticks, the server and a reconnect", async ({
    page,
    gotoExample,
    pushCount,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("combobox", "typed");
    const { search, popup, option } = parts(page, "typed-town");
    const value = page.locator("#typed-town-value");
    await expect(search).toHaveValue("Arusha");
    await expect(page.getByRole("combobox", { name: "Town" })).toBeVisible();
    await search.fill("m");
    await expect(popup).toBeVisible();
    await expect(option("Mbeya")).toBeVisible();
    await expect(option("Tanga")).toBeHidden();
    await serverTickWhileOpen(page);
    await expect(search).toHaveValue("m");
    await expect(search).toBeFocused();
    await search.fill("mor");
    await page.keyboard.press("Enter");
    await expect(value).toHaveText("morogoro");
    await expect(search).toHaveValue("Morogoro");
    await expect(popup).toBeHidden();
    await expect(search).toBeFocused();

    const before = await pushCount(page);
    await page.locator("#typed-town-home").click();
    await expect(search).toHaveValue("Mwanza");
    expect(await pushCount(page)).toBe(before + 1); // the click alone

    await page.locator("#typed-town-clear").click();
    await expect(value).toHaveText("-");
    await expect(search).toHaveValue("");
    await expect(search).toBeFocused();
    await expect(page.locator("#typed-town-clear")).toBeHidden();
    await reconnect(page);
    await expect(search).toHaveAttribute("role", "combobox");
  });

  test("the list is as wide as the field and opens from its arrow", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("combobox", "typed");
    await page.locator("#typed-town-trigger").click();
    await expectAligned(
      page.locator("#typed-town-content"),
      page.locator("#typed-town-box"),
      {
        side: "bottom",
        offset: 4,
        matchWidth: true,
      },
    );
  });

  test("chips: named for what they show, removed by their button and by Backspace", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "chips", { locale: "sw" });
    const value = page.locator("#chips-value");
    const chips = page.locator("ui-combobox-chip");
    const { search, option, popup } = parts(page, "chips-languages");
    await expect(chips).toHaveText(["Kiswahili", "Kiingereza"]);
    await search.click();
    await option("Kifaransa").click();
    await expect(value).toHaveText("swahili,english,french");
    await expect(popup).toBeVisible();
    await page
      .getByRole("button", { name: "Ondoa Kiingereza", includeHidden: true })
      .click();
    await expect(value).toHaveText("swahili,french");
    await search.focus();
    await page.keyboard.press("Backspace");
    await expect(value).toHaveText("swahili");
    await expect(chips).toHaveText(["Kiswahili"]);
  });

  test("clear on a button: the placeholder comes back and the focus stays", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "clear");
    const { shown, button } = parts(page, "clear-interval");
    await expect(shown).toHaveText("Every month");
    await page.getByRole("button", { name: "Clear selection" }).click();
    await expect(shown).toHaveText("Does not repeat");
    await expect(page.locator("#clear-value")).toHaveText("-");
    await expect(button).toBeFocused();
  });

  test("options with more than text: matched by keyword, shown by label", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "people");
    const { button, search, shown, options } = parts(page, "people-assignee");
    await button.click();
    await search.fill("jsalim");
    await expect(options.filter({ visible: true })).toHaveCount(1);
    await page.keyboard.press("Enter");
    await expect(shown).toHaveText("Juma Salim");
  });

  test("the first match is marked only when asked", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("combobox", "auto_highlight");
    await page.locator("#highlight-on-search").fill("t");
    await expect.poll(() => highlighted(page, "highlight-on")).toBe("Tea");
    await page.keyboard.press("Escape");
    await page.locator("#highlight-off-search").fill("t");
    await expect(page.locator("#highlight-off-content")).toBeVisible();
    expect(await highlighted(page, "highlight-off")).toBeNull();
  });

  test("axe, open, in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.setTimeout(60_000);
    await forEachTheme(async (theme) => {
      for (const [example, open] of [
        ["typed", "#typed-town-search"],
        ["chips", "#chips-languages-search"],
        ["people", "#people-assignee-trigger"],
        ["clear", "#clear-interval-trigger"],
      ]) {
        await gotoExample("combobox", example, { theme });
        await axeCheck(page);
        await page.locator(open).click();
        await expect(page.locator("ui-combobox-content")).toBeVisible();
        await axeCheck(page);
      }
    });
  });
});
