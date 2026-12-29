// Checkbox (M2-01), in the browser: Space toggles the native box, the label
// toggles it, a click and a keyboard Tab show the focus outline, the box is
// shadcn's size and radius, the tick and dash show, a form sends false for an
// unchecked box, the server-owned indeterminate state follows the server, and
// every example passes axe in both themes.
import { test, expect, corners } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to checkboxes, radios,
// buttons and the like with Option+Tab, because "Press Tab to highlight each
// item" is off by default. Elsewhere it is plain Tab.
const macWebkit = () =>
  test.info().project.name === "webkit" && process.platform === "darwin";
const tab = (shift = false) =>
  `${macWebkit() ? "Alt+" : ""}${shift ? "Shift+" : ""}Tab`;

const EXAMPLES = ["basic", "disabled", "with_field", "indeterminate"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`checkbox/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("checkbox", example, { theme });
        await expect(
          page.locator("input[type=checkbox]").first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("keyboard and pointer", () => {
  test("Space toggles the box, and focus stays on it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "basic");
    const box = page.locator("#example-terms");
    await box.focus();
    await expect(box).not.toBeChecked();
    await page.keyboard.press("Space");
    await expect(box).toBeChecked();
    await expect(box).toBeFocused();
    await page.keyboard.press("Space");
    await expect(box).not.toBeChecked();
  });

  test("Tab reaches the box and draws the 2 px outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "basic");
    await page.keyboard.press(tab());
    const box = page.locator("#example-terms");
    await expect(box).toBeFocused();
    const outline = await box.evaluate((el) => {
      const s = getComputedStyle(el);
      return { width: s.outlineWidth, style: s.outlineStyle };
    });
    expect(outline).toEqual({ width: "2px", style: "solid" });
  });

  test("clicking the label toggles the box", async ({ page, gotoExample }) => {
    await gotoExample("checkbox", "basic");
    const box = page.locator("#example-terms");
    await page.getByText("Accept terms and conditions").click();
    await expect(box).toBeChecked();
  });

  test("the accessible name is the label's text, and the role is checkbox", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "basic");
    const box = page.getByRole("checkbox", {
      name: "Accept terms and conditions",
    });
    await expect(box).toBeVisible();
    await expect(box).not.toBeChecked();
  });

  test("a disabled box cannot be toggled", async ({ page, gotoExample }) => {
    await gotoExample("checkbox", "disabled");
    const off = page.locator("#example-off");
    await expect(off).toBeDisabled();
    await off.click({ force: true });
    await expect(off).not.toBeChecked();
    await expect(page.locator("#example-on")).toBeChecked();
  });
});

test.describe("shadcn's box", () => {
  test("is 16 px square, rounded-xs, 1 px bordered, with a visible tick", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "basic");
    const style = await page.locator("#example-news").evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        width: s.width,
        height: s.height,
        radius: s.borderTopLeftRadius,
        border: s.borderTopWidth,
        appearance: s.appearance,
      };
    });
    expect(style).toEqual({
      width: "16px",
      height: "16px",
      radius: corners.xs,
      border: "1px",
      appearance: "none",
    });
    // The checked box shows the tick; the unchecked one hides it.
    const tick = (id: string) => page.locator(`#${id} ~ svg`);
    await expect(tick("example-news")).toBeVisible();
    await expect(tick("example-terms")).toBeHidden();
    // Once checked it is drawn to its end.
    await page.locator("#example-terms").check();
    await expect(tick("example-terms")).toBeVisible();
    await expect(tick("example-terms")).toHaveCSS("stroke-dashoffset", "0px");
  });

  test("a check draws the tick, and under reduced motion it is simply there", async ({
    page,
    gotoExample,
  }) => {
    const drawn = () =>
      page.locator("#example-terms").evaluate((el) => {
        const tick = el.parentElement!.querySelector("svg")!;
        getComputedStyle(tick).strokeDashoffset;
        (el as HTMLElement).click();
        getComputedStyle(tick).strokeDashoffset;
        return tick
          .getAnimations()
          .map((a) => (a as CSSTransition).transitionProperty)
          .includes("stroke-dashoffset");
      });
    await gotoExample("checkbox", "basic");
    expect(await drawn()).toBe(true);
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("checkbox", "basic");
    expect(await drawn()).toBe(false);
  });

  test("a checked box is filled with the primary colour", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "basic");
    const [checked, unchecked] = await Promise.all(
      ["example-news", "example-terms"].map((id) =>
        page
          .locator(`#${id}`)
          .evaluate((el) => getComputedStyle(el).backgroundColor),
      ),
    );
    expect(checked).not.toBe(unchecked);
    expect(checked).not.toBe("rgba(0, 0, 0, 0)");
  });
});

test.describe("forms", () => {
  test("an unchecked box still sends false, a checked box sends true", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "basic");
    const sent = () =>
      page.evaluate(() => {
        const form = document.createElement("form");
        const root = document.querySelector("#example") as HTMLElement;
        root
          .querySelectorAll("input")
          .forEach((i) => form.appendChild(i.cloneNode()));
        // Clone loses `checked` state set by the user: copy it.
        const originals = root.querySelectorAll("input");
        form.querySelectorAll("input").forEach((c, i) => {
          (c as HTMLInputElement).checked = (
            originals[i] as HTMLInputElement
          ).checked;
        });
        return [...new FormData(form).entries()];
      });
    // terms: unchecked, news: checked.
    const before = await sent();
    expect(before).toContainEqual(["terms", "false"]);
    expect(before).toContainEqual(["news", "false"]);
    expect(before).toContainEqual(["news", "true"]);
    await page.locator("#example-terms").check();
    expect(await sent()).toContainEqual(["terms", "true"]);
  });
});

test.describe("in a field", () => {
  test("the label, the description and the error are wired to the box", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "with_field");
    const box = page.locator("#example-terms");
    await expect(box).toHaveAttribute("aria-invalid", "true");
    await expect(box).toHaveAccessibleName("Accept terms and conditions");
    await expect(box).toHaveAccessibleDescription(
      /You can read them at any time\.\s*You must accept the terms\./,
    );
    await expect(page.locator("#example-terms-error")).toHaveAttribute(
      "role",
      "alert",
    );
    // The box comes first in a horizontal field, as in shadcn.
    const boxX = (await box.boundingBox())!.x;
    const labelX = (await page.locator("#example-terms-label").boundingBox())!
      .x;
    expect(boxX).toBeLessThan(labelX);
  });

  test("the error border shows on the invalid box", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "with_field");
    const colour = (id: string) =>
      page
        .locator(`#${id}`)
        .evaluate((el) => getComputedStyle(el).borderTopColor);
    expect(await colour("example-terms")).not.toBe(
      await colour("example-news"),
    );
  });
});

test.describe("indeterminate (server-owned)", () => {
  test("starts mixed, is described as partly selected, and shows a dash", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "indeterminate");
    const all = page.locator("#example-all");
    await expect(all).toHaveAttribute("data-indeterminate", "true");
    await expect(all).toHaveAccessibleDescription("Partly selected");
    await expect(page.locator("#example-all ~ svg")).toBeVisible();
    await expect(page.locator("#example-tue")).toBeChecked();
  });

  test("clicking the top box asks the server: everything is picked, then nothing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "indeterminate");
    const all = page.locator("#example-all");
    await all.click();
    await expect(page.locator("#example-mon")).toBeChecked();
    await expect(page.locator("#example-wed")).toBeChecked();
    await expect(all).toBeChecked();
    await expect(all).not.toHaveAttribute("data-indeterminate", "true");
    await all.click();
    await expect(page.locator("#example-mon")).not.toBeChecked();
    await expect(all).not.toBeChecked();
  });

  test("picking one row makes the top box mixed again", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkbox", "indeterminate");
    const all = page.locator("#example-all");
    await page.locator("#example-tue").uncheck();
    await expect(all).not.toBeChecked();
    await expect(all).not.toHaveAttribute("data-indeterminate", "true");
    await page.locator("#example-mon").check();
    await expect(all).toHaveAttribute("data-indeterminate", "true");
  });
});

test("checkbox/sizes passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("checkbox", "sizes", { theme });
    await axeCheck(page);
  });
});

test("sizes and tones: the box and its colour", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("checkbox", "sizes");
  for (const [id, size] of [
    ["example-small", 14],
    ["example-done", 16],
    ["example-delete", 20],
  ] as const) {
    const box = (await page.locator(`#${id}`).boundingBox())!;
    expect(box.width).toBe(size);
    expect(box.height).toBe(size);
  }
  const ground = (id: string) =>
    page
      .locator(`#${id}`)
      .evaluate((el) => getComputedStyle(el).backgroundColor);
  expect(await ground("example-done")).not.toBe(await ground("example-small"));
  expect(await ground("example-delete")).not.toBe(await ground("example-done"));
});
