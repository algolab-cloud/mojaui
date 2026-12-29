// Pagination (class A): no widget of its own, so this proves what the browser
// decides: the Tab order through the page links, the disabled previous and next
// that cannot be reached, the patch-driven page that changes with no reload,
// the shadcn shapes, the Kiswahili names, and axe on every example in both
// themes.
import { test, expect, corners, appPath } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to links with
// Option+Tab. Elsewhere it is plain Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["basic", "ellipsis", "disabled", "patch", "pages"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("pagination", example, { theme });
        await expect(
          page.locator("nav[data-slot=pagination]").first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }

  test("the patch example has no finding on a later page either", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("pagination", "patch", { theme });
      await page.goto(`/examples/pagination/patch?theme=${theme}&page=5`);
      await expect(page.locator("#patch-status")).toContainText("5");
      await axeCheck(page);
    });
  });
});

test.describe("keyboard", () => {
  test("Tab walks previous, the pages and next in order", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("pagination", "basic");
    const links = page.locator("nav[data-slot=pagination] a");
    await expect(links).toHaveCount(5);

    const names = [] as string[];
    for (let i = 0; i < 5; i++) {
      await page.keyboard.press(tab);
      await expect(links.nth(i)).toBeFocused();
      names.push((await links.nth(i).getAttribute("data-slot")) ?? "");
    }
    expect(names).toEqual([
      "pagination-previous",
      "pagination-link",
      "pagination-link",
      "pagination-link",
      "pagination-next",
    ]);
    await page.keyboard.press(tab);
    await expect(page.locator("nav[data-slot=pagination] :focus")).toHaveCount(
      0,
    );
  });

  test("a disabled previous (or next) is skipped by Tab", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    const tab = tabKey(browserName);
    await gotoExample("pagination", "disabled");

    const first = page.locator("#first-page");
    await expect(first.locator("a[aria-disabled=true]")).toHaveCount(1);
    await page.keyboard.press(tab);
    // the first focus stop is page 1, not the disabled previous link
    await expect(first.locator("a[aria-current=page]")).toBeFocused();
    await page.keyboard.press(tab);
    await expect(first.getByRole("link", { name: "2" })).toBeFocused();

    const last = page.locator("#last-page");
    await last.getByRole("link", { name: "10" }).focus();
    await page.keyboard.press(tab);
    // after page 10 comes nothing: the disabled next link is not a stop
    await expect(last.locator(":focus")).toHaveCount(0);
  });

  test("a disabled link has no href, says so, and does not respond to a click", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "disabled");
    for (const slot of ["previous", "next"]) {
      const nav = page.locator(
        slot === "previous" ? "#first-page" : "#last-page",
      );
      const link = nav.locator(`a[data-slot=pagination-${slot}]`);
      await expect(link).toHaveAttribute("aria-disabled", "true");
      await expect(link).toHaveAttribute("role", "link");
      expect(await link.getAttribute("href")).toBeNull();
      const style = await link.evaluate((el) => {
        const s = getComputedStyle(el);
        return { opacity: s.opacity, events: s.pointerEvents };
      });
      expect(style).toEqual({ opacity: "0.5", events: "none" });
    }
  });

  test("Tab shows the 2px outline of the focus recipe, in both themes", async ({
    page,
    browserName,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("pagination", "basic", { theme });
      await page.keyboard.press(tabKey(browserName));
      const first = page.locator("nav[data-slot=pagination] a").first();
      await expect(first).toBeFocused();
      await expect
        .poll(() =>
          first.evaluate((el) => {
            const s = getComputedStyle(el);
            return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
          }),
        )
        .toBe("solid 2px 2px");
    });
  });
});

test.describe("patch-driven example", () => {
  test("a click changes the page and the URL with no reload", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "patch");
    const status = page.locator("#patch-status");
    await expect(status).toHaveText("Page 1 of 10");
    await expect(page.locator("a[aria-current=page]")).toHaveText("1");

    // A marker on the window survives a patch and is lost by a page load.
    await page.evaluate(() => ((window as any).__noReload = "still here"));

    await page.getByRole("link", { name: "Go to next page" }).click();
    await expect(status).toHaveText("Page 2 of 10");
    await expect(page).toHaveURL(/[?&]page=2\b/);
    await expect(page.locator("a[aria-current=page]")).toHaveText("2");

    await page.getByRole("link", { name: "10", exact: true }).click();
    await expect(status).toHaveText("Page 10 of 10");
    await expect(page).toHaveURL(/[?&]page=10\b/);

    expect(await page.evaluate(() => (window as any).__noReload)).toBe(
      "still here",
    );
    // the theme and the language stay in the URL the links build
    expect(new URL(page.url()).searchParams.get("theme")).toBe("light");
  });

  test("the keyboard drives it: focus a page and press Enter", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "patch");
    await page.evaluate(() => ((window as any).__noReload = "still here"));
    const next = page.getByRole("link", { name: "Go to next page" });
    await next.focus();
    await page.keyboard.press("Enter");
    await expect(page.locator("#patch-status")).toHaveText("Page 2 of 10");
    expect(await page.evaluate(() => (window as any).__noReload)).toBe(
      "still here",
    );
  });

  test("previous and next disable at the ends, and the window shows gaps", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "patch");
    const previous = page.locator("a[data-slot=pagination-previous]");
    const next = page.locator("a[data-slot=pagination-next]");
    await expect(previous).toHaveAttribute("aria-disabled", "true");
    expect(await previous.getAttribute("href")).toBeNull();
    await expect(next).toHaveAttribute("href", /page=2/);

    await page.goto("/examples/pagination/patch?page=5");
    await expect(page.locator("#patch-status")).toHaveText("Page 5 of 10");
    await expect(page.locator("[data-slot=pagination-ellipsis]")).toHaveCount(
      2,
    );
    await expect(page.locator("a[aria-current=page]")).toHaveText("5");

    await page.goto("/examples/pagination/patch?page=10");
    await expect(next).toHaveAttribute("aria-disabled", "true");
    expect(await next.getAttribute("href")).toBeNull();
    await expect(previous).toHaveAttribute("href", /page=9/);
  });

  test("Back returns to the earlier page", async ({ page, gotoExample }) => {
    await gotoExample("pagination", "patch");
    await page.getByRole("link", { name: "Go to next page" }).click();
    await expect(page.locator("#patch-status")).toHaveText("Page 2 of 10");
    await page.goBack();
    await expect(page.locator("#patch-status")).toHaveText("Page 1 of 10");
    await expect(page.locator("a[aria-current=page]")).toHaveText("1");
  });

  test("an out-of-range page falls back to the first", async ({ page }) => {
    await page.goto("/examples/pagination/patch?page=99");
    await expect(page.locator("#patch-status")).toHaveText("Page 1 of 10");
  });

  test("the docs page lets the same example patch too @docs", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/components/pagination");
    const example = page.locator("#example-patch");
    await expect(example.locator("#patch-status")).toHaveText("Page 1 of 10");
    await example.getByRole("link", { name: "Go to next page" }).click();
    await expect(example.locator("#patch-status")).toHaveText("Page 2 of 10");
    await expect(page).toHaveURL(/page=2/);
  });
});

test.describe("shapes", () => {
  test("page links are 36px squares, previous and next are 36px tall, radius rounded-md", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await gotoExample("pagination", "basic");
    for (const link of await page
      .locator("a[data-slot=pagination-link]")
      .all()) {
      const box = await link.boundingBox();
      expect(box?.width).toBeCloseTo(36, 0);
      expect(box?.height).toBeCloseTo(36, 0);
    }
    for (const slot of ["previous", "next"]) {
      const link = page.locator(`a[data-slot=pagination-${slot}]`);
      const box = await link.boundingBox();
      expect(box?.height).toBeCloseTo(36, 0);
      expect(box?.width).toBeGreaterThan(36);
      expect(
        await link.evaluate((el) => getComputedStyle(el).borderTopLeftRadius),
      ).toBe(corners.md);
    }
    await gotoExample("pagination", "ellipsis");
    const ellipsis = await page
      .locator("[data-slot=pagination-ellipsis]")
      .first()
      .boundingBox();
    expect(ellipsis?.width).toBeCloseTo(36, 0);
    expect(ellipsis?.height).toBeCloseTo(36, 0);
  });

  test("the current page is outlined and the others are not", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "basic");
    const current = page.locator("a[aria-current=page]");
    const other = page
      .locator("a[data-slot=pagination-link]:not([aria-current])")
      .first();
    expect(
      await current.evaluate((el) => getComputedStyle(el).borderTopWidth),
    ).toBe("1px");
    expect(
      await other.evaluate((el) => getComputedStyle(el).borderTopWidth),
    ).toBe("0px");
    const bg = await current.evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    const bgOther = await other.evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    expect(bgOther).toBe("rgba(0, 0, 0, 0)");
    expect(bg).not.toBe(bgOther);
  });

  test("on a narrow screen the words hide and the links keep their names", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await gotoExample("pagination", "basic");
    await expect(
      page.locator("a[data-slot=pagination-previous] span"),
    ).toBeHidden();
    await expect(
      page.getByRole("link", { name: "Go to previous page" }),
    ).toBeVisible();
    await expect(
      page.getByRole("link", { name: "Go to next page" }),
    ).toBeVisible();
    // the icon-only link is a 36px-high target
    const box = await page
      .locator("a[data-slot=pagination-previous]")
      .boundingBox();
    expect(box?.height).toBeCloseTo(36, 0);

    await page.setViewportSize({ width: 1440, height: 900 });
    await expect(
      page.locator("a[data-slot=pagination-previous] span"),
    ).toBeVisible();
  });
});

test.describe("languages", () => {
  test("the nav, previous, next and the ellipsis in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await gotoExample("pagination", "ellipsis", { locale: "en" });
    await expect(
      page.getByRole("navigation", { name: "Pagination" }),
    ).toBeVisible();
    await expect(
      page.locator("a[data-slot=pagination-previous]"),
    ).toContainText("Previous");
    await expect(page.locator("a[data-slot=pagination-next]")).toContainText(
      "Next",
    );
    await expect(
      page.locator("[data-slot=pagination-ellipsis] .sr-only").first(),
    ).toHaveText("More pages");
    await expect(page.locator("a[aria-current=page]")).toHaveAttribute(
      "aria-current",
      "page",
    );

    await gotoExample("pagination", "ellipsis", { locale: "sw" });
    await expect(
      page.getByRole("navigation", { name: "Kurasa" }),
    ).toBeVisible();
    await expect(
      page.locator("a[data-slot=pagination-previous]"),
    ).toContainText("Iliyotangulia");
    await expect(page.locator("a[data-slot=pagination-next]")).toContainText(
      "Inayofuata",
    );
    await expect(
      page.locator("[data-slot=pagination-ellipsis] .sr-only").first(),
    ).toHaveText("Kurasa zaidi");
    await expect(
      page.getByRole("link", { name: "Nenda kwenye ukurasa unaofuata" }),
    ).toBeVisible();
    await expect(
      page.getByRole("navigation", { name: "Pagination" }),
    ).toHaveCount(0);
  });

  test("the patch example counts in Kiswahili and keeps the language across pages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "patch", { locale: "sw" });
    await expect(page.locator("#patch-status")).toHaveText("Ukurasa wa 1 kati ya 10");
    await page.getByRole("link", { name: "Nenda kwenye ukurasa unaofuata" }).click();
    await expect(page.locator("#patch-status")).toHaveText("Ukurasa wa 2 kati ya 10");
    expect(appPath(page.url())).toContain("locale=sw");
  });
});

test.describe("from a number of pages", () => {
  test("previous and next stay where they are while the pages change", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "pages");
    const nav = page.getByRole("navigation", { name: "Pages, numbers" });
    const next = nav.getByRole("button", { name: "Go to next page" });
    const current = nav.locator('[aria-current="page"]');
    await expect(current).toHaveText("4");
    const at = (await next.boundingBox())!.x;
    for (const n of ["5", "6", "7", "8", "9", "10"]) {
      await next.click();
      await expect(current).toHaveText(n);
      expect((await next.boundingBox())!.x).toBeCloseTo(at, 0);
    }
  });

  test("the last page has no next, and a dot is as big as a finger needs", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("pagination", "pages");
    const nav = page.getByRole("navigation", { name: "Pages, dots" });
    const last = nav.getByRole("button", { name: "Page 5" });
    const box = (await last.boundingBox())!;
    expect(box.width).toBeGreaterThanOrEqual(24);
    expect(box.height).toBeGreaterThanOrEqual(24);
    await last.click();
    await expect(last).toHaveAttribute("aria-current", "page");
    await expect(
      nav.getByRole("button", { name: "Go to next page" }),
    ).toBeDisabled();
  });
});
