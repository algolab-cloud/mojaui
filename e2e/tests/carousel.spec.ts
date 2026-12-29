// Carousel (class B): CSS scroll-snap plus a colocated hook. This proves what
// the browser decides: that a slide always stops flush at the start of the row,
// the previous and next buttons and the arrow keys, the ends, the vertical and
// right-to-left rows, the "1 of 5" labels in both languages, that the hook's
// work survives the server patching the page, and axe in both themes.
import {
  test,
  expect,
  type Locator,
  type Page,
  corners,
} from "../fixtures/moja";

const EXAMPLES = [
  "basic",
  "sizes",
  "vertical",
  "rtl",
  "loop",
  "start",
  "autoplay",
  "dots",
  "thumbnails",
] as const;

const region = (page: Page, id: string) => page.locator(`#${id}`);
const row = (page: Page, id: string) =>
  region(page, id).locator("[data-slot=carousel-content]");
const previous = (page: Page, id: string) =>
  region(page, id).locator("[data-slot=carousel-previous]");
const next = (page: Page, id: string) =>
  region(page, id).locator("[data-slot=carousel-next]");

/**
 * The 1-based number of the slide whose content sits flush at the start of the
 * row (left, right in rtl, or top when vertical), or 0 when none does. Reads
 * the slide's first child, because the slide itself starts one gap earlier.
 */
async function snapped(page: Page, id: string): Promise<number> {
  return row(page, id).evaluate((content) => {
    const style = getComputedStyle(content.parentElement!);
    const box = content.getBoundingClientRect();
    const vertical =
      content
        .closest("[data-slot=carousel]")!
        .getAttribute("data-orientation") === "vertical";
    const rtl = style.direction === "rtl";
    const start = vertical ? box.top : rtl ? box.right : box.left;
    const slides = [...content.querySelectorAll("[data-slot=carousel-item]")];
    const found = slides.findIndex((slide) => {
      const inner = slide.firstElementChild!.getBoundingClientRect();
      const at = vertical ? inner.top : rtl ? inner.right : inner.left;
      return Math.abs(at - start) <= 1.5;
    });
    return found + 1;
  });
}

const settledOn = async (page: Page, id: string, slide: number) =>
  expect
    .poll(() => snapped(page, id), {
      message: `waiting for slide ${slide} to settle at the start of the row`,
    })
    .toBe(slide);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("carousel", example, { theme });
        await expect(page.locator("[data-slot=carousel]")).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("roles and labels", () => {
  test("the root is a labelled carousel region and each slide says where it is", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic", { locale: "en" });
    const root = region(page, "carousel-basic");
    await expect(root).toHaveAttribute("role", "region");
    await expect(root).toHaveAttribute("aria-roledescription", "carousel");
    await expect(root).toHaveAttribute("aria-label", "Photos");

    const slides = root.locator("[data-slot=carousel-item]");
    await expect(slides).toHaveCount(5);
    for (let i = 0; i < 5; i++) {
      await expect(slides.nth(i)).toHaveAttribute("role", "group");
      await expect(slides.nth(i)).toHaveAttribute(
        "aria-roledescription",
        "slide",
      );
      await expect(slides.nth(i)).toHaveAttribute(
        "aria-label",
        `${i + 1} of 5`,
      );
    }
    await expect(page.getByRole("region", { name: "Photos" })).toBeVisible();
  });

  test("the labels and the button names are read in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic", { locale: "sw" });
    const slides = region(page, "carousel-basic").locator(
      "[data-slot=carousel-item]",
    );
    await expect(slides.nth(0)).toHaveAttribute("aria-label", "1 kati ya 5");
    await expect(slides.nth(4)).toHaveAttribute("aria-label", "5 kati ya 5");
    await expect(region(page, "carousel-basic")).toHaveAttribute(
      "aria-label",
      "Picha",
    );
    await expect(
      page.getByRole("button", { name: "Slaidi inayofuata" }),
    ).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Slaidi iliyotangulia" }),
    ).toBeDisabled();
    await expect(page.getByRole("button", { name: "Next slide" })).toHaveCount(
      0,
    );
  });

  test("the buttons have their names in English and a Lucide arrow", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic", { locale: "en" });
    await expect(
      page.getByRole("button", { name: "Next slide" }),
    ).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Previous slide" }),
    ).toBeVisible();
    await expect(next(page, "carousel-basic").locator("svg")).toHaveCount(1);
  });
});

test.describe("buttons", () => {
  test("next and previous move one slide, and the ends disable them", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await expect(previous(page, id)).toBeDisabled();
    await expect(next(page, id)).toBeEnabled();
    expect(await snapped(page, id)).toBe(1);

    await next(page, id).click();
    await settledOn(page, id, 2);
    await expect(previous(page, id)).toBeEnabled();
    await expect(next(page, id)).toBeEnabled();

    for (const slide of [3, 4, 5]) {
      await next(page, id).click();
      await settledOn(page, id, slide);
    }
    await expect(next(page, id)).toBeDisabled();
    await expect(previous(page, id)).toBeEnabled();

    await previous(page, id).click();
    await settledOn(page, id, 4);
    await expect(next(page, id)).toBeEnabled();

    for (const slide of [3, 2, 1]) {
      await previous(page, id).click();
      await settledOn(page, id, slide);
    }
    await expect(previous(page, id)).toBeDisabled();
  });

  test("a keyboard user reaches the buttons with Tab and presses them with Enter and Space", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    // Safari moves focus to buttons with Option+Tab (see the button spec).
    const tab =
      browserName === "webkit" && process.platform === "darwin"
        ? "Alt+Tab"
        : "Tab";
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";

    await page.keyboard.press(tab); // the scrolling row
    await expect(row(page, id)).toBeFocused();
    await page.keyboard.press(tab); // previous is disabled, so next
    await expect(next(page, id)).toBeFocused();

    await page.keyboard.press("Enter");
    await settledOn(page, id, 2);
    await page.keyboard.press("Space");
    await settledOn(page, id, 3);
  });

  test("sit outside the slides, 48px from the edge, as 32px circles", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    const root = (await region(page, id).boundingBox())!;
    const prev = (await previous(page, id).boundingBox())!;
    const nxt = (await next(page, id).boundingBox())!;

    expect(prev.width).toBeCloseTo(32, 0);
    expect(prev.height).toBeCloseTo(32, 0);
    expect(prev.x + prev.width).toBeCloseTo(root.x - 16, 0);
    expect(nxt.x).toBeCloseTo(root.x + root.width + 16, 0);
    expect(prev.y + prev.height / 2).toBeCloseTo(root.y + root.height / 2, 0);
    const radius = await previous(page, id).evaluate(
      (el) => getComputedStyle(el).borderTopLeftRadius,
    );
    expect(parseFloat(radius)).toBeGreaterThanOrEqual(16);
  });
});

test.describe("keys", () => {
  test("the arrow keys move one slide from the row and from a button, and stop at the ends", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await row(page, id).focus();

    await page.keyboard.press("ArrowLeft"); // already at the start
    await page.waitForTimeout(150);
    expect(await snapped(page, id)).toBe(1);

    await page.keyboard.press("ArrowRight");
    await settledOn(page, id, 2);
    await page.keyboard.press("ArrowRight");
    await settledOn(page, id, 3);
    await page.keyboard.press("ArrowLeft");
    await settledOn(page, id, 2);

    // from a button, too: the keys belong to the whole carousel
    await next(page, id).focus();
    await page.keyboard.press("ArrowRight");
    await settledOn(page, id, 3);

    for (const slide of [4, 5]) {
      await page.keyboard.press("ArrowRight");
      await settledOn(page, id, slide);
    }
    await page.keyboard.press("ArrowRight"); // already at the end
    await page.waitForTimeout(150);
    expect(await snapped(page, id)).toBe(5);
  });

  test("a vertical carousel moves with ArrowDown and ArrowUp, and ignores left and right", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "vertical");
    const id = "carousel-vertical";
    await row(page, id).focus();

    await page.keyboard.press("ArrowRight");
    await page.waitForTimeout(150);
    expect(await snapped(page, id)).toBe(1);

    await page.keyboard.press("ArrowDown");
    await settledOn(page, id, 2);
    await page.keyboard.press("ArrowDown");
    await settledOn(page, id, 3);
    await page.keyboard.press("ArrowUp");
    await settledOn(page, id, 2);
  });

  test("a text field inside a slide keeps its own arrow keys", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await page.evaluate((id) => {
      const slide = document.querySelector(`#${id} [data-slot=carousel-item]`)!;
      slide.insertAdjacentHTML(
        "beforeend",
        '<input id="probe" aria-label="probe" value="abc" />',
      );
    }, id);
    const input = page.locator("#probe");
    await input.focus();
    await page.keyboard.press("ArrowRight");
    await page.waitForTimeout(150);
    expect(await snapped(page, id)).toBe(1);
  });
});

test.describe("scroll-snap", () => {
  test("a scroll by hand ends on a slide, and the buttons follow it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await row(page, id).evaluate((el) =>
      el.scrollTo({ left: el.clientWidth * 1.7 }),
    );
    await expect.poll(() => snapped(page, id)).toBeGreaterThan(1);
    const slide = await snapped(page, id);
    expect([2, 3]).toContain(slide);
    await expect(previous(page, id)).toBeEnabled();

    await row(page, id).evaluate((el) => el.scrollTo({ left: el.scrollWidth }));
    await settledOn(page, id, 5);
    await expect(next(page, id)).toBeDisabled();

    await row(page, id).evaluate((el) => el.scrollTo({ left: 0 }));
    await settledOn(page, id, 1);
    await expect(previous(page, id)).toBeDisabled();
    await expect(next(page, id)).toBeEnabled();
  });

  test("the row scrolls on its own axis only, with no visible scrollbar", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const style = await row(page, "carousel-basic").evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        x: s.overflowX,
        y: s.overflowY,
        snap: s.scrollSnapType,
        offsetHeight: el.offsetHeight,
        clientHeight: el.clientHeight,
      };
    });
    expect(style.x).toBe("auto");
    expect(style.y).toBe("hidden");
    expect(style.snap).toMatch(/x\s+mandatory/);
    expect(style.offsetHeight).toBe(style.clientHeight);
  });
});

test.describe("several slides", () => {
  test("shows three at a time, moves one, and stops at the last full view", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "sizes");
    const id = "carousel-sizes";
    const slides = region(page, id).locator("[data-slot=carousel-item]");
    await expect(slides).toHaveCount(6);

    const rowBox = (await row(page, id).boundingBox())!;
    const firstBox = (await slides.nth(0).boundingBox())!;
    // a third of the row plus the small gap, as shadcn's basis-1/3 with pl-1
    expect(firstBox.width).toBeCloseTo(rowBox.width / 3 + 1.33, 0);

    await next(page, id).click();
    await settledOn(page, id, 2);
    await next(page, id).click();
    await settledOn(page, id, 3);
    await next(page, id).click();
    await expect(next(page, id)).toBeDisabled();
    await expect(previous(page, id)).toBeEnabled();
    await expect(slides.nth(5)).toHaveAttribute("aria-label", "6 of 6");
  });
});

test.describe("vertical", () => {
  test("buttons sit above and below, turned a quarter, and move one slide", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "vertical");
    const id = "carousel-vertical";
    const root = (await region(page, id).boundingBox())!;
    const prev = (await previous(page, id).boundingBox())!;
    const nxt = (await next(page, id).boundingBox())!;

    expect(prev.y + prev.height).toBeCloseTo(root.y - 16, 0);
    expect(nxt.y).toBeCloseTo(root.y + root.height + 16, 0);
    expect(prev.x + prev.width / 2).toBeCloseTo(root.x + root.width / 2, 0);
    expect(nxt.x + nxt.width / 2).toBeCloseTo(root.x + root.width / 2, 0);

    const row_ = row(page, id);
    const style = await row_.evaluate((el) => {
      const s = getComputedStyle(el);
      return { x: s.overflowX, y: s.overflowY, snap: s.scrollSnapType };
    });
    expect(style.x).toBe("hidden");
    expect(style.y).toBe("auto");
    expect(style.snap).toMatch(/y\s+mandatory/);

    await expect(previous(page, id)).toBeDisabled();
    await next(page, id).click();
    await settledOn(page, id, 2);
    await expect(previous(page, id)).toBeEnabled();
    await next(page, id).click();
    await settledOn(page, id, 3);
    // two slides show at once, so slide 4 is the last full view of five
    await next(page, id).click();
    await settledOn(page, id, 4);
    await expect(next(page, id)).toBeDisabled();
  });
});

test.describe("right to left", () => {
  test("the first slide is at the right, previous is on the right and next on the left", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "rtl");
    const id = "carousel-rtl";
    const root = (await region(page, id).boundingBox())!;
    const prev = (await previous(page, id).boundingBox())!;
    const nxt = (await next(page, id).boundingBox())!;

    expect(prev.x).toBeCloseTo(root.x + root.width + 16, 0);
    expect(nxt.x + nxt.width).toBeCloseTo(root.x - 16, 0);
    expect(await snapped(page, id)).toBe(1);
    await expect(previous(page, id)).toBeDisabled();

    // the arrows point the way the slides go
    const flip = (button: Locator) =>
      button.locator("svg").evaluate((el) => getComputedStyle(el).rotate);
    expect(await flip(previous(page, id))).toBe("180deg");
    expect(await flip(next(page, id))).toBe("180deg");
  });

  test("the buttons and the keys go forward to the left", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "rtl");
    const id = "carousel-rtl";

    await next(page, id).click();
    await settledOn(page, id, 2);
    await row(page, id).focus();
    await page.keyboard.press("ArrowLeft");
    await settledOn(page, id, 3);
    await page.keyboard.press("ArrowRight");
    await settledOn(page, id, 2);
    await previous(page, id).click();
    await settledOn(page, id, 1);
    await expect(previous(page, id)).toBeDisabled();

    await page.keyboard.press("ArrowRight"); // backwards at the start: stays
    await page.waitForTimeout(150);
    expect(await snapped(page, id)).toBe(1);

    for (let i = 0; i < 4; i++) await next(page, id).click(); // quick presses add up
    await settledOn(page, id, 5);
    await expect(next(page, id)).toBeDisabled();
  });
});

test.describe("across a server patch", () => {
  test("the position, the disabled buttons and the labels survive the page re-rendering", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await next(page, id).click();
    await settledOn(page, id, 2);
    await next(page, id).click();
    await settledOn(page, id, 3);
    await expect(previous(page, id)).toBeEnabled();

    await serverTickWhileOpen(page, { ticks: 2 });

    expect(await snapped(page, id)).toBe(3);
    await expect(previous(page, id)).toBeEnabled();
    await expect(next(page, id)).toBeEnabled();
    await expect(
      region(page, id).locator("[data-slot=carousel-item]").nth(2),
    ).toHaveAttribute("aria-label", "3 of 5");

    // and the end state too: next stays disabled through the next patches
    await next(page, id).click();
    await settledOn(page, id, 4);
    await next(page, id).click();
    await settledOn(page, id, 5);
    await expect(next(page, id)).toBeDisabled();
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(next(page, id)).toBeDisabled();
    await expect(previous(page, id)).toBeEnabled();
  });

  test("the hook keeps working after the LiveView reconnects", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await reconnect(page);
    await next(page, id).click();
    await settledOn(page, id, 2);
    await expect(previous(page, id)).toBeEnabled();
  });
});

test.describe("focus and shape", () => {
  test("a key focus on the row or a button draws the 2px outline of the focus recipe", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab =
      browserName === "webkit" && process.platform === "darwin"
        ? "Alt+Tab"
        : "Tab";
    await gotoExample("carousel", "basic");
    const id = "carousel-basic";
    await page.keyboard.press(tab);
    await expect(row(page, id)).toBeFocused();
    await page.keyboard.press(tab);
    await expect(next(page, id)).toBeFocused();
    await expect
      .poll(() =>
        next(page, id).evaluate((el) => {
          const s = getComputedStyle(el);
          return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
        }),
      )
      .toBe("solid 2px 2px");
  });

  test("a slide is a third of the example's card: the slide content keeps shadcn's p-1 and rounded-xl", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "basic");
    const card = region(page, "carousel-basic")
      .locator("[data-slot=carousel-item] > div > div")
      .first();
    const radius = await card.evaluate(
      (el) => getComputedStyle(el).borderTopLeftRadius,
    );
    expect(radius).toBe(corners.xl);
  });
});

test.describe("server events", () => {
  test("on_change pushes the new slide index once per change, and nothing on mount", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("carousel", "server_index");
    const id = "carousel-server";
    const note = page.locator("#carousel-server-index");
    await expect(note).toHaveText("Slide 0, 0 updates");

    let before = await pushCount(page);
    await next(page, id).click();
    await settledOn(page, id, 2);
    await expect(note).toHaveText("Slide 1, 1 updates");
    expect(await pushCount(page)).toBe(before + 1);

    await row(page, id).focus();
    await page.keyboard.press("ArrowLeft");
    await settledOn(page, id, 1);
    await expect(note).toHaveText("Slide 0, 2 updates");
    expect(await pushCount(page)).toBe(before + 2);
  });
});

/** The 1-based numbers of the slides wholly in view, from the start. */
const inView = (page: Page, id: string) =>
  row(page, id).evaluate((content) => {
    const box = content.getBoundingClientRect();
    return [...content.querySelectorAll("[data-slot=carousel-item]")]
      .map((slide, index) => ({
        n: index + 1,
        r: slide.firstElementChild!.getBoundingClientRect(),
      }))
      .filter(({ r }) => r.left >= box.left - 2 && r.right <= box.right + 2)
      .sort((a, b) => a.r.left - b.r.left)
      .map(({ n }) => n)
      .join(" ");
  });

test.describe("loop", () => {
  test("goes round both ways, three in view, and through a patch and a reconnect", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await page.setViewportSize({ width: 1000, height: 800 });
    await gotoExample("carousel", "loop");
    const id = "carousel-loop";
    const shows = (slides: string) =>
      expect.poll(() => inView(page, id)).toBe(slides);
    await shows("1 2 3");
    await expect(previous(page, id)).toBeEnabled();
    await previous(page, id).click();
    await shows("6 1 2");
    for (const slides of ["5 6 1", "4 5 6", "3 4 5"]) {
      await previous(page, id).click();
      await shows(slides);
    }
    for (const slides of ["4 5 6", "5 6 1", "6 1 2"]) {
      await next(page, id).click();
      await shows(slides);
    }
    await serverTickWhileOpen(page, { ticks: 2 });
    await shows("6 1 2");
    await reconnect(page);
    await serverTickWhileOpen(page, { ticks: 1 });
    await shows("6 1 2");
    // A screen reader still meets the slides in their own order.
    expect(
      await region(page, id)
        .locator("[data-slot=carousel-item]")
        .evaluateAll((slides) => slides.map((s) => s.ariaLabel!.slice(0, 1))),
    ).toEqual(["1", "2", "3", "4", "5", "6"]);
  });

  test("a swipe from the first slide reaches the last, and quick presses are all counted", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    await gotoExample("carousel", "loop");
    const id = "carousel-loop";
    await expect.poll(() => inView(page, id)).toBe("1");
    await page.waitForTimeout(300);
    await row(page, id).evaluate((el) =>
      el.scrollBy({ left: -el.clientWidth, behavior: "smooth" }),
    );
    await expect.poll(() => inView(page, id)).toBe("6");
    await page.waitForTimeout(300);
    for (let i = 0; i < 4; i++) await next(page, id).click();
    await page.waitForTimeout(900);
    expect(await inView(page, id)).toBe("4");
  });
});

test.describe("value", () => {
  const middle = (page: Page) =>
    row(page, "carousel-start").evaluate((content) => {
      const box = content.getBoundingClientRect();
      const at = box.left + box.width / 2;
      const slides = [...content.querySelectorAll("[data-slot=carousel-item]")];
      return (
        1 +
        slides.findIndex((slide) => {
          const r = slide.firstElementChild!.getBoundingClientRect();
          return Math.abs(r.left + r.width / 2 - at) < 2;
        })
      );
    });

  test("starts at the third, in the middle; the server moves it with one event less", async ({
    page,
    gotoExample,
    pushCount,
    reconnect,
  }) => {
    await gotoExample("carousel", "start");
    const id = "carousel-start";
    const text = page.locator("#carousel-start-slide");
    await expect.poll(() => middle(page)).toBe(3);
    await expect(text).toHaveText("Slide 3 of 5");
    expect(await pushCount(page)).toBe(0);

    await next(page, id).click();
    await expect.poll(() => middle(page)).toBe(4);
    await expect(text).toHaveText("Slide 4 of 5");
    await reconnect(page);
    await expect(text).toHaveText("Slide 4 of 5");
    expect(await middle(page)).toBe(4);

    const before = await pushCount(page);
    await page.locator("#carousel-start-first").click();
    await expect(previous(page, id)).toBeDisabled();
    await page.waitForTimeout(500);
    await expect(text).toHaveText("Slide 1 of 5");
    // The press on the button, and nothing from the carousel.
    expect((await pushCount(page)) - before).toBe(1);
  });
});

test.describe("autoplay", () => {
  const id = "carousel-autoplay";

  test("moves by itself; waits under the mouse and the focus; the button stops it", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    test.slow();
    await page.mouse.move(0, 0);
    await gotoExample("carousel", "autoplay");
    await expect.poll(() => inView(page, id), { timeout: 5000 }).toBe("2");

    await region(page, id).hover();
    const under = await inView(page, id);
    await page.waitForTimeout(3600);
    expect(await inView(page, id)).toBe(under);
    await page.mouse.move(0, 0);
    await expect
      .poll(() => inView(page, id), { timeout: 5000 })
      .not.toBe(under);

    await row(page, id).focus();
    await page.waitForTimeout(700);
    const focused = await inView(page, id);
    await page.waitForTimeout(3600);
    expect(await inView(page, id)).toBe(focused);

    const stop = region(page, id).getByRole("button", {
      name: "Stop the slides",
    });
    await stop.click();
    const play = region(page, id).getByRole("button", {
      name: "Play the slides",
    });
    await expect(play).toBeVisible();
    await play.evaluate((el: HTMLElement) => el.blur());
    await page.mouse.move(0, 0);
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(play).toBeVisible();
    await page.waitForTimeout(3600);
    expect(await inView(page, id)).toBe(focused);
  });

  test("stands still for a person who asked for reduced motion, until they press play", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("carousel", "autoplay");
    const play = region(page, id).getByRole("button", {
      name: "Play the slides",
    });
    await expect(play).toBeVisible();
    await page.waitForTimeout(3600);
    expect(await inView(page, id)).toBe("1");
  });
});

test.describe("dots and small pictures", () => {
  test("a dot goes to its slide, and the mark follows and outlives a patch", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "dots");
    const root = region(page, "carousel-dots");
    const dot = (n: number) =>
      root.getByRole("button", { name: `Go to slide ${n}` });
    await expect(dot(1)).toHaveAttribute("aria-current", "true");
    await dot(4).click();
    await settledOn(page, "carousel-dots", 4);
    await expect(root.locator("[aria-current=true]")).toHaveCount(1);
    await expect(dot(4)).toHaveAttribute("aria-current", "true");

    // the page re-renders every second
    const ticks = page.locator("[data-tick]");
    const tick = await ticks.getAttribute("data-tick");
    await expect(ticks).not.toHaveAttribute("data-tick", tick!);
    await expect(dot(4)).toHaveAttribute("aria-current", "true");
    await expect(dot(1)).not.toHaveAttribute("aria-current", /.*/);

    // the arrow keys move the mark too
    await row(page, "carousel-dots").focus();
    await page.keyboard.press("ArrowLeft");
    await expect(dot(3)).toHaveAttribute("aria-current", "true");
  });

  test("the slide in view stands out from its neighbours", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("carousel", "thumbnails");
    const root = region(page, "carousel-thumbnails");
    const slides = root.locator("[data-slot=carousel-item]");
    await root.getByRole("button", { name: "Go to slide 3" }).click();
    await expect(slides.nth(2)).toHaveAttribute("data-current", "");
    await expect(
      root.locator("[data-slot=carousel-item][data-current]"),
    ).toHaveCount(1);
    await expect(slides.nth(2)).toHaveCSS("opacity", "1");
    await expect(slides.nth(1)).toHaveCSS("opacity", "0.6");
  });

  test("the group is named in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("carousel", "dots", { locale: "sw" });
    await expect(
      page.getByRole("group", { name: "Chagua slaidi" }),
    ).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Nenda kwenye slaidi 2" }),
    ).toBeVisible();
  });
});
