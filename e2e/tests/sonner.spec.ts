// Sonner (M2-08): behaviour of the toaster and its colocated hook. Toasts are
// announced in a named live region, close from the keyboard (Escape, the close
// button), pause their clock while hovered or focused, come from the flash
// exactly once across a live navigation, and send their action's event.
import type { Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = [
  "flash",
  "push_event",
  "variants",
  "action",
  "promise_like",
] as const;

const region = (page: Page) => page.locator("#toaster");
const toasts = (page: Page) =>
  page.locator('#toaster [data-slot="toast"]:not([data-state="closed"])');
const toast = (page: Page, text: string | RegExp) =>
  toasts(page).filter({ hasText: text });

// Waits until every toast has finished its opening fade (200 ms), so colour
// checks see the final colours.
async function settled(page: Page) {
  await expect(
    page.locator('#toaster [data-slot="toast"][data-state="opening"]')
  ).toHaveCount(0);
  await page.waitForTimeout(250);
}

// The push_event example's toast stays 2 s.
const SHORT = 2000;

test.describe("announced in a live region", () => {
  test("the toast appears inside the named polite region", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "push_event");
    await expect(region(page)).toHaveAttribute("role", "region");
    await expect(region(page)).toHaveAttribute("aria-label", "Notifications");
    await expect(region(page)).toHaveAttribute("aria-live", "polite");

    await page.locator("#sonner-push").click();
    const t = toast(page, "Event has been created");
    await expect(t).toBeVisible();
    await expect(t).toContainText("Sunday, December 03, 2023 at 9:00 AM");
    // Inside the live region, so a screen reader reads it as it is added.
    await expect(
      page.locator('[aria-live] [data-slot="toast"]', {
        hasText: "Event has been created",
      })
    ).toHaveCount(1);
  });

  test("an error toast makes the region assertive while it shows", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "variants");
    await page.locator("#sonner-variant-error").click();
    const t = toast(page, "Event has not been created");
    await expect(t).toBeVisible();
    await expect(t).toHaveAttribute("data-variant", "error");
    await expect(region(page)).toHaveAttribute("aria-live", "assertive");

    await t.getByRole("button", { name: "Close" }).click();
    await expect(t).toHaveCount(0);
    await expect(region(page)).toHaveAttribute("aria-live", "polite");
  });

  test("Kiswahili names the region and the close button", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "variants", { locale: "sw" });
    await expect(region(page)).toHaveAttribute("aria-label", "Arifa");
    await page.locator("#sonner-variant-success").click();
    await expect(
      toasts(page).first().getByRole("button", { name: "Funga" })
    ).toBeVisible();
  });
});

test.describe("shape", () => {
  test("bottom-end, 356 px wide, rounded-lg card, 14 px between toasts", async ({
    page,
    gotoExample,
  }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await gotoExample("sonner", "variants");
    await page.locator("#sonner-variant-success").click();
    await page.locator("#sonner-variant-info").click();
    await expect(toasts(page)).toHaveCount(2);
    // The opening scale-95 would shrink the measured box; wait for open.
    await settled(page);

    const [a, b] = await Promise.all([
      toasts(page).nth(0).boundingBox(),
      toasts(page).nth(1).boundingBox(),
    ]);
    expect(a && b).toBeTruthy();
    expect(Math.round(a!.width)).toBe(356);
    // 24 px from the right and bottom edges.
    expect(Math.round(1440 - (b!.x + b!.width))).toBe(24);
    expect(Math.round(900 - (b!.y + b!.height))).toBe(24);
    // Newest at the bottom, 14 px below the one before.
    expect(Math.round(b!.y - (a!.y + a!.height))).toBe(14);

    const radius = await toasts(page)
      .first()
      .evaluate((el) => getComputedStyle(el).borderTopLeftRadius);
    expect(radius).toBe(corners.lg);
  });

  test("at most three show; the next one waits for a free place", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "variants");
    for (const v of ["default", "success", "info", "warning"]) {
      await page.locator(`#sonner-variant-${v}`).click();
    }
    await expect(toasts(page)).toHaveCount(3);
    await expect(
      toast(page, "Event start time cannot be earlier than 8am")
    ).toHaveCount(0);

    await toasts(page).first().getByRole("button", { name: "Close" }).click();
    await expect(
      toast(page, "Event start time cannot be earlier than 8am")
    ).toBeVisible();
    await expect(toasts(page)).toHaveCount(3);
  });
});

test.describe("dismissed by keyboard", () => {
  test("Alt+T focuses the newest toast and Escape closes it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "variants");
    const trigger = page.locator("#sonner-variant-success");
    await trigger.click();
    await page.locator("#sonner-variant-info").click();
    await expect(toasts(page)).toHaveCount(2);
    await trigger.focus();

    await page.keyboard.press("Alt+KeyT");
    const newest = toast(page, "Be at the area");
    await expect(newest).toBeFocused();

    await page.keyboard.press("Escape");
    await expect(newest).toHaveCount(0);
    // Focus moves to the toast left, then back where it was.
    const other = toasts(page).first();
    await expect(other).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(toasts(page)).toHaveCount(0);
    await expect(trigger).toBeFocused();
  });

  test("the close button closes it with Enter", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "variants");
    await page.locator("#sonner-variant-default").click();
    const t = toast(page, "Event has been created");
    await expect(t).toBeVisible();

    const close = t.getByRole("button", { name: "Close" });
    await close.focus();
    await page.keyboard.press("Enter");
    await expect(t).toHaveCount(0);
  });
});

test.describe("auto-hide", () => {
  test("hides after its duration", async ({ page, gotoExample }) => {
    await gotoExample("sonner", "push_event");
    await page.locator("#sonner-push").click();
    const t = toast(page, "Event has been created");
    await expect(t).toBeVisible();
    await expect(t).toHaveCount(0, { timeout: SHORT + 2000 });
  });

  test("paused while hovered, hides after the pointer leaves", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "push_event");
    await page.locator("#sonner-push").click();
    const t = toast(page, "Event has been created");
    await expect(t).toBeVisible();
    await t.hover();
    await expect(region(page)).toHaveAttribute("data-paused", "");

    await page.waitForTimeout(SHORT + 1000);
    await expect(t).toBeVisible();

    await page.mouse.move(5, 5);
    await expect(t).toHaveCount(0, { timeout: SHORT + 2000 });
  });

  test("paused while focus is inside, hides after focus leaves", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "push_event");
    const trigger = page.locator("#sonner-push");
    await trigger.click();
    const t = toast(page, "Event has been created");
    await expect(t).toBeVisible();
    // Keep the pointer away from the toast, so only focus pauses it.
    await page.mouse.move(5, 5);
    await page.keyboard.press("Alt+KeyT");
    await expect(t).toBeFocused();

    await page.waitForTimeout(SHORT + 1000);
    await expect(t).toBeVisible();

    await trigger.focus();
    await expect(t).toHaveCount(0, { timeout: SHORT + 2000 });
  });
});

test.describe("the flash", () => {
  test("a flash set before push_navigate shows on the next page exactly once", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "flash");
    await page.locator("#sonner-flash-save").click();
    await expect(page).toHaveURL(/\/examples\/sonner\/variants/);

    const t = toast(page, "Saved. This is the next page.");
    await expect(t).toBeVisible();
    await expect(t).toHaveCount(1);
    await expect(t).toHaveAttribute("data-variant", "success");

    // The hook cleared the flash on the server: the hidden copy is gone.
    await expect(page.locator("#toaster [data-flash]")).toHaveCount(0);
    await expect(region(page)).not.toHaveAttribute("data-flash-sig", /./);

    // A server patch (a toast from push_event) does not bring it back.
    await t.getByRole("button", { name: "Close" }).click();
    await expect(t).toHaveCount(0);
    await page.locator("#sonner-variant-info").click();
    await expect(toast(page, "Be at the area")).toBeVisible();
    await page.waitForTimeout(500);
    await expect(toast(page, "Saved. This is the next page.")).toHaveCount(0);
  });

  test("a toast shown before a navigation is not shown again after it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "flash");
    await page.locator("#sonner-flash-error").click();
    const t = toast(page, "The payment failed.");
    await expect(t).toBeVisible();
    await expect(t).toHaveAttribute("data-variant", "error");
    await expect(page.locator("#toaster [data-flash]")).toHaveCount(0);

    await page.locator("#sonner-flash-continue").click();
    await expect(page).toHaveURL(/\/examples\/sonner\/variants/);
    await expect(page.locator("#sonner-variant-info")).toBeVisible();
    await page.waitForTimeout(500);
    await expect(toast(page, "The payment failed.")).toHaveCount(0);
  });
});

test.describe("push_event", () => {
  test("the action button sends its event to the component and closes the toast", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "action");
    await page.locator("#sonner-archive").click();
    await expect(page.locator("#sonner-archived")).toHaveText("Archived: 1");

    const t = toast(page, "Message archived");
    await t.getByRole("button", { name: "Undo" }).click();
    await expect(page.locator("#sonner-undone")).toHaveText("Undone: 1");
    await expect(page.locator("#sonner-archived")).toHaveText("Archived: 0");
    await expect(t).toHaveCount(0);
  });

  test("a loading toast turns into a success toast in place", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "promise_like");
    await page.locator("#sonner-save").click();

    const t = toasts(page);
    await expect(t).toHaveCount(1);
    await expect(t).toHaveAttribute("data-variant", "loading");
    await expect(t).toContainText("Saving settings…");
    const handle = await t.elementHandle();

    await expect(t).toHaveAttribute("data-variant", "success", {
      timeout: 5000,
    });
    await expect(t).toContainText("Settings saved");
    await expect(t).toHaveCount(1);
    // The same element, updated, not a second toast.
    expect(
      await handle!.evaluate((el) => el.getAttribute("data-variant"))
    ).toBe("success");
  });
});

test.describe("motion", () => {
  const glide = (page: Page) =>
    page.evaluate(async () => {
      const first = () =>
        document.querySelector("#toaster [data-slot=toast]")!.getBoundingClientRect().top;
      const start = first();
      const tops: number[] = [];
      (document.querySelector("#sonner-variant-info") as HTMLElement).click();
      const end = performance.now() + 1200;
      while (performance.now() < end) {
        await new Promise(requestAnimationFrame);
        tops.push(first());
      }
      const last = tops.at(-1)!;
      return { moved: start - last, between: tops.filter((t) => t < start - 2 && t > last + 2).length };
    });

  test("a toast makes room for the next one in steps, not in a jump", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("sonner", "variants");
    await page.locator("#sonner-variant-success").click();
    await settled(page);
    const { moved, between } = await glide(page);
    expect(moved).toBeGreaterThan(40);
    expect(between).toBeGreaterThan(0);
  });

  test("under reduced motion it is there at once", async ({ page, gotoExample }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("sonner", "variants");
    await page.locator("#sonner-variant-success").click();
    await settled(page);
    const { moved, between } = await glide(page);
    expect(moved).toBeGreaterThan(40);
    expect(between).toBe(0);
  });
});

test.describe("reduced motion", () => {
  test("toasts show and close with no transition", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("sonner", "variants");
    await page.locator("#sonner-variant-default").click();
    const t = toasts(page).first();
    await expect(t).toHaveAttribute("data-state", "open");
    const property = await t.evaluate(
      (el) => getComputedStyle(el).transitionProperty
    );
    expect(property).toBe("none");
    await t.getByRole("button", { name: "Close" }).click();
    // Removed at once, with no closing fade.
    await expect(page.locator('#toaster [data-slot="toast"]')).toHaveCount(0, {
      timeout: 100,
    });
  });
});

test.describe("accessibility", () => {
  for (const example of EXAMPLES) {
    test(`${example}: axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("sonner", example, { theme });
        await axeCheck(page);
      });
    });
  }

  test("every variant shown at once, with an action: axe in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sonner", "variants", { theme });
      await page.locator("#sonner-variant-success").click();
      await page.locator("#sonner-variant-warning").click();
      await page.locator("#sonner-variant-error").click();
      await expect(toasts(page)).toHaveCount(3);
      // Hold them open while axe runs.
      await toasts(page).first().hover();
      await settled(page);
      await axeCheck(page);

      await gotoExample("sonner", "action", { theme });
      await page.locator("#sonner-archive").click();
      await expect(toast(page, "Message archived")).toBeVisible();
      await toasts(page).first().hover();
      await settled(page);
      await axeCheck(page);
    });
  });
});
