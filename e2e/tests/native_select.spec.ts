// Native select (M2-01), in the browser: the platform's own <select>, so the
// keyboard and the list are the browser's; the box is the input's box, the
// chevron is Lucide, and axe passes in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "disabled", "with_field", "groups"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`native_select/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("native_select", example, { theme });
        await expect(page.getByRole("combobox").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("the same box as an input", () => {
  test("a select and an input stacked in a field are the same box", async ({
    page,
    gotoExample,
    expectSameBox,
  }) => {
    await gotoExample("native_select", "with_field");
    const input = page.locator("#example-name");
    const select = page.locator("#example-home");
    await expect(input).toHaveAttribute("data-slot", "input");
    await expect(select).toHaveAttribute("data-slot", "native-select");
    await expectSameBox(input, select);
    const [a, b] = [await input.boundingBox(), await select.boundingBox()];
    expect(Math.abs(a!.x - b!.x)).toBeLessThanOrEqual(1);
    expect(b!.height).toBeCloseTo(36, 0);
    const look = (l: ReturnType<typeof page.locator>) =>
      l.evaluate((e) => {
        const s = getComputedStyle(e);
        return [s.borderTopLeftRadius, s.borderTopWidth, s.borderTopColor, s.paddingInlineStart];
      });
    expect(await look(select)).toEqual(await look(input));
  });

  test("the small select is 32 px high", async ({ page, gotoExample }) => {
    await gotoExample("native_select", "basic");
    expect((await page.locator("#example-small").boundingBox())!.height).toBeCloseTo(32, 0);
    expect((await page.locator("#example-fruit").boundingBox())!.height).toBeCloseTo(36, 0);
  });

  test("the browser's arrow is gone and Lucide's chevron sits at the end", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("native_select", "basic");
    const select = page.locator("#example-fruit");
    expect(await select.evaluate((el) => getComputedStyle(el).appearance)).toBe("none");
    const chevron = page.locator("#example-fruit ~ svg").first();
    await expect(chevron).toBeVisible();
    const s = (await select.boundingBox())!;
    const c = (await chevron.boundingBox())!;
    expect(s.x + s.width - (c.x + c.width)).toBeGreaterThan(8);
    expect(s.x + s.width - (c.x + c.width)).toBeLessThan(20);
    // The chevron does not catch clicks meant for the select.
    expect(await chevron.evaluate((el) => getComputedStyle(el).pointerEvents)).toBe("none");
  });
});

test.describe("keyboard", () => {
  test("is a combobox named by its label, and selectOption chooses", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("native_select", "basic");
    const select = page.getByRole("combobox", { name: "Fruit", exact: true });
    await expect(select).toHaveValue("");
    await select.selectOption("banana");
    await expect(select).toHaveValue("banana");
  });

  test("typing a letter picks the matching option", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("native_select", "basic");
    const select = page.locator("#example-fruit");
    await select.focus();
    await page.keyboard.press("b");
    await expect(select).toHaveValue("banana");
  });

  test("Tab reaches the select and draws the 2 px outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("native_select", "basic");
    await page.keyboard.press("Tab");
    const select = page.locator("#example-fruit");
    await expect(select).toBeFocused();
    expect(
      await select.evaluate((el) => {
        const s = getComputedStyle(el);
        return { width: s.outlineWidth, style: s.outlineStyle };
      }),
    ).toEqual({ width: "2px", style: "solid" });
  });

  test("a disabled select cannot be changed", async ({ page, gotoExample }) => {
    await gotoExample("native_select", "disabled");
    const select = page.locator("#example-labelled");
    await expect(select).toBeDisabled();
    await expect(select).toHaveValue("banana");
    await expect(page.locator("#example-labelled").locator("xpath=..")).toHaveCSS(
      "opacity",
      "0.5",
    );
  });
});

test.describe("groups", () => {
  test("optgroups name their options, and a disabled option cannot be chosen", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("native_select", "groups");
    const select = page.locator("#example-parts");
    expect(await select.locator("optgroup").evaluateAll((g) => g.map((e) => (e as HTMLOptGroupElement).label))).toEqual(["Fruit", "Vegetables"]);
    await expect(select.locator("option[value=banana]")).toBeDisabled();
    await select.selectOption("carrot");
    await expect(select).toHaveValue("carrot");
    // The options built from a grouped options list have their groups too.
    expect(await page.locator("#example-options optgroup").count()).toBeGreaterThan(0);
  });
});

test.describe("forms", () => {
  test("the chosen option is what the form sends", async ({ page, gotoExample }) => {
    await gotoExample("native_select", "basic");
    await page.locator("#example-fruit").selectOption("banana");
    const sent = await page.evaluate(() => {
      const form = document.createElement("form");
      form.appendChild(document.querySelector("#example-fruit")!.cloneNode(true));
      const clone = form.querySelector("select") as HTMLSelectElement;
      clone.value = (document.querySelector("#example-fruit") as HTMLSelectElement).value;
      return [...new FormData(form).entries()];
    });
    expect(sent).toEqual([["fruit", "banana"]]);
  });
});

test.describe("in a field", () => {
  test("the label, the description and the error are wired to the select", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("native_select", "with_field");
    const home = page.getByRole("combobox", { name: "Home country" });
    await expect(home).toHaveAccessibleDescription("Where you live now.");
    await expect(home).toHaveValue("tz");
    await expect(home).not.toHaveAttribute("aria-invalid", "true");
    const work = page.getByRole("combobox", { name: "Work country" });
    await expect(work).toHaveAttribute("aria-invalid", "true");
    await expect(work).toHaveAccessibleDescription("Choose a country.");
  });
});

test("native_select/looks passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("native_select", "looks", { theme });
    await axeCheck(page);
  });
});
