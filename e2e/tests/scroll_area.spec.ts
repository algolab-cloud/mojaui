// Scroll area (class A, CSS only): a focusable, named region that the keyboard
// scrolls, on each axis, with the thin themed scrollbar; axe in both themes.
import { test, expect, corners } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus with Option+Tab when
// "Press Tab to highlight each item" is off.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

// Playwright's WebKit on a Mac never turns an arrow key into a scroll: macOS
// scrolls from NSResponder commands that the test driver does not send. Page
// Down, Space, Home and End do scroll there, so the arrow keys are asserted in
// the other engines and the rest of the keys in all of them.
const arrowsScroll = (browserName: string) => browserName !== "webkit";

const EXAMPLES = ["tags", "images", "edges"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("scroll_area", example, { theme });
        await expect(
          page.locator("[data-slot=scroll-area]").first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("the vertical region", () => {
  test("it has the size the caller gave and a border, and scrolls", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "tags");
    const region = page.locator("#scroll-tags");
    const box = await region.boundingBox();
    expect(box?.width).toBeCloseTo(192, 0);
    expect(box?.height).toBeCloseTo(288, 0);

    const style = await region.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        overflowY: s.overflowY,
        overflowX: s.overflowX,
        radius: s.borderTopLeftRadius,
        border: s.borderTopWidth,
        scrollable: el.scrollHeight > el.clientHeight,
        horizontal: el.scrollWidth > el.clientWidth,
      };
    });
    expect(style).toEqual({
      overflowY: "auto",
      overflowX: "hidden",
      radius: corners.md,
      border: "1px",
      scrollable: true,
      horizontal: false,
    });
  });

  test("it is focusable, named and a region, so the keyboard can scroll it", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "tags");
    const region = page.locator("#scroll-tags");
    await expect(region).toHaveAttribute("role", "region");
    await expect(region).toHaveAttribute("tabindex", "0");
    await expect(
      page.getByRole("region", { name: "Release tags" }),
    ).toBeVisible();

    await page.keyboard.press(tabKey(browserName));
    await expect(region).toBeFocused();
    expect(await region.evaluate((el) => el.scrollTop)).toBe(0);

    if (arrowsScroll(browserName)) {
      await page.keyboard.press("ArrowDown");
      await expect
        .poll(() => region.evaluate((el) => el.scrollTop))
        .toBeGreaterThan(0);
    }

    const before = await region.evaluate((el) => el.scrollTop);
    await page.keyboard.press("PageDown");
    await expect
      .poll(() => region.evaluate((el) => el.scrollTop))
      .toBeGreaterThan(before + 50);

    await page.keyboard.press("End");
    await expect
      .poll(() =>
        region.evaluate(
          (el) => el.scrollHeight - el.clientHeight - el.scrollTop,
        ),
      )
      .toBeLessThan(2);
    await expect(
      page.getByText("v1.2.0-beta.1", { exact: true }),
    ).toBeInViewport();

    await page.keyboard.press("Home");
    await expect.poll(() => region.evaluate((el) => el.scrollTop)).toBe(0);
  });

  test("the focused region shows the 2px outline of the focus recipe", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("scroll_area", "tags", { theme });
      await page.keyboard.press(tabKey(browserName));
      const region = page.locator("#scroll-tags");
      await expect(region).toBeFocused();
      const outline = await region.evaluate((el) => {
        const s = getComputedStyle(el);
        return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
      });
      expect(outline).toBe("solid 2px 2px");
    });
  });

  test("the scrollbar is the thin, themed one where the browser supports it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "tags");
    const region = page.locator("#scroll-tags");
    // Probe the engine's own reporting first: Playwright's Firefox knows the
    // property but clamps every element's computed value to "none".
    const probe = await page.evaluate(() => {
      const d = document.createElement("div");
      d.style.scrollbarWidth = "thin";
      document.body.appendChild(d);
      const value = getComputedStyle(d).scrollbarWidth;
      d.remove();
      return value;
    });
    const width = await region.evaluate(
      (el) => getComputedStyle(el).scrollbarWidth,
    );
    // An engine that does not report the property leaves nothing to compare.
    if (probe === "thin") expect(width).toBe("thin");
    const color = await page.evaluate(() =>
      CSS.supports("scrollbar-color", "red blue"),
    );
    if (color) {
      const value = await region.evaluate(
        (el) => getComputedStyle(el).scrollbarColor,
      );
      expect(value).not.toBe("auto");
    }
  });

  test("the name reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "tags", { locale: "sw" });
    await expect(
      page.getByRole("region", { name: "Lebo za toleo" }),
    ).toBeVisible();
    await expect(
      page.getByRole("region", { name: "Release tags" }),
    ).toHaveCount(0);
  });
});

test.describe("the horizontal region", () => {
  test("it scrolls sideways only, and the keyboard scrolls it", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "images");
    const region = page.locator("#scroll-images");
    const style = await region.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        overflowX: s.overflowX,
        overflowY: s.overflowY,
        sideways: el.scrollWidth > el.clientWidth,
        vertical: el.scrollHeight > el.clientHeight,
      };
    });
    expect(style).toEqual({
      overflowX: "auto",
      overflowY: "hidden",
      sideways: true,
      vertical: false,
    });

    await page.keyboard.press(tabKey(browserName));
    await expect(region).toBeFocused();

    // The arrow keys scroll the focused region along its axis.
    if (arrowsScroll(browserName)) {
      await page.keyboard.press("ArrowRight");
      await expect
        .poll(() => region.evaluate((el) => el.scrollLeft))
        .toBeGreaterThan(0);
      // Firefox drops a key that lands while the first key's smooth scroll
      // still runs: let it settle before pressing the other way.
      await expect
        .poll(async () => {
          const a = await region.evaluate((el) => el.scrollLeft);
          await page.waitForTimeout(150);
          const b = await region.evaluate((el) => el.scrollLeft);
          return b - a;
        })
        .toBe(0);
      await page.keyboard.press("ArrowLeft");
      await expect.poll(() => region.evaluate((el) => el.scrollLeft)).toBe(0);
    }
  });

  test("a sideways wheel scrolls it to the end and back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "images");
    const region = page.locator("#scroll-images");
    await region.hover();
    await page.mouse.wheel(4000, 0);
    await expect
      .poll(() =>
        region.evaluate(
          (el) => el.scrollWidth - el.clientWidth - el.scrollLeft,
        ),
      )
      .toBeLessThan(2);
    await page.mouse.wheel(-4000, 0);
    await expect.poll(() => region.evaluate((el) => el.scrollLeft)).toBe(0);
  });

  test("the pictures are named, and the example reads in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("scroll_area", "images", { locale: "en" });
    await expect(page.getByRole("img", { name: "Harbour" })).toBeAttached();

    await gotoExample("scroll_area", "images", { locale: "sw" });
    await expect(page.getByRole("img", { name: "Bandari" })).toBeAttached();
    await expect(page.getByRole("region", { name: "Picha" })).toBeVisible();
  });
});

test("a hidden bar takes no room, and the arrow keys still scroll", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scroll_area", "edges");
  const row = page.getByRole("region", { name: "Villages" });
  expect(
    await row.evaluate((el: HTMLElement) => el.offsetHeight - el.clientHeight),
  ).toBe(0);
  await row.focus();
  await page.keyboard.press("ArrowRight");
  await expect
    .poll(() => row.evaluate((el) => el.scrollLeft))
    .toBeGreaterThan(0);
});

test("the shade shows at the start and is covered at the end", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scroll_area", "edges");
  const area = page.getByRole("region", { name: "Orders" });
  // The last rows of pixels inside the lower edge, in the gutter beside the text.
  const edge = async () => {
    const box = (await area.boundingBox())!;
    return (
      await page.screenshot({
        clip: { x: box.x + 4, y: box.y + box.height - 3, width: 8, height: 1 },
      })
    ).toString("base64");
  };
  const more = await edge();
  await area.evaluate((el) => el.scrollTo(0, el.scrollHeight));
  await expect.poll(edge).not.toBe(more);
});
