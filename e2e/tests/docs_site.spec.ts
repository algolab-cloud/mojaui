// The frame of the docs site: search, menu, code, copy, "On this page", the
// navigation. In both languages where words matter, at 1440 and 390 px.
import type { Page } from "@playwright/test";
import { test, expect, waitConnected, at, staticBase, staticPath } from "../fixtures/moja";

const open = async (page: Page, path: string) => {
  await page.goto(path);
  await waitConnected(page);
};
const mod = process.platform === "darwin" ? "Meta" : "Control";
const option = (page: Page) =>
  page.locator("#docs-search-command-list [data-slot=command-item]:visible");
const ready = (page: Page) =>
  expect(
    page
      .locator('#docs-search-command-list [data-slot="command-item"]')
      .first(),
  ).toBeAttached({
    timeout: 15_000,
  });

test.describe("search @docs", () => {
  test("opens with the shortcut, finds by title, goes with Enter, remembers", async ({
    page,
  }) => {
    await open(page, "/components/dialog?locale=en");
    await ready(page);
    await page.keyboard.press(`${mod}+k`);
    const field = page.locator("#docs-search-command-input");
    await expect(field).toBeFocused();
    await field.fill("tooltip");
    await expect(option(page).first()).toHaveText(/^\s*Tooltip\s*$/);
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(at(/\/components\/tooltip$/));
    await expect(page.locator("#component h1")).toHaveText("Tooltip");
    await expect(page.locator("#docs-search-content")).toBeHidden();

    // The search is not part of the page that went: it still works, and it
    // shows the page before this one first.
    await page.locator("#search-button").click();
    await expect(field).toBeFocused();
    await expect(
      page.locator(
        '[id="docs-search-command-option-recent:/components/dialog"]',
      ),
    ).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(page.locator("#docs-search-content")).toBeHidden();
    await expect(page.locator("#search-button")).toBeFocused();
  });

  test("a title that starts with the words comes first, then one that has them, then a description", async ({
    page,
  }) => {
    await open(page, "/components?locale=en");
    await ready(page);
    await page.locator("#search-button").click();
    const field = page.locator("#docs-search-command-input");
    await expect(field).toBeFocused();
    const kinds = () =>
      option(page).evaluateAll((all) =>
        all
          .map(
            (e) =>
              getComputedStyle(e, "::before").content.match(/^"([^"]+)"/)?.[1],
          )
          .filter(Boolean),
      );
    expect(await kinds()).toEqual(
      expect.arrayContaining(["Guides", "Components"]),
    );
    const titles = async () =>
      (await option(page).allTextContents()).map((t) => t.trim());

    await field.fill("date");
    await expect(option(page).first()).toHaveText(/^\s*Date /);
    const found = await titles();
    const rank = (t: string) =>
      /^date/i.test(t) ? 0 : /\bdate/i.test(t) ? 1 : 2;
    expect(found.map(rank)).toEqual(found.map(rank).sort());
    expect(found.slice(0, 3).sort()).toEqual([
      "Date Input",
      "Date Picker",
      "Date Range Filter",
    ]);
    expect(found.indexOf("Calendar")).toBeGreaterThan(2);
    expect(await kinds()).toEqual([]);

    for (const [typed, first] of [
      ["tooltip", "Tooltip"],
      ["theming", "Theming"],
      ["chart", "Chart"],
    ]) {
      await field.fill(typed);
      await expect(option(page).first()).toHaveText(
        new RegExp(`^\\s*${first}\\s*$`),
      );
    }
    await field.fill("");
    await expect
      .poll(kinds)
      .toEqual(expect.arrayContaining(["Guides", "Components"]));
  });

  test("words of a description count, in both languages; nonsense finds nothing", async ({
    page,
  }) => {
    await open(page, "/components?locale=sw");
    await ready(page);
    await page.locator("#search-button").click();
    const field = page.locator("#docs-search-command-input");
    await expect(field).toBeFocused();
    for (const words of ["window over the page", "dirisha ukurasa"]) {
      await field.fill(words);
      await expect(
        option(page).filter({ hasText: /^\s*Dialog\s*$/ }),
      ).toBeVisible();
    }
    await field.fill("qqxxzz");
    await expect(option(page)).toHaveCount(0);
    await expect(page.locator("#docs-search-command-empty")).toContainText(
      "Hakuna ukurasa uliopatikana.",
    );
  });
});

test("the code of an example opens, is copied as it is read, and closes @docs", async ({
  page,
  context,
  browserName,
}) => {
  if (browserName === "chromium")
    await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await open(page, "/components/dialog?locale=en");
  const toggle = page.locator("#code-basic-toggle");
  // From the keyboard: Safari gives a clicked button no focus.
  await toggle.press("Enter");
  await expect(toggle).toHaveAttribute("aria-expanded", "true");
  await expect(toggle).toBeFocused();
  const block = page.locator("#code-basic-source");
  await expect(block.locator("pre")).toContainText("dialog_footer");
  await block.locator("[data-code-block-copy]").click();
  await expect(block).toHaveAttribute("data-copied", "true");
  if (browserName === "chromium") {
    const text = await page.evaluate(() => navigator.clipboard.readText());
    expect(text).toMatch(
      /^defmodule MyAppWeb\.DialogBasic do\n  use MyAppWeb, :live_component\n/,
    );
    expect(text).toMatch(/\nend$/);
  }
  await toggle.click();
  await expect(block).toHaveCount(0);
});

test("the page is copied and shown as Markdown @docs", async ({
  page,
  context,
  browserName,
}) => {
  if (browserName === "chromium")
    await context.grantPermissions(["clipboard-read", "clipboard-write"]);
  await open(page, "/components/badge?locale=en");
  await page.locator("[data-copy-page]").click();
  await expect(page.locator("#copy-page")).toHaveAttribute(
    "data-copied",
    "true",
  );
  await expect(page.locator("#copy-page-status")).toHaveText("Page copied");
  if (browserName === "chromium")
    expect(await page.evaluate(() => navigator.clipboard.readText())).toMatch(
      /^# Badge\n/,
    );
  await page.locator("#docs-page-menu button").click();
  const view = page.getByRole("menuitem", { name: "View as Markdown" });
  await expect(view).toBeVisible();
  await expect(view).toHaveAttribute(
    "href",
    staticBase === undefined ? /\/components\/badge\.md\?locale=en/ : /\/components\/badge\.md$/,
  );
});

test("On this page follows the reading, and a heading links to itself @docs", async ({
  page,
}) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await open(page, "/components/dialog?locale=en");
  const current = page.locator("#toc a[aria-current]");
  await expect(current).toHaveCount(0);
  await page.locator('#toc a[href="#api"]').click();
  await expect(current).toHaveText("API Reference");
  // The heading stops under the header, not behind it.
  const top = (await page.locator("#api h2").boundingBox())!.y;
  expect(top).toBeGreaterThanOrEqual(56);
  expect(top).toBeLessThan(200);
  await page.evaluate(() =>
    window.scrollTo(0, document.documentElement.scrollHeight),
  );
  await expect(current).toHaveText("Keyboard");
  await page.evaluate(() => window.scrollTo(0, 0));
  await expect(current).toHaveCount(0);
});

test("the navigation keeps its place and shows the current page @docs", async ({
  page,
}) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await open(page, "/components/tooltip?locale=en");
  const nav = page.locator("#docs-nav");
  const inView = async () => {
    const [box, link] = await Promise.all([
      nav.boundingBox(),
      nav.locator("[aria-current]").boundingBox(),
    ]);
    return link!.y > box!.y && link!.y + link!.height < box!.y + box!.height;
  };
  expect(await inView()).toBe(true);
  const before = await nav.evaluate((el) => el.scrollTop);
  expect(before).toBeGreaterThan(0);
  await nav.locator(`a[href="${staticPath("/components/toolbar")}"]`).click();
  await expect(page.locator("#component h1")).toHaveText("Toolbar");
  expect(
    Math.abs((await nav.evaluate((el) => el.scrollTop)) - before),
  ).toBeLessThan(2);
  expect(await inView()).toBe(true);
});

test("the menu of a phone has everything @docs", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await open(page, "/components/dialog?locale=en");
  await expect(page.locator("#docs-nav")).toBeHidden();
  await page.locator("#site-menu-trigger-button").click();
  const menu = page.locator("#site-menu-content");
  await expect(menu.getByRole("link", { name: "Kiswahili" })).toBeVisible();
  await expect(menu.locator(`a[href="${staticPath("/components/tree")}"]`)).toBeAttached();
  await menu.locator(`a[href="${staticPath("/docs/theming")}"]`).click();
  await expect(page).toHaveURL(at(/\/docs\/theming$/));
  await expect(page.locator("#guide h1")).toHaveText("Theming");
  await expect(page.locator("#site-menu-content")).toBeHidden();
});

test("manual installation shows the source @docs", async ({ page }) => {
  await open(page, "/components/dialog?locale=en");
  await page.getByRole("tab", { name: "Manual" }).click();
  await expect(page.locator("#install-command")).toBeHidden();
  await page.locator("#install-source-toggle").click();
  await expect(page.locator("#install-source-source pre")).toContainText(
    "defmodule MyAppWeb.Components.UI.Dialog do",
  );
});

for (const path of [
  "/components",
  "/components/dialog",
  "/docs/forms",
  "/components/sign_in_split",
])
  for (const width of [1440, 390])
    test(`${path} at ${width}: axe, no overflow, nothing jumps @docs`, async ({
      page,
      axeCheck,
      forEachTheme,
    }) => {
      await page.setViewportSize({ width, height: 900 });
      let release = () => {};
      const held = new Promise<void>((resolve) => (release = resolve));
      await page.route(/\/app[^/]*\.js(\?|$)/, async (route) => {
        await held;
        await route.continue();
      });
      await page.goto(`${path}?locale=sw`, { waitUntil: "commit" });
      const marks = page.locator(
        "main h1, main h2, main h3, #docs-nav a, #toc a, header a, header button",
      );
      await expect(page.locator("main h1").first()).toBeVisible();
      await page.waitForFunction(
        () =>
          document.styleSheets.length > 0 &&
          document.querySelector("#connection-lost"),
      );
      const places = () =>
        marks.evaluateAll((all) =>
          all
            .filter((el) => el.checkVisibility())
            .map((el) => {
              const { x, y } = el.getBoundingClientRect();
              return `${el.textContent!.trim().slice(0, 30)} ${Math.round(x)},${Math.round(y)}`;
            }),
        );
      const before = await places();
      release();
      await waitConnected(page);
      await expect(page.locator("main :not(:defined)")).toHaveCount(0);
      expect(await places()).toEqual(before);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);

      await forEachTheme(async (theme) => {
        await page.emulateMedia({ colorScheme: theme });
        await page.evaluate((t) => {
          document.documentElement.classList.toggle("dark", t === "dark");
          document.documentElement.setAttribute("data-theme", t);
        }, theme);
        // The colours of buttons and rows fade over; axe reads the end of it.
        await page.waitForFunction(() =>
          document
            .getAnimations()
            .every(
              (a) =>
                !(a instanceof CSSTransition) || a.playState === "finished",
            ),
        );
        await axeCheck(page);
      });
    });

test("right to left: the navigation is on the right, and nothing overflows @docs", async ({
  page,
}) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await open(page, "/components/dialog?locale=en");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  const nav = (await page.locator("#docs-nav").boundingBox())!;
  const toc = (await page.locator("#toc").boundingBox())!;
  expect(nav.x).toBeGreaterThan(toc.x);
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(1440);
});

test("a preview that scrolls on a phone is reached with the keyboard @docs", async ({
  page,
  axeCheck,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await open(page, "/components/skeleton?locale=en");
  // The examples fit a phone, so one is made wider here.
  const first = page.locator("[id^=preview-]").first();
  await expect(first).not.toHaveAttribute("tabindex", "0");
  await first.evaluate(
    (el) => ((el.firstElementChild as HTMLElement).style.minWidth = "450px"),
  );
  const box = page.locator('[id^=preview-][tabindex="0"]').first();
  await expect(box).toBeAttached();
  expect(await box.evaluate((el) => el.scrollWidth > el.clientWidth)).toBe(
    true,
  );
  await axeCheck(page);
  // Nothing scrolls on a wide screen, so there is nothing to stop at.
  await page.setViewportSize({ width: 1440, height: 900 });
  await expect(page.locator('[id^=preview-][tabindex="0"]')).toHaveCount(0);
});

test("the header fits from a tablet to a wide screen, with every link @docs", async ({
  page,
}) => {
  await open(page, "/components?locale=sw");
  for (const width of [1440, 1280, 1024, 768]) {
    await page.setViewportSize({ width, height: 800 });
    const boxes = await page
      .locator("header")
      .first()
      .evaluate((el) =>
        [...el.querySelectorAll("a, button")]
          .filter((e) => (e as HTMLElement).checkVisibility())
          .map((e) => e.getBoundingClientRect())
          .map(({ left, right, height }) => ({ left, right, height })),
      );
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(width);
    for (const [i, box] of boxes.entries()) {
      expect(box.right).toBeLessThanOrEqual(width);
      expect(box.height, "one line").toBeLessThan(48);
      if (i)
        expect(box.left, `side by side at ${width}`).toBeGreaterThanOrEqual(
          boxes[i - 1].right - 1,
        );
    }
  }
});

test("on a phone no code runs under a copy button @docs", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  for (const path of ["/components/button", "/docs/installation", "/"]) {
    await open(page, `${path}?locale=en`);
    const under = await page.evaluate(() =>
      [...document.querySelectorAll("main pre")]
        .filter((pre) => (pre as HTMLElement).checkVisibility())
        .flatMap((pre) => {
          const box =
            pre.closest("[data-slot=code-block], [data-source]") ??
            pre.parentElement!;
          const button = [...box.querySelectorAll("button")].find((b) =>
            b.checkVisibility(),
          );
          if (!button) return [];
          const a = pre.getBoundingClientRect();
          const b = button.getBoundingClientRect();
          return a.right > b.left + 1 &&
            a.left < b.right &&
            a.bottom > b.top + 1 &&
            a.top < b.bottom - 1
            ? [pre.textContent!.slice(0, 40)]
            : [];
        }),
    );
    expect(under, path).toEqual([]);
  }
});
