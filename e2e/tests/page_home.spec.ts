// The home page: the wall of working pieces, in both themes and languages, on
// a wide screen and a phone.
import { test, expect } from "../fixtures/moja";

test.describe("home @docs", () => {
  for (const width of [1440, 390])
    test(`passes axe in both themes and fits ${width} px`, async ({ page, gotoPage, axeCheck, forEachTheme }) => {
      await page.setViewportSize({ width, height: 900 });
      await forEachTheme(async (theme) => {
        await gotoPage("/", { theme, locale: theme === "dark" ? "sw" : "en" });
        await expect(page.locator("#wall-sales [data-state=ready] svg")).toBeAttached();
        await expect(page).toHaveTitle(theme === "dark" ? "Mwanzo · MojaUI" : "Home · MojaUI");
        // The theme's colour transitions have ended.
        await page.waitForTimeout(300);
        await axeCheck(page);
        expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
      });
    });

  test("a phone gets a small picture of the wall that takes no press, a wide screen all of it", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await gotoPage("/", { locale: "en" });
    const section = page.locator("section", { has: page.locator("#wall") });
    expect((await section.boundingBox())!.height).toBeLessThan(600);
    // Two columns and the edge of a third, each at under half its size.
    const [first, second, third] = await Promise.all(
      ["#wall-search", "#wall-sales", "#wall-pay"].map((id) => page.locator(id).boundingBox()),
    );
    expect(first!.width).toBeLessThan(180);
    expect(second!.x).toBeGreaterThan(first!.x + 100);
    expect(third!.x).toBeLessThan(390);
    // Nothing in it takes the focus: from the last button the next stop is under it.
    await expect(page.locator("#wall-frame")).toHaveAttribute("inert", "");
    // The page is patched, and it stays so.
    await page.evaluate(() => (window as any).liveSocket.disconnect());
    await page.evaluate(() => (window as any).liveSocket.connect());
    await expect(page.locator("[data-phx-main].phx-connected")).toBeAttached();
    await expect(page.locator("#wall-frame")).toHaveAttribute("inert", "");
    await page.setViewportSize({ width: 1440, height: 900 });
    await expect(page.locator("#wall-frame")).not.toHaveAttribute("inert");
    await expect(page.locator("#wall-calls")).toBeVisible();
    await expect(page.locator("#wall-pay")).toBeVisible();
  });

  test("nothing moves while the page connects and its widgets start", async ({ page, browserName }) => {
    test.skip(browserName !== "chromium", "layout-shift entries are Chromium only");
    await page.addInitScript(() => {
      (window as any).__shift = [];
      new PerformanceObserver((list) => {
        for (const entry of list.getEntries() as any[])
          (window as any).__shift.push([
            entry.value,
            entry.sources?.map((s: any) => s.node?.id || s.node?.className || s.node?.nodeName),
          ]);
      }).observe({ type: "layout-shift", buffered: true });
    });
    await page.setViewportSize({ width: 1440, height: 2400 });
    await page.goto("/?locale=en");
    await expect(page.locator("#wall-sales [data-state=ready] svg")).toBeAttached();
    await page.waitForTimeout(500);
    const shifts = await page.evaluate(() => (window as any).__shift);
    const total = shifts.reduce((sum: number, [value]: [number]) => sum + value, 0);
    expect(total, JSON.stringify(shifts)).toBeLessThan(0.005);
  });

  test("a message is answered by the server and the field is empty again", async ({ page, gotoPage }) => {
    await gotoPage("/", { locale: "en" });
    const field = page.getByPlaceholder("Write a message");
    for (const text of ["First question", "Second question"]) {
      await field.fill(text);
      await field.press("Enter");
      await expect(page.locator("#wall-chat-list").getByText(text)).toBeVisible();
      await expect(field).toHaveValue("");
      await expect(field).toBeFocused();
    }
    await expect(page.locator("#wall-chat-list").getByText("over LiveView").last()).toBeInViewport();
  });

  test("a day, then a time, then the button says it", async ({ page, gotoPage }) => {
    await gotoPage("/", { locale: "en" });
    await page.locator('ui-calendar-day[value="2026-11-20"]').click();
    await expect(page.getByRole("button", { name: "Choose a time" })).toBeDisabled();
    await page.locator("#wall-slot").getByText("14:00").click();
    await expect(page.getByRole("button", { name: "Book 14:00" })).toBeEnabled();
  });

  test("the command is copied and said", async ({ page, gotoPage, context, browserName }) => {
    if (browserName === "chromium") await context.grantPermissions(["clipboard-read", "clipboard-write"]);
    await gotoPage("/", { locale: "en" });
    await page.locator("#copy-add").click();
    await expect(page.locator("#copy-add")).toHaveAttribute("data-copied", "true");
    await expect(page.locator("#copy-status")).toContainText("Copied: mix moja_ui.add button dialog data_table");
    if (browserName === "chromium")
      expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(
        "mix moja_ui.add button dialog data_table",
      );
  });
});
