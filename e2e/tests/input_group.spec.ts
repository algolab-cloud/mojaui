// Input group (M2-01), in the browser: the group is the same box as an input,
// the focus ring is on the group, addons sit around the field, buttons work,
// and axe passes in both themes.
import { test, expect } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to checkboxes, radios,
// buttons and the like with Option+Tab, because "Press Tab to highlight each
// item" is off by default. Elsewhere it is plain Tab.
const macWebkit = () =>
  test.info().project.name === "webkit" && process.platform === "darwin";
const tab = (shift = false) =>
  `${macWebkit() ? "Alt+" : ""}${shift ? "Shift+" : ""}Tab`;

const EXAMPLES = ["basic", "disabled", "with_field", "addons"] as const;

// A shadow that paints nothing: "none", or only zero-size, transparent layers.
const paintsNothing = (shadow: string) =>
  shadow === "none" ||
  shadow
    .split(/,(?![^()]*\))/)
    .every((layer) => /(^|\s)0px 0px 0px 0px/.test(layer.trim()));

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`input_group/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("input_group", example, { theme });
        await expect(page.locator("[data-slot=input-group]").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("the same box as an input", () => {
  test("a group and an input stacked in a field are the same box", async ({
    page,
    gotoExample,
    expectSameBox,
  }) => {
    await gotoExample("input_group", "with_field");
    const input = page.locator("#example-name");
    const group = page.locator("[data-slot=input-group]").first();
    await expect(input).toHaveAttribute("data-slot", "input");
    await expectSameBox(input, group);
    const [a, b] = [await input.boundingBox(), await group.boundingBox()];
    expect(Math.abs(a!.x - b!.x)).toBeLessThanOrEqual(1);
    expect(b!.height).toBeCloseTo(36, 0);
    const look = (l: ReturnType<typeof page.locator>) =>
      l.evaluate((e) => {
        const s = getComputedStyle(e);
        return [s.borderTopLeftRadius, s.borderTopWidth, s.borderTopColor];
      });
    expect(await look(group)).toEqual(await look(input));
  });

  test("the field inside the group has no border or shadow of its own", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "basic");
    const style = await page.locator("#example-search").evaluate((el) => {
      const s = getComputedStyle(el);
      return { border: s.borderTopWidth, shadow: s.boxShadow, bg: s.backgroundColor };
    });
    expect(style.border).toBe("0px");
    expect(paintsNothing(style.shadow)).toBe(true);
    expect(style.bg).toBe("rgba(0, 0, 0, 0)");
  });

  test("addons sit at the start and the end, inside the group", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "basic");
    const group = page.locator("[data-slot=input-group]").first();
    const g = (await group.boundingBox())!;
    const icon = (await group.locator("[data-slot=input-group-addon]").first().boundingBox())!;
    const field = (await page.locator("#example-search").boundingBox())!;
    const end = (await group.locator("[data-slot=input-group-addon]").last().boundingBox())!;
    expect(icon.x).toBeGreaterThanOrEqual(g.x);
    expect(icon.x + icon.width).toBeLessThanOrEqual(field.x + 1);
    expect(end.x).toBeGreaterThanOrEqual(field.x + field.width - 1);
    expect(end.x + end.width).toBeLessThanOrEqual(g.x + g.width + 1);
  });
});

test.describe("focus", () => {
  test("focusing the field draws the inset ring on the group, not the field", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "basic");
    await page.keyboard.press("Tab");
    const field = page.locator("#example-search");
    await expect(field).toBeFocused();
    const group = page.locator("[data-slot=input-group]").first();
    const g = await group.evaluate((el) => {
      const s = getComputedStyle(el);
      return { shadow: s.boxShadow, outline: s.outlineStyle };
    });
    expect(g.shadow).toContain("inset");
    expect(g.shadow).toContain("1.5px");
    expect(g.outline).toBe("none");
    const f = await field.evaluate((el) => {
      const s = getComputedStyle(el);
      return { shadow: s.boxShadow, outline: s.outlineStyle };
    });
    expect(f.outline).toBe("none");
    expect(paintsNothing(f.shadow)).toBe(true);
  });

  test("typing goes into the field, and Tab goes on to the next one", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "basic");
    await page.locator("#example-search").click();
    await page.keyboard.type("moja");
    await expect(page.locator("#example-search")).toHaveValue("moja");
    await page.keyboard.press("Tab");
    await expect(page.locator("#example-site")).toBeFocused();
  });
});

test.describe("buttons and addons", () => {
  test("a button in an addon is reached by Tab and shows its own focus outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "addons");
    const copy = page.getByRole("button", { name: "Copy the link" });
    await expect(copy).toBeVisible();
    await page.locator("#example-link").focus();
    await page.keyboard.press(tab());
    await expect(copy).toBeFocused();
    // The button's own focus ring shows, and the group's ring does not.
    expect(
      await copy.evaluate((el) => getComputedStyle(el).outlineStyle),
    ).toBe("solid");
    const group = page.locator("[data-slot=input-group]").first();
    expect((await group.evaluate((el) => getComputedStyle(el).boxShadow))).not.toContain("1.5px");
  });

  test("a text addon, an icon addon and a block-end addon are all there", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "addons");
    await expect(page.getByRole("button", { name: "Apply" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Send" })).toBeVisible();
    await expect(page.getByText("0 of 200")).toBeVisible();
    // The textarea group is taller than a one-line group, with the addon below the field.
    const area = (await page.locator("#example-message").boundingBox())!;
    const send = (await page.getByRole("button", { name: "Send" }).boundingBox())!;
    expect(send.y).toBeGreaterThanOrEqual(area.y + area.height - 1);
  });

  test("a disabled group cannot be typed in or pressed", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "disabled");
    await expect(page.locator("#example-search")).toBeDisabled();
    await expect(page.getByRole("button", { name: "Go" })).toBeDisabled();
  });
});

test.describe("in a field", () => {
  test("the label, description and error are wired to the field in the group", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("input_group", "with_field");
    const site = page.getByRole("textbox", { name: "Website" });
    await expect(site).toHaveAccessibleDescription("Without the https://");
    const handle = page.getByRole("textbox", { name: "Handle" });
    await expect(handle).toHaveAttribute("aria-invalid", "true");
    await expect(handle).toHaveAccessibleDescription("That address is taken.");
    // The group shows the error border.
    const groups = page.locator("[data-slot=input-group]");
    const border = (i: number) =>
      groups.nth(i).evaluate((el) => getComputedStyle(el).borderTopColor);
    expect(await border(1)).not.toBe(await border(0));
  });
});
