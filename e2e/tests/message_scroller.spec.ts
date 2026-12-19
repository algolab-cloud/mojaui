// Message Scroller (class B): the chat scroller with its colocated hook —
// it follows the end while the user is at the bottom, keeps the anchored
// item in view when older messages land, and shows the jump button when
// the reader has scrolled away. axe on every example in both themes, the
// Kiswahili aria-label, and scrolling by hand and by button click.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["chat", "streaming"] as const;

const atBottom = async (page) =>
  page
    .locator('[data-slot="message-scroller-viewport"]')
    .evaluate(
      (el: HTMLElement) =>
        el.scrollHeight - el.clientHeight - el.scrollTop <= 40
    );

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("message_scroller", example, { theme });
        await expect(
          page.locator('[data-slot="message-scroller"]').first()
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shape", () => {
  test("the root wires the colocated hook and the viewport scrolls", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat");
    const root = page.locator('[data-slot="message-scroller"]').first();
    await expect(root).toHaveAttribute(
      "phx-hook",
      "MojaUI.Components.MessageScroller.MessageScroller"
    );

    const viewport = page
      .locator('[data-slot="message-scroller-viewport"]')
      .first();
    const metrics = await viewport.evaluate((el: HTMLElement) => ({
      scrollHeight: el.scrollHeight,
      clientHeight: el.clientHeight,
      overflowY: getComputedStyle(el).overflowY,
    }));
    expect(metrics.scrollHeight).toBeGreaterThan(metrics.clientHeight);
    expect(metrics.overflowY).toBe("auto");
  });
});

test.describe("auto-scroll", () => {
  test("the chat opens at the end of the conversation", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat");
    await expect.poll(() => atBottom(page), { timeout: 5000 }).toBe(true);
  });

  test("scrolling away wakes the jump button and it returns to the end", async ({
    page,
    gotoExample,
  }) => {
    // Reduced motion makes the hook jump instead of smooth-scrolling — the
    // same code path minus WebKit's very slow animation.
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("message_scroller", "chat");
    const button = page.locator("[data-scroller-button]").first();
    await expect(button).toHaveAttribute("data-active", "false");

    const viewport = page
      .locator('[data-slot="message-scroller-viewport"]')
      .first();
    await viewport.evaluate((el: HTMLElement) => (el.scrollTop = 0));
    await expect(button).toHaveAttribute("data-active", "true");
    await expect(button).toBeVisible();

    await button.click();
    // WebKit animates a long smooth scroll slowly.
    await expect.poll(() => atBottom(page), { timeout: 20_000 }).toBe(true);
    await expect(button).toHaveAttribute("data-active", "false");
  });
});

test.describe("locale", () => {
  test("the jump button's label is Kiswahili under locale=sw", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat", { locale: "sw" });
    await expect(
      page.locator("[data-scroller-button]").first()
    ).toHaveAttribute("aria-label", "Sogeza mwishoni");
  });
});
