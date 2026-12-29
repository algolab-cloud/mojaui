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

const EXAMPLES = [
  "basic",
  "disabled",
  "with_field",
  "range",
  "two_handles",
  "several",
  "vertical",
  "rtl",
] as const;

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
        parseFloat(
          getComputedStyle(el).getPropertyValue("--moja-slider-fraction"),
        ),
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
    await expect(volume).toHaveAccessibleDescription(
      "How loud the alarm rings.",
    );
    await expect(volume).not.toHaveAttribute("aria-invalid", "true");
    const radius = page.getByRole("slider", { name: "Search radius" });
    await expect(radius).toHaveAttribute("aria-invalid", "true");
    await expect(radius).toHaveAccessibleDescription("Pick at least 20.");
  });
});

test.describe("several handles", () => {
  type Page = import("@playwright/test").Page;
  const values = (page: Page, id: string) =>
    page
      .locator(`#${id}-slider input`)
      .evaluateAll((els) =>
        els.map((el) => Number((el as HTMLInputElement).value)),
      );
  // The middle of a thumb, and a point at a share of the way along the track.
  const thumb = async (page: Page, id: string) => {
    const box = (await page.locator(`#${id}`).locator("..").boundingBox())!;
    return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
  };
  const track = async (page: Page, id: string) =>
    (await page.locator(`#${id}-slider`).boundingBox())!;

  test("two named sliders in a named group", async ({ page, gotoExample }) => {
    await gotoExample("slider", "two_handles");
    const group = page.getByRole("group", { name: "Price" });
    await expect(
      group.getByRole("slider", { name: "Lowest value" }),
    ).toHaveValue("20");
    await expect(
      group.getByRole("slider", { name: "Highest value" }),
    ).toHaveValue("65");
    await expect(group).toHaveAccessibleDescription(
      "From 20 to 65 thousand shillings.",
    );
  });

  test("the form gets both numbers, and the server's text follows a drag", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "two_handles");
    const box = await track(page, "example-price");
    const at = await thumb(page, "example-price");
    await page.mouse.move(at.x, at.y);
    await page.mouse.down();
    await page.mouse.move(at.x + (box.width - 16) * 0.1, at.y, { steps: 4 });
    await page.mouse.up();
    expect(await values(page, "example-price")).toEqual([30, 65]);
    await expect(page.locator("#example-price-description")).toHaveText(
      "From 30 to 65 thousand shillings.",
    );
    await expect(page.locator("#example-price")).toBeFocused();
    // the thumb and the filled part stand where the value is, after the server's answer too
    const after = await thumb(page, "example-price");
    expect(after.x).toBeCloseTo(box.x + 8 + (box.width - 16) * 0.3, 0);
    const range = (await page
      .locator('[data-slot="slider-range"]')
      .boundingBox())!;
    expect(range.x).toBeCloseTo(after.x, 0);
  });

  test("the keys move a handle, and it stops before its neighbour", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "two_handles");
    await page.locator("#example-price").focus();
    await page.keyboard.press("ArrowRight");
    expect(await values(page, "example-price")).toEqual([25, 65]);
    await page.keyboard.press("End");
    expect(await values(page, "example-price")).toEqual([55, 65]);
    await expect(page.locator("#example-price-description")).toHaveText(
      "From 55 to 65 thousand shillings.",
    );
    await page.keyboard.press(tab());
    await expect(page.locator("#example-price-2")).toBeFocused();
    await page.keyboard.press("Home");
    expect(await values(page, "example-price")).toEqual([55, 65]);
    await page.keyboard.press("End");
    await expect(page.locator("#example-price-description")).toHaveText(
      "From 55 to 100 thousand shillings.",
    );
  });

  test("the focused thumb has the 2 px outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "two_handles");
    await page.keyboard.press(tab());
    await expect(page.locator("#example-price")).toBeFocused();
    const style = await page
      .locator("#example-price")
      .locator("..")
      .evaluate((el) => [
        getComputedStyle(el).outlineWidth,
        getComputedStyle(el).outlineStyle,
      ]);
    expect(style).toEqual(["2px", "solid"]);
  });

  test("a press on the track moves the nearest handle", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "several");
    const box = await track(page, "example-levels");
    const press = (part: number) =>
      page.mouse.click(
        box.x + 8 + (box.width - 16) * part,
        box.y + box.height / 2,
      );
    await press(0.95);
    expect(await values(page, "example-levels")).toEqual([15, 40, 95]);
    await press(0.5);
    expect(await values(page, "example-levels")).toEqual([15, 50, 95]);
    await press(0.02);
    expect(await values(page, "example-levels")).toEqual([2, 50, 95]);
  });

  test("handles on one spot come apart both ways", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "several");
    await page.locator("#example-levels-2").focus();
    await page.keyboard.press("End");
    expect(await values(page, "example-levels")).toEqual([15, 80, 80]);
    for (const [move, wanted] of [
      [-60, 1],
      [30, 2],
    ] as const) {
      const at = await thumb(page, "example-levels-3");
      const before = await values(page, "example-levels");
      await page.mouse.move(at.x, at.y);
      await page.mouse.down();
      await page.mouse.move(at.x + move, at.y, { steps: 3 });
      await page.mouse.up();
      const after = await values(page, "example-levels");
      expect(Math.sign(after[wanted] - before[wanted])).toBe(Math.sign(move));
      await page.locator("#example-levels-2").focus();
      await page.keyboard.press("End");
    }
  });

  test("upright: up is more, by pointer and by key", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "vertical");
    const low = page.getByRole("slider", { name: "Low tones" });
    await expect(low).toHaveAttribute("aria-orientation", "vertical");
    await low.focus();
    await page.keyboard.press("ArrowUp");
    await expect(low).toHaveValue("61");
    const box = await track(page, "example-low");
    expect(box.height).toBeGreaterThanOrEqual(176);
    await page.mouse.click(box.x + 8, box.y + 8 + (box.height - 16) * 0.1);
    await expect(low).toHaveValue("90");
    const at = await thumb(page, "example-low");
    expect(at.y).toBeCloseTo(box.y + 8 + (box.height - 16) * 0.1, 0);
  });

  test("right to left: the lowest value is on the right", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "rtl");
    const box = await track(page, "example-price");
    await page.mouse.click(
      box.x + 8 + (box.width - 16) * 0.1,
      box.y + box.height / 2,
    );
    expect(await values(page, "example-price")).toEqual([10, 90]);
    expect((await thumb(page, "example-price")).x).toBeGreaterThan(
      (await thumb(page, "example-price-2")).x,
    );
  });

  test("the values survive a lost connection", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("slider", "two_handles");
    await page.locator("#example-price-2").focus();
    await page.keyboard.press("End");
    await expect(page.locator("#example-price-description")).toHaveText(
      "From 20 to 100 thousand shillings.",
    );
    await page.evaluate(() => (window as any).liveSocket.disconnect());
    await page.waitForTimeout(200);
    await page.evaluate(() => (window as any).liveSocket.connect());
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await expect(page.locator("#example-price-description")).toHaveText(
      "From 20 to 100 thousand shillings.",
    );
    expect(await values(page, "example-price")).toEqual([20, 100]);
  });

  test("at 390 px it fits, and a touch on it does not scroll the page", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 390, height: 700 });
    await gotoExample("slider", "two_handles");
    expect(
      await page
        .locator("#example-price-slider")
        .evaluate((el) => getComputedStyle(el).touchAction),
    ).toBe("none");
    const box = await track(page, "example-price");
    expect(box.x).toBeGreaterThanOrEqual(0);
    expect(box.x + box.width).toBeLessThanOrEqual(390);
  });
});

test("slider/marks passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("slider", "marks", { theme });
    await axeCheck(page);
  });
});

test("the bubble and the spoken value follow the handle, and the marks stand under it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("slider", "marks");
  const slider = page.locator("#example-battery");
  const box = page.locator("#example-battery-slider");
  const bubble = box.locator('[data-slot="slider-bubble"]');
  await expect(bubble).toHaveText("75%");
  await slider.press("ArrowLeft");
  await expect(bubble).toHaveText("50%");
  await expect(slider).toHaveAttribute("aria-valuetext", "50%");
  const middle = async (locator: ReturnType<typeof page.locator>) => {
    const { x, width } = (await locator.boundingBox())!;
    return x + width / 2;
  };
  const thumb = await middle(box.locator('[data-slot="slider-thumb"]'));
  const mark = await middle(box.locator('[data-slot="slider-mark"]').nth(2));
  expect(Math.abs(thumb - mark)).toBeLessThan(1);
});

test("an active bubble shows only while the handle has the focus", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("slider", "marks");
  const bubble = page.locator(
    '#example-volume-slider [data-slot="slider-bubble"]',
  );
  await expect(bubble).toHaveCSS("opacity", "0");
  await page.locator("#example-volume").focus();
  await expect(bubble).toHaveCSS("opacity", "1");
  await expect(bubble).toHaveText("30");
});
