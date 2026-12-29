// Scroll spy (class B): the mark follows the scroll, a pressed link, the last short sections,
// a patch, a row on a phone, and the event for the server.
import { test, expect, type Page } from "../fixtures/moja";

const current = (page: Page, id: string) =>
  page.locator(`#${id} [aria-current="location"]`);
const mark = (page: Page, id: string) => page.locator(`#${id} [data-spy-mark]`);
const scrollTo = (page: Page, id: string, top: number) =>
  page
    .locator(`#${id}`)
    .evaluate((el, y) => el.scrollTo(0, y < 0 ? el.scrollHeight : y), top);

// The mark lies on the marked link.
async function onLink(page: Page, id: string, side: "y" | "x") {
  await expect(async () => {
    const a = (await mark(page, id).boundingBox())!;
    const b = (await current(page, id).boundingBox())!;
    expect(Math.abs(a[side] - b[side])).toBeLessThan(1.5);
    const long = side === "y" ? "height" : "width";
    expect(Math.abs(a[long] - b[long])).toBeLessThan(1.5);
  }).toPass({ timeout: 3000 });
}

for (const example of ["basic", "horizontal", "looks", "page", "rtl"]) {
  test(`${example}: no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("scroll_spy", example, { theme });
      await axeCheck(page);
    });
  });
}

test("the mark follows the scroll, to the last short section and back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scroll_spy", "basic");
  await expect(current(page, "lease-spy")).toHaveText("Rent");
  await onLink(page, "lease-spy", "y");
  const seen = await page.locator("#lease-text").evaluate(async (el) => {
    const names = new Set<string>();
    for (let y = 0; y <= el.scrollHeight - el.clientHeight; y += 6) {
      el.scrollTo(0, y);
      await new Promise((r) =>
        requestAnimationFrame(() => requestAnimationFrame(r)),
      );
      names.add(
        document
          .querySelector("#lease-spy [aria-current]")!
          .textContent!.trim(),
      );
    }
    return [...names];
  });
  expect(seen).toEqual(["Rent", "Deposit", "Repairs", "Guests", "Leaving"]);
  await onLink(page, "lease-spy", "y");
  await scrollTo(page, "lease-text", 0);
  await expect(current(page, "lease-spy")).toHaveText("Rent");
  await expect(current(page, "lease-spy")).toHaveCount(1);
});

test("a pressed link is marked, even a section that cannot reach the top", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("scroll_spy", "basic");
  const spy = page.getByRole("navigation", { name: "House rules" });
  await spy.getByRole("link", { name: "Guests" }).press("Enter");
  await expect(current(page, "lease-spy")).toHaveText("Guests");
  await expect(page.locator("#lease-guests")).toBeInViewport();
  // Still so when the scroll has come to rest.
  await page.waitForTimeout(900);
  await expect(current(page, "lease-spy")).toHaveText("Guests");
  await page.locator("#lease-text").hover();
  await page.mouse.wheel(0, -2000);
  await expect(current(page, "lease-spy")).toHaveText("Rent");
});

test("the mark stays through a patch", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("scroll_spy", "basic");
  await scrollTo(page, "lease-text", -1);
  await expect(current(page, "lease-spy")).toHaveText("Leaving");
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(current(page, "lease-spy")).toHaveText("Leaving");
  await onLink(page, "lease-spy", "y");
});

test("a row keeps the marked link in sight and tells the server", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await gotoExample("scroll_spy", "horizontal");
  await scrollTo(page, "row-text", -1);
  await expect(current(page, "row-spy")).toHaveText("Leaving");
  await expect(page.locator("#example-kept")).toHaveText("row-leaving");
  // All of it; a rounded pixel edge may take a little off the ratio.
  await expect(current(page, "row-spy")).toBeInViewport({ ratio: 0.99 });
  await onLink(page, "row-spy", "x");
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(390);
});

test("the page itself, and right to left", async ({ page, gotoExample }) => {
  await gotoExample("scroll_spy", "page");
  await expect(current(page, "page-spy")).toHaveText("Before you move in");
  await page.locator("#page-while").evaluate((el) => el.scrollIntoView());
  await expect(current(page, "page-spy")).toHaveText("While you live here");
  await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
  await expect(current(page, "page-spy")).toHaveText("Leaving");

  await gotoExample("scroll_spy", "rtl");
  await scrollTo(page, "rtl-text", -1);
  await expect(current(page, "rtl-row")).toHaveText("الضيوف");
  await onLink(page, "rtl-row", "x");
  await onLink(page, "rtl-list", "y");
});

test("with less movement nothing slides or scrolls slowly", async ({
  page,
  gotoExample,
}) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  await gotoExample("scroll_spy", "basic");
  await page.emulateMedia({ reducedMotion: "reduce" });
  expect(
    await mark(page, "lease-spy").evaluate(
      (el) => getComputedStyle(el).transitionDuration,
    ),
  ).toMatch(/^0s/);
  await page.getByRole("link", { name: "Repairs" }).click();
  await expect(page.locator("#lease-text")).toHaveCSS(
    "scroll-behavior",
    "auto",
  );
});
