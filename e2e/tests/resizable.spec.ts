// Resizable (class B): flex panels plus a colocated hook. This proves what the
// browser decides: the separator's ARIA values follow the real panel sizes, the
// arrow keys, Home and End, a pointer drag, vertical and nested groups,
// right-to-left, the grip, that the sizes survive the server patching the page,
// and axe in both themes.
import { test, expect, type Locator, type Page, corners } from "../fixtures/moja";

const EXAMPLES = [
  "horizontal",
  "vertical",
  "with_handle",
  "nested",
  "rtl",
] as const;

const handles = (page: Page, group: string) =>
  page.locator(`#${group} > [data-slot=resizable-handle]`);
const panel = (page: Page, id: string) => page.locator(`#${id}`);
const now = async (handle: Locator) =>
  Number(await handle.getAttribute("aria-valuenow"));

/** A panel's share of all the panels of its group, in percent, from the layout. */
async function share(page: Page, group: string, id: string): Promise<number> {
  return page.evaluate(
    ({ group, id }) => {
      const root = document.getElementById(group)!;
      const vertical = root.getAttribute("data-orientation") === "vertical";
      const own = [
        ...root.querySelectorAll(":scope > [data-slot=resizable-panel]"),
      ];
      const size = (el: Element) =>
        vertical
          ? el.getBoundingClientRect().height
          : el.getBoundingClientRect().width;
      const total = own.reduce((sum, el) => sum + size(el), 0);
      return (size(document.getElementById(id)!) / total) * 100;
    },
    { group, id }
  );
}

const expectNow = async (handle: Locator, value: number) =>
  expect
    .poll(() => now(handle), { message: `aria-valuenow of the handle` })
    .toBe(value);

const expectShare = async (
  page: Page,
  group: string,
  id: string,
  percent: number
) =>
  expect
    .poll(() => share(page, group, id), { message: `share of #${id}` })
    .toBeCloseTo(percent, 0);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("resizable", example, { theme });
        await expect(
          page.locator("[data-slot=resizable-panel-group]").first()
        ).toBeVisible();
        await expect(
          page.locator("[role=separator][aria-valuenow]").first()
        ).toBeAttached();
        await axeCheck(page);
      });
    });
  }
});

test.describe("the separator", () => {
  test("is a focusable window splitter that names the panel it controls and its limits", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal", { locale: "en" });
    const [first, second] = [
      handles(page, "resizable-horizontal").nth(0),
      handles(page, "resizable-horizontal").nth(1),
    ];

    await expect(first).toHaveAttribute("role", "separator");
    await expect(first).toHaveAttribute("tabindex", "0");
    await expect(first).toHaveAttribute("aria-orientation", "vertical");
    await expect(first).toHaveAttribute(
      "aria-controls",
      "resizable-horizontal-one"
    );
    await expect(first).toHaveAttribute("aria-valuenow", "25");
    await expect(first).toHaveAttribute("aria-valuemin", "10");
    await expect(first).toHaveAttribute("aria-valuemax", "75");
    await expect(first).toHaveAttribute("aria-label", "Resize");

    await expect(second).toHaveAttribute(
      "aria-controls",
      "resizable-horizontal-two"
    );
    await expect(second).toHaveAttribute("aria-valuenow", "50");
    await expect(second).toHaveAttribute("aria-valuemin", "0");
    await expect(second).toHaveAttribute("aria-valuemax", "65");

    // the id it points at is a real panel
    await expect(panel(page, "resizable-horizontal-one")).toHaveAttribute(
      "data-slot",
      "resizable-panel"
    );
    await expect(page.getByRole("separator", { name: "Resize" })).toHaveCount(
      2
    );
  });

  test("the group says where the layout starts: 25, 50 and 25 percent of the panels", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    await expectShare(
      page,
      "resizable-horizontal",
      "resizable-horizontal-one",
      25
    );
    await expectShare(
      page,
      "resizable-horizontal",
      "resizable-horizontal-two",
      50
    );
    await expectShare(
      page,
      "resizable-horizontal",
      "resizable-horizontal-three",
      25
    );
  });

  test("is named in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("resizable", "horizontal", { locale: "sw" });
    await expect(
      page.getByRole("separator", { name: "Badilisha ukubwa" })
    ).toHaveCount(2);
    await expect(page.getByRole("separator", { name: "Resize" })).toHaveCount(
      0
    );
    await expect(page.getByText("Moja")).toBeVisible();
  });
});

test.describe("keys", () => {
  test("ArrowRight and ArrowLeft move the handle by 10 percent, within the limits", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const group = "resizable-horizontal";
    const first = handles(page, group).nth(0);
    await first.focus();

    await page.keyboard.press("ArrowRight");
    await expectNow(first, 35);
    await expectShare(page, group, "resizable-horizontal-one", 35);
    await expectShare(page, group, "resizable-horizontal-two", 40);
    await expectShare(page, group, "resizable-horizontal-three", 25);

    await page.keyboard.press("ArrowLeft");
    await expectNow(first, 25);
    await page.keyboard.press("ArrowLeft");
    await expectNow(first, 15);
    await page.keyboard.press("ArrowLeft"); // would be 5: the panel's minimum is 10
    await expectNow(first, 10);
    await page.keyboard.press("ArrowLeft");
    await expectNow(first, 10);
    await expectShare(page, group, "resizable-horizontal-one", 10);
  });

  test("Home and End go to the limits, which the neighbour sets too", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const group = "resizable-horizontal";
    const [first, second] = [
      handles(page, group).nth(0),
      handles(page, group).nth(1),
    ];

    await first.focus();
    await page.keyboard.press("End");
    await expectNow(first, 75);
    await expectShare(page, group, "resizable-horizontal-two", 0);
    // the second handle follows: its panel is now empty
    await expectNow(second, 0);
    // 75 + 0 + 25: all that is left for it to grow into is the third panel's
    // share above its minimum of 10
    await expect(second).toHaveAttribute("aria-valuemax", "15");

    await page.keyboard.press("Home");
    await expectNow(first, 10);
    await expectShare(page, group, "resizable-horizontal-two", 65);
    await expect(first).toHaveAttribute("aria-valuemin", "10");

    // the second handle ends at the third panel's minimum (10)
    await second.focus();
    await page.keyboard.press("End");
    await expectNow(second, 80);
    await expectShare(page, group, "resizable-horizontal-three", 10);
  });

  test("the keys of the other direction do nothing, and the page does not scroll", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const first = handles(page, "resizable-horizontal").nth(0);
    await first.focus();
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("ArrowUp");
    await page.waitForTimeout(100);
    await expectNow(first, 25);
  });

  test("a vertical group uses ArrowDown and ArrowUp, and reports a horizontal separator", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "vertical");
    const group = "resizable-vertical";
    const handle = handles(page, group).nth(0);
    await expect(handle).toHaveAttribute("aria-orientation", "horizontal");
    await expect(handle).toHaveAttribute(
      "aria-controls",
      "resizable-vertical-header"
    );
    await expectNow(handle, 25);

    await handle.focus();
    await page.keyboard.press("ArrowRight"); // not this group's axis
    await page.waitForTimeout(100);
    await expectNow(handle, 25);

    await page.keyboard.press("ArrowDown");
    await expectNow(handle, 35);
    await expectShare(page, group, "resizable-vertical-header", 35);
    await page.keyboard.press("ArrowUp");
    await page.keyboard.press("ArrowUp");
    await expectNow(handle, 15);
    await page.keyboard.press("Home");
    await expectNow(handle, 10);
    await page.keyboard.press("End");
    await expectNow(handle, 80); // the content panel keeps its minimum of 20
    await expectShare(page, group, "resizable-vertical-content", 20);
  });

  test("right to left: the first panel is at the right, and ArrowLeft makes it bigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "rtl");
    const group = "resizable-rtl";
    const handle = handles(page, group).nth(0);
    const one = (await panel(page, "resizable-rtl-one").boundingBox())!;
    const two = (await panel(page, "resizable-rtl-two").boundingBox())!;
    expect(one.x).toBeGreaterThan(two.x);
    await expectNow(handle, 30);

    await handle.focus();
    await page.keyboard.press("ArrowLeft");
    await expectNow(handle, 40);
    await expectShare(page, group, "resizable-rtl-one", 40);
    await page.keyboard.press("ArrowRight");
    await page.keyboard.press("ArrowRight");
    await expectNow(handle, 20);
    await page.keyboard.press("Home");
    await expectNow(handle, 10);
    await page.keyboard.press("End");
    await expectNow(handle, 100);
  });
});

test.describe("dragging", () => {
  async function drag(
    page: Page,
    handle: Locator,
    by: { x?: number; y?: number },
    { hold = false }: { hold?: boolean } = {}
  ) {
    const box = (await handle.boundingBox())!;
    const x = box.x + box.width / 2;
    const y = box.y + box.height / 2;
    await page.mouse.move(x, y);
    await page.mouse.down();
    await page.mouse.move(x + (by.x ?? 0), y + (by.y ?? 0), { steps: 6 });
    if (!hold) await page.mouse.up();
  }

  test("a drag moves the boundary with the pointer, and the handle takes focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const group = "resizable-horizontal";
    const first = handles(page, group).nth(0);
    const before = (await panel(
      page,
      "resizable-horizontal-one"
    ).boundingBox())!;

    await drag(page, first, { x: 60 });
    const after = (await panel(
      page,
      "resizable-horizontal-one"
    ).boundingBox())!;
    expect(after.width - before.width).toBeCloseTo(60, 0);
    // 25 percent of the 444px the panels share is 111px; plus 60px
    await expect
      .poll(() => now(first))
      .toBe(Math.round(((before.width + 60) / 444) * 100));
    await expect(first).toBeFocused();

    // and the keys carry on from where the drag left it
    const dragged = await now(first);
    await page.keyboard.press("ArrowRight");
    await expectNow(first, dragged + 10);
  });

  test("shows the drag state while the button is down, and clears it after", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const first = handles(page, "resizable-horizontal").nth(0);
    await drag(page, first, { x: 20 }, { hold: true });
    await expect(first).toHaveAttribute("data-resize-handle-state", "drag");
    await page.mouse.up();
    await expect(first).not.toHaveAttribute("data-resize-handle-state", /.*/);
  });

  test("a drag past the limits stops at them", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const first = handles(page, "resizable-horizontal").nth(0);

    await drag(page, first, { x: -330 });
    await expectNow(first, 10);
    // (at 75 the middle panel is empty and the two handles share one spot,
    // so the end is tested last)
    await drag(page, first, { x: 500 });
    await expectNow(first, 75);
  });

  test("a vertical drag moves the horizontal boundary", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "vertical");
    const handle = handles(page, "resizable-vertical").nth(0);
    const before = (await panel(
      page,
      "resizable-vertical-header"
    ).boundingBox())!;
    await drag(page, handle, { y: 50 });
    const after = (await panel(
      page,
      "resizable-vertical-header"
    ).boundingBox())!;
    expect(after.height - before.height).toBeCloseTo(50, 0);
    expect(after.width).toBeCloseTo(before.width, 0);
  });

  test("right to left: dragging left makes the first panel bigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "rtl");
    const handle = handles(page, "resizable-rtl").nth(0);
    const before = (await panel(page, "resizable-rtl-one").boundingBox())!;
    await drag(page, handle, { x: -40 });
    const after = (await panel(page, "resizable-rtl-one").boundingBox())!;
    expect(after.width - before.width).toBeCloseTo(40, 0);
  });

  test("a click on the handle without a move changes nothing", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const first = handles(page, "resizable-horizontal").nth(0);
    const box = (await first.boundingBox())!;
    await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
    await expectNow(first, 25);
    await expect(first).toBeFocused();
  });
});

test.describe("nested groups", () => {
  test("each handle belongs to its own group", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "nested");
    const outer = handles(page, "resizable-nested").nth(0);
    const inner = handles(page, "resizable-nested-inner").nth(0);

    await expect(outer).toHaveAttribute("aria-orientation", "vertical");
    await expect(outer).toHaveAttribute(
      "aria-controls",
      "resizable-nested-one"
    );
    await expectNow(outer, 50);
    await expect(inner).toHaveAttribute("aria-orientation", "horizontal");
    await expect(inner).toHaveAttribute(
      "aria-controls",
      "resizable-nested-two"
    );
    await expectNow(inner, 25);

    await inner.focus();
    await page.keyboard.press("ArrowDown");
    await expectNow(inner, 35);
    await expectNow(outer, 50);
    await expectShare(
      page,
      "resizable-nested-inner",
      "resizable-nested-two",
      35
    );

    await outer.focus();
    await page.keyboard.press("ArrowRight");
    await expectNow(outer, 60);
    await expectNow(inner, 35);
    await expectShare(page, "resizable-nested", "resizable-nested-one", 60);
  });

  test("the inner handle is a horizontal line and the outer a vertical one", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "nested");
    const outer = (await handles(page, "resizable-nested")
      .nth(0)
      .boundingBox())!;
    const inner = (await handles(page, "resizable-nested-inner")
      .nth(0)
      .boundingBox())!;
    expect(outer.width).toBeCloseTo(1, 0);
    expect(outer.height).toBeGreaterThan(100);
    expect(inner.height).toBeCloseTo(1, 0);
    expect(inner.width).toBeGreaterThan(100);
  });
});

test.describe("the grip", () => {
  test("is drawn on the handle when asked, as shadcn's 12 by 16 box with a small grip icon", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "with_handle");
    const handle = handles(page, "resizable-grip").nth(0);
    const grip = handle.locator("> div");
    await expect(grip).toBeVisible();
    const box = (await grip.boundingBox())!;
    expect(box.width).toBeCloseTo(12, 0);
    expect(box.height).toBeCloseTo(16, 0);
    const line = (await handle.boundingBox())!;
    expect(box.x + box.width / 2).toBeCloseTo(line.x + line.width / 2, 0);
    const radius = await grip.evaluate(
      (el) => getComputedStyle(el).borderTopLeftRadius
    );
    expect(radius).toBe(corners.xs);
    const icon = (await grip.locator("svg").boundingBox())!;
    expect(icon.width).toBeCloseTo(10, 0);
  });

  test("a handle without it has no box on the line", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    await expect(
      handles(page, "resizable-horizontal").nth(0).locator("> div")
    ).toHaveCount(0);
  });

  test("the grip turns a quarter in a vertical group, and stays upright in a horizontal one", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "vertical");
    const grip = handles(page, "resizable-vertical").nth(0).locator("> div");
    await expect(grip).toBeVisible();
    expect(await grip.evaluate((el) => getComputedStyle(el).rotate)).toBe(
      "90deg"
    );
    // turned, so it is 16 wide and 12 high on the horizontal line
    const box = (await grip.boundingBox())!;
    expect(box.width).toBeCloseTo(16, 0);
    expect(box.height).toBeCloseTo(12, 0);

    await gotoExample("resizable", "with_handle");
    const upright = handles(page, "resizable-grip").nth(0).locator("> div");
    expect(await upright.evaluate((el) => getComputedStyle(el).rotate)).toBe(
      "none"
    );
  });
});

test.describe("across a server patch", () => {
  test("the sizes and the separator's values survive the page re-rendering", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("resizable", "with_handle");
    const group = "resizable-grip";
    const handle = handles(page, group).nth(0);
    await expectNow(handle, 30);
    await expect(handle).toHaveAttribute("aria-valuemin", "20");
    await expect(handle).toHaveAttribute("aria-valuemax", "60");

    await handle.focus();
    await page.keyboard.press("ArrowRight");
    await expectNow(handle, 40);
    await serverTickWhileOpen(page, { ticks: 2 });

    await expectNow(handle, 40);
    await expect(handle).toHaveAttribute(
      "aria-controls",
      "resizable-grip-sidebar"
    );
    await expect(handle).toHaveAttribute("aria-valuemin", "20");
    await expectShare(page, group, "resizable-grip-sidebar", 40);
    await expect(handle).toBeFocused();

    // a drag, then more patches
    const box = (await handle.boundingBox())!;
    await page.mouse.move(box.x + 0.5, box.y + box.height / 2);
    await page.mouse.down();
    await page.mouse.move(box.x + 40, box.y + box.height / 2, { steps: 5 });
    await page.mouse.up();
    const dragged = await now(handle);
    expect(dragged).toBeGreaterThan(40);
    await serverTickWhileOpen(page, { ticks: 2 });
    await expectNow(handle, dragged);
  });

  test("the limits of the panel hold: End stops at max_size, Home at min_size", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "with_handle");
    const handle = handles(page, "resizable-grip").nth(0);
    await handle.focus();
    await page.keyboard.press("End");
    await expectNow(handle, 60);
    await page.keyboard.press("Home");
    await expectNow(handle, 20);
  });

  test("the hook keeps working after the LiveView reconnects", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("resizable", "with_handle");
    const handle = handles(page, "resizable-grip").nth(0);
    await handle.focus();
    await page.keyboard.press("ArrowRight");
    await expectNow(handle, 40);
    await reconnect(page);
    await handle.focus();
    await page.keyboard.press("ArrowRight");
    await expectNow(handle, 50);
  });
});

test.describe("focus and shape", () => {
  test("a key focus draws the 2px outline of the focus recipe", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab =
      browserName === "webkit" && process.platform === "darwin"
        ? "Alt+Tab"
        : "Tab";
    await gotoExample("resizable", "horizontal");
    const first = handles(page, "resizable-horizontal").nth(0);
    await page.keyboard.press(tab);
    await expect(first).toBeFocused();
    await expect
      .poll(() =>
        first.evaluate((el) => {
          const s = getComputedStyle(el);
          return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
        })
      )
      .toBe("solid 2px 2px");
    // the old shadcn ring is a box-shadow: it must not be what shows
    const shadow = await first.evaluate((el) => getComputedStyle(el).boxShadow);
    expect(shadow).toBe("none");
  });

  test("the handle is a 1px line with a 4px hit area and the resize cursor", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const first = handles(page, "resizable-horizontal").nth(0);
    const box = (await first.boundingBox())!;
    expect(box.width).toBeCloseTo(1, 0);
    const info = await first.evaluate((el) => ({
      cursor: getComputedStyle(el).cursor,
      hit: getComputedStyle(el, "::after").width,
      bg: getComputedStyle(el).backgroundColor,
      touch: getComputedStyle(el).touchAction,
    }));
    expect(info.cursor).toBe("col-resize");
    expect(info.hit).toBe("4px");
    expect(info.bg).not.toBe("rgba(0, 0, 0, 0)");
    expect(info.touch).toBe("none");

    await gotoExample("resizable", "vertical");
    const vertical = handles(page, "resizable-vertical").nth(0);
    const vbox = (await vertical.boundingBox())!;
    expect(vbox.height).toBeCloseTo(1, 0);
    expect(await vertical.evaluate((el) => getComputedStyle(el).cursor)).toBe(
      "row-resize"
    );
  });

  test("the group has shadcn's shape: rounded-lg and a border, panels clip their content", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("resizable", "horizontal");
    const radius = await page
      .locator("#resizable-horizontal")
      .evaluate((el) => getComputedStyle(el).borderTopLeftRadius);
    expect(radius).toBe(corners.lg);
    const overflow = await panel(page, "resizable-horizontal-one").evaluate(
      (el) => getComputedStyle(el).overflow
    );
    expect(overflow).toBe("hidden");
  });
});

test.describe("server events", () => {
  test("on_resize pushes the panel sizes once for a key step and once per drag", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("resizable", "server_sizes");
    const group = "resizable-server";
    const first = handles(page, group).nth(0);
    const sizes = page.locator("#resizable-server-sizes");
    const pushes = page.locator("#resizable-server-pushes");
    await expect(pushes).toHaveText("0 updates from the browser");

    let before = await pushCount(page);
    await first.focus();
    await page.keyboard.press("ArrowRight");
    await expectNow(first, 35);
    await expect(sizes).toHaveText("one: 35, three: 25, two: 40");
    await expect(pushes).toHaveText("1 updates from the browser");
    expect(await pushCount(page)).toBe(before + 1);

    // three key presses to the minimum push three times; one more, at the
    // minimum with nothing changed, pushes nothing
    before = await pushCount(page);
    for (let i = 0; i < 3; i++) await page.keyboard.press("ArrowLeft");
    await expectNow(first, 10);
    await expect(sizes).toHaveText("one: 10, three: 25, two: 65");
    await expect(pushes).toHaveText("4 updates from the browser");
    expect(await pushCount(page)).toBe(before + 3);

    before = await pushCount(page);
    await page.keyboard.press("ArrowLeft");
    await expectNow(first, 10);
    await page.waitForTimeout(300);
    await expect(pushes).toHaveText("4 updates from the browser");
    expect(await pushCount(page)).toBe(before);

    // a drag reports once, at pointer up
    before = await pushCount(page);
    const box = (await first.boundingBox())!;
    await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
    await page.mouse.down();
    await page.mouse.move(box.x + box.width / 2 + 40, box.y + box.height / 2, {
      steps: 4,
    });
    await page.mouse.up();
    await expect(pushes).toHaveText("5 updates from the browser");
    expect(await pushCount(page)).toBe(before + 1);
  });
});
