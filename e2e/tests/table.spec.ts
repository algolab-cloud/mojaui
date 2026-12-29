// Table (class A): no widget of its own, so this proves what the browser
// decides: the shadcn spacing and colours, the hover and selected rows, the
// caption below, the footer, tabular figures, the scroll container on a narrow
// screen, a native checkbox column, Kiswahili, and axe on every example in
// both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "footer",
  "caption",
  "checkbox",
  "looks",
  "enter",
] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("table", example, { theme });
        await expect(page.locator("table[data-slot=table]")).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shape", () => {
  test("the head is 40px high, cells have 8px padding, text is 14px", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "basic");
    const head = page.locator("th[data-slot=table-head]").first();
    const headBox = await head.boundingBox();
    expect(headBox?.height).toBeCloseTo(40, 0);
    const headStyle = await head.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        px: s.paddingLeft,
        weight: s.fontWeight,
        align: s.textAlign,
        size: s.fontSize,
      };
    });
    expect(headStyle.px).toBe("8px");
    expect(headStyle.weight).toBe("500");
    expect(headStyle.size).toBe("14px");
    expect(headStyle.align).toMatch(/^(start|left)$/);

    const cell = page.locator("td[data-slot=table-cell]").first();
    const cellStyle = await cell.evaluate((el) => {
      const s = getComputedStyle(el);
      return { p: s.paddingTop, ws: s.whiteSpace, va: s.verticalAlign };
    });
    expect(cellStyle).toEqual({ p: "8px", ws: "nowrap", va: "middle" });
    const cellBox = await cell.boundingBox();
    // 20px line + 2 x 8px padding, and the row's 1px collapsed border
    expect(cellBox?.height).toBeGreaterThanOrEqual(36);
    expect(cellBox?.height).toBeLessThanOrEqual(37);
  });

  test("rows have a bottom border, except the last row of the body", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "basic");
    const border = (selector: string, index: number) =>
      page
        .locator(selector)
        .nth(index)
        .evaluate((el) => getComputedStyle(el).borderBottomWidth);
    expect(await border("thead tr", 0)).toBe("1px");
    expect(await border("tbody tr", 0)).toBe("1px");
    expect(await border("tbody tr", 3)).toBe("0px");
  });

  test("numbers use tabular figures and sit at the end of the column", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "basic");
    const amount = page.locator("td.tabular-nums").first();
    expect(
      await amount.evaluate((el) => getComputedStyle(el).fontVariantNumeric),
    ).toContain("tabular-nums");
    expect(
      await amount.evaluate((el) => getComputedStyle(el).textAlign),
    ).toMatch(/^(end|right)$/);
    // the last column's text ends where the table ends (within the cell padding)
    const table = await page.locator("table").boundingBox();
    const cell = await amount.boundingBox();
    expect((cell?.x ?? 0) + (cell?.width ?? 0)).toBeCloseTo(
      (table?.x ?? 0) + (table?.width ?? 0),
      0,
    );
  });

  test("the caption sits below the table in muted text", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "caption");
    const caption = page.locator("caption[data-slot=table-caption]");
    const captionBox = await caption.boundingBox();
    const bodyBox = await page.locator("tbody").boundingBox();
    expect(captionBox?.y).toBeGreaterThan(
      (bodyBox?.y ?? 0) + (bodyBox?.height ?? 0),
    );
    const style = await caption.evaluate((el) => {
      const s = getComputedStyle(el);
      return { fontSize: s.fontSize, marginTop: s.marginTop, color: s.color };
    });
    expect(style.fontSize).toBe("14px");
    expect(style.marginTop).toBe("16px");
    const foreground = await page
      .locator("th")
      .first()
      .evaluate((el) => getComputedStyle(el).color);
    expect(style.color).not.toBe(foreground);
  });

  test("the footer is medium weight with a top border and a muted fill", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "footer");
    const footer = page.locator("tfoot[data-slot=table-footer]");
    const style = await footer.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        weight: s.fontWeight,
        top: s.borderTopWidth,
        bg: s.backgroundColor,
      };
    });
    expect(style.weight).toBe("500");
    expect(style.top).toBe("1px");
    expect(style.bg).not.toBe("rgba(0, 0, 0, 0)");
    await expect(footer).toContainText("750.00");
    // the footer's last row has no bottom border
    expect(
      await footer
        .locator("tr")
        .evaluate((el) => getComputedStyle(el).borderBottomWidth),
    ).toBe("0px");
  });

  test("a body row fills on hover, in both themes", async ({
    page,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("table", "basic", { theme });
      const row = page.locator("tbody tr").nth(1);
      // The pointer can still sit over the row from the previous step; moving
      // it away starts a colour transition, so poll until it fades out.
      await page.mouse.move(0, 0);
      await expect
        .poll(() => row.evaluate((el) => getComputedStyle(el).backgroundColor))
        .toBe("rgba(0, 0, 0, 0)");
      await row.hover();
      await expect
        .poll(() => row.evaluate((el) => getComputedStyle(el).backgroundColor))
        .not.toBe("rgba(0, 0, 0, 0)");
    });
  });
});

test.describe("scroll container", () => {
  test("a wide table scrolls inside its container, not the page", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 320, height: 800 });
    await gotoExample("table", "basic");
    const metrics = await page.evaluate(() => {
      const container = document.querySelector(
        "[data-slot=table-container]",
      ) as HTMLElement;
      return {
        containerScroll: container.scrollWidth,
        containerClient: container.clientWidth,
        overflowX: getComputedStyle(container).overflowX,
        pageScroll: document.documentElement.scrollWidth,
        viewport: document.documentElement.clientWidth,
      };
    });
    expect(metrics.overflowX).toBe("auto");
    expect(metrics.containerScroll).toBeGreaterThan(metrics.containerClient);
    expect(metrics.pageScroll).toBeLessThanOrEqual(metrics.viewport);
  });
});

test.describe("selected rows (native checkbox column)", () => {
  test("the selected row has data-state and the muted fill, no aria-selected", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "checkbox");
    const selected = page.locator("tbody tr[data-state=selected]");
    await expect(selected).toHaveCount(1);
    await expect(page.locator("tr[aria-selected]")).toHaveCount(0);
    const filled = await selected.evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    const plain = await page
      .locator("tbody tr:not([data-state])")
      .first()
      .evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(plain).toBe("rgba(0, 0, 0, 0)");
    expect(filled).not.toBe(plain);
  });

  test("a checkbox toggles its row and the header selects all", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "checkbox");
    const rows = page.locator("tbody tr");
    await page.getByRole("checkbox", { name: "Select row INV001" }).check();
    await expect(rows.nth(0)).toHaveAttribute("data-state", "selected");
    await page.getByRole("checkbox", { name: "Select row INV002" }).uncheck();
    await expect(rows.nth(1)).not.toHaveAttribute("data-state", /.*/);

    const all = page.getByRole("checkbox", { name: "Select all rows" });
    await all.check();
    await expect(page.locator("tbody tr[data-state=selected]")).toHaveCount(3);
    await all.uncheck();
    await expect(page.locator("tbody tr[data-state=selected]")).toHaveCount(0);
  });

  test("the keyboard reaches each checkbox and Space toggles it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "checkbox");
    const first = page.getByRole("checkbox", { name: "Select row INV001" });
    await first.focus();
    await page.keyboard.press("Space");
    await expect(page.locator("tbody tr").nth(0)).toHaveAttribute(
      "data-state",
      "selected",
    );
  });
});

test.describe("languages", () => {
  test("headings and the caption in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("table", "basic", { locale: "en" });
    await expect(
      page.getByRole("columnheader", { name: "Invoice" }),
    ).toBeVisible();
    await expect(
      page.getByRole("columnheader", { name: "Amount" }),
    ).toBeVisible();
    await expect(
      page.getByRole("cell", { name: "Credit card" }).first(),
    ).toBeVisible();

    await gotoExample("table", "basic", { locale: "sw" });
    await expect(
      page.getByRole("columnheader", { name: "Ankara" }),
    ).toBeVisible();
    await expect(
      page.getByRole("columnheader", { name: "Kiasi" }),
    ).toBeVisible();
    await expect(
      page.getByRole("cell", { name: "Kadi ya benki" }).first(),
    ).toBeVisible();
    await expect(
      page.getByRole("columnheader", { name: "Invoice" }),
    ).toHaveCount(0);

    await gotoExample("table", "caption", { locale: "sw" });
    await expect(page.locator("caption")).toHaveText(
      "Orodha ya ankara zako za hivi karibuni",
    );

    await gotoExample("table", "checkbox", { locale: "sw" });
    await expect(
      page.getByRole("checkbox", { name: "Chagua mstari INV001" }),
    ).toBeVisible();
    await expect(
      page.getByRole("checkbox", { name: "Chagua mistari yote" }),
    ).toBeVisible();
  });
});

test("a sticky heading stays while the rows scroll under it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("table", "looks");
  const box = page.locator("[data-slot=table-container]");
  const head = page.getByRole("columnheader").first();
  const before = (await head.boundingBox())!.y;
  await box.evaluate((el) => el.scrollTo(0, 120));
  await expect.poll(() => box.evaluate((el) => el.scrollTop)).toBe(120);
  expect((await head.boundingBox())!.y).toBeCloseTo(before, 0);
  // the rows do not show through it
  expect(
    await head.evaluate((el) => getComputedStyle(el).backgroundColor),
  ).not.toMatch(/, 0\)$|transparent/);
});

test("only the row that is added comes in", async ({ page, gotoExample }) => {
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("table", "enter");
  const rows = page.locator("tbody tr");
  await expect(rows).toHaveCount(2);
  await page.getByRole("button", { name: "Add a call" }).click();
  await expect(rows).toHaveCount(3);
  expect(
    await rows.evaluateAll((els) =>
      els.map((el) => getComputedStyle(el).animationName),
    ),
  ).toEqual(["moja-enter", "none", "none"]);
});
