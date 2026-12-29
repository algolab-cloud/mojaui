// The entrance of a chart: the finished drawing is uncovered, once, when it is
// first seen, and not at all without movement.
import type { Page } from "@playwright/test";
import { test, expect } from "../fixtures/moja";

const canvas = '[data-slot="chart"] [data-options]';

// The hook is told to begin again, with the look a server would have sent. Returns
// what is running right after it.
async function reveal(page: Page, look: object, style = "") {
  await expect(page.locator(`${canvas}[data-state="ready"] svg`)).toBeAttached();
  return page.locator(canvas).evaluate(
    (node, [look, style]) => {
      const el = node as HTMLElement;
      const hook: any = Object.values((window as any).liveSocket.main.viewHooks).find((h: any) => h.el === el);
      el.closest<HTMLElement>("[data-slot=chart]")!.style.cssText += style as string;
      el.dataset.look = JSON.stringify({ ...JSON.parse(el.dataset.look!), ...(look as object) });
      hook.revealed = false;
      hook.reveal();
      return el.getAnimations().length;
    },
    [look, style] as const,
  );
}

const running = (page: Page) =>
  page.locator(canvas).evaluate((el) => el.getAnimations().map((a) => a.playState));

test.beforeEach(async ({ gotoExample }) => {
  await gotoExample("chart", "bar");
});

for (const kind of ["start", "end", "center", "edges", "up", "sweep"]) {
  test(`${kind}: half way a part is covered, at the end nothing is`, async ({ page }) => {
    // seen only when scrolled to, so the entrance stands still until then
    expect(await reveal(page, { reveal: kind }, ";margin-top:3000px")).toBe(1);
    const half = await page.locator(canvas).evaluate((el) => {
      const [entrance] = el.getAnimations();
      entrance.currentTime = 400;
      const style = getComputedStyle(el);
      const seen = [style.clipPath, style.maskSize, style.getPropertyValue("--moja-sweep")].join(" ");
      entrance.currentTime = 0;
      return seen;
    });
    // clip, mask size or angle: a value in the middle, not one of the ends
    const numbers = (half.match(/[\d.]+(?=%|deg)/g) ?? []).map(Number);
    expect(numbers.some((n) => n > 4 && n < 355 && n !== 50 && n !== 50.5 && n !== 100), half).toBe(true);
    await page.locator('[data-slot="chart"]').scrollIntoViewIfNeeded();
    await expect.poll(() => running(page)).toEqual([]);
    const after = await page.locator(canvas).evaluate((el) => [getComputedStyle(el).clipPath, (el as HTMLElement).style.mask]);
    expect(after).toEqual(["none", ""]);
  });
}

test("below the fold it waits until it is seen", async ({ page }) => {
  await reveal(page, { reveal: "start" }, ";margin-top:3000px");
  await page.waitForTimeout(1500);
  expect(await running(page)).toEqual(["paused"]);
  await page.locator('[data-slot="chart"]').scrollIntoViewIfNeeded();
  await expect.poll(() => running(page)).toEqual([]);
});

test("under reduced motion the chart is simply there", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" });
  expect(await reveal(page, { reveal: "start" })).toBe(0);
});

test("with --motion: 0 the chart is simply there", async ({ page }) => {
  expect(await reveal(page, { reveal: "sweep" }, ";--motion:0")).toBe(0);
});

test("while it loads nothing is revealed; then it is, once", async ({ page }) => {
  expect(await reveal(page, { reveal: "start", loading: true })).toBe(0);
  const update = (look: object) =>
    page.locator(canvas).evaluate((node, look) => {
      const el = node as HTMLElement;
      const hook: any = Object.values((window as any).liveSocket.main.viewHooks).find((h: any) => h.el === el);
      el.dataset.look = JSON.stringify({ ...JSON.parse(el.dataset.look!), ...look });
      hook.updated();
      return el.getAnimations().length;
    }, look);
  expect(await update({ loading: false })).toBe(1);
  await expect.poll(() => running(page)).toEqual([]);
  expect(await update({ glow: true })).toBe(0);
});
