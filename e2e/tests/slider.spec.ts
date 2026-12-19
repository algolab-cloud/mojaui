// Slider (M2-01), in the browser: a native range input, so the arrow keys, Home,
// End and Page keys move it; the server shows its value after phx-change; the
// 16 px thumb and 6 px track are drawn; every example passes axe in both themes.
import { test, expect } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to checkboxes, radios,
// buttons and the like with Option+Tab, because "Press Tab to highlight each
// item" is off by default. Elsewhere it is plain Tab.
const macWebkit = () =>
  test.info().project.name === "webkit" && process.platform === "darwin";
const tab = (shift = false) =>
  `${macWebkit() ? "Alt+" : ""}${shift ? "Shift+" : ""}Tab`;

const EXAMPLES = ["basic", "disabled", "with_field", "range"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`slider/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("slider", example, { theme });
        await expect(page.getByRole("slider").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

const valueOf = (page: import("@playwright/test").Page, id: string) =>
  page.locator(`#${id}`).evaluate((el: HTMLInputElement) => Number(el.value));

test.describe("keyboard (APG slider)", () => {
  test("is a slider with a name, a value and a range", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "basic");
    const slider = page.getByRole("slider", { name: "Volume" });
    await expect(slider).toHaveValue("50");
    await expect(slider).toHaveAttribute("min", "0");
    await expect(slider).toHaveAttribute("max", "100");
  });

  test("the arrow keys move the thumb by one step", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "basic");
    const slider = page.locator("#example-volume");
    await slider.focus();
    await page.keyboard.press("ArrowRight");
    expect(await valueOf(page, "example-volume")).toBe(51);
    await page.keyboard.press("ArrowUp");
    expect(await valueOf(page, "example-volume")).toBe(52);
    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowDown");
    expect(await valueOf(page, "example-volume")).toBe(50);
  });

  test("the step attribute sets the size of a move", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "basic");
    await page.locator("#example-steps").focus();
    await page.keyboard.press("ArrowRight");
    expect(await valueOf(page, "example-steps")).toBe(50);
  });

  test("Home and End jump to the ends", async ({ page, gotoExample }) => {
    await gotoExample("slider", "basic");
    await page.locator("#example-volume").focus();
    await page.keyboard.press("End");
    expect(await valueOf(page, "example-volume")).toBe(100);
    await page.keyboard.press("Home");
    expect(await valueOf(page, "example-volume")).toBe(0);
  });

  test("PageUp raises it by a larger step", async ({ page, gotoExample }) => {
    await gotoExample("slider", "basic");
    await page.locator("#example-volume").focus();
    await page.keyboard.press("PageUp");
    expect(await valueOf(page, "example-volume")).toBeGreaterThan(51);
  });

  test("Tab reaches the slider and draws the 2 px outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "basic");
    await page.keyboard.press(tab());
    const slider = page.locator("#example-volume");
    await expect(slider).toBeFocused();
    expect(
      await slider.evaluate((el) => {
        const s = getComputedStyle(el);
        return { width: s.outlineWidth, style: s.outlineStyle };
      }),
    ).toEqual({ width: "2px", style: "solid" });
  });

  test("a disabled slider cannot be moved", async ({ page, gotoExample }) => {
    await gotoExample("slider", "disabled");
    const slider = page.locator("#example-volume");
    await expect(slider).toBeDisabled();
    await slider.focus({ timeout: 500 }).catch(() => {});
    await page.keyboard.press("ArrowRight");
    expect(await valueOf(page, "example-volume")).toBe(40);
  });

  test("a click on the track moves the thumb there", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "basic");
    const slider = page.locator("#example-volume");
    const box = (await slider.boundingBox())!;
    await page.mouse.click(box.x + box.width * 0.9, box.y + box.height / 2);
    expect(await valueOf(page, "example-volume")).toBeGreaterThan(80);
  });
});

test.describe("the server shows the value", () => {
  test("a move sends phx-change and the output follows", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "range");
    const output = page.locator("#example-output");
    await expect(output).toHaveText("250");
    await page.locator("#example-budget").focus();
    await page.keyboard.press("ArrowRight");
    await expect(output).toHaveText("260");
    await page.keyboard.press("End");
    await expect(output).toHaveText("500");
    await page.keyboard.press("Home");
    await expect(output).toHaveText("0");
  });

  test("the output is tied to the slider", async ({ page, gotoExample }) => {
    await gotoExample("slider", "range");
    await expect(page.locator("#example-output")).toHaveAttribute(
      "for",
      "example-budget",
    );
    await expect(page.getByRole("slider", { name: "Budget" })).toBeVisible();
  });

  test("the filled part of the track follows the server's value", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "range");
    const slider = page.locator("#example-budget");
    const fraction = () =>
      slider.evaluate((el) =>
        parseFloat(getComputedStyle(el).getPropertyValue("--moja-slider-fraction")),
      );
    expect(await fraction()).toBeCloseTo(0.5, 2);
    await slider.focus();
    await page.keyboard.press("End");
    await expect.poll(fraction).toBeCloseTo(1, 2);
    await page.keyboard.press("Home");
    await expect.poll(fraction).toBeCloseTo(0, 2);
  });
});

test.describe("shadcn's slider", () => {
  test("is 16 px high and as wide as its column", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "basic");
    const style = await page.locator("#example-volume").evaluate((el) => {
      const s = getComputedStyle(el);
      return { height: s.height, appearance: s.appearance, cursor: s.cursor };
    });
    expect(style.height).toBe("16px");
    expect(style.appearance).toBe("none");
    const box = (await page.locator("#example-volume").boundingBox())!;
    expect(box.width).toBeGreaterThan(300);
  });
});

test.describe("in a field", () => {
  test("the label, the description and the error are wired to the slider", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "with_field");
    const volume = page.getByRole("slider", { name: "Volume" });
    await expect(volume).toHaveAccessibleDescription("How loud the alarm rings.");
    await expect(volume).not.toHaveAttribute("aria-invalid", "true");
    const radius = page.getByRole("slider", { name: "Search radius" });
    await expect(radius).toHaveAttribute("aria-invalid", "true");
    await expect(radius).toHaveAccessibleDescription("Pick at least 20.");
  });
});
