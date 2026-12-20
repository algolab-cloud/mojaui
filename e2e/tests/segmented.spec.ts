// Segmented: links with aria-current that patch, buttons with aria-pressed that
// reach the server, range buttons, the live dot, axe in both themes.
import { test, expect } from "../fixtures/moja";

for (const example of ["basic", "range"] as const) {
  test(`the ${example} example has no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("segmented", example, { theme });
      await expect(page.locator("[data-slot=segmented-tabs], [data-slot=range-buttons]").first()).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("the link form is a nav and changes the URL with no reload", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("segmented", "basic");
  const nav = page.locator("nav#seg-links");
  await expect(nav.locator("a[aria-current=page]")).toHaveText("All");
  await page.evaluate(() => ((window as any).__noReload = "still here"));
  await nav.getByRole("link", { name: "Missed" }).click();
  await expect(page).toHaveURL(/view=missed/);
  await expect(page.locator("#seg-view")).toHaveText("missed");
  await expect(nav.locator("a[aria-current=page]")).toHaveText("Missed");
  expect(await page.evaluate(() => (window as any).__noReload)).toBe("still here");
});

test("a track too narrow for its choices scrolls from the first one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("segmented", "basic");
  const nav = page.locator("nav#seg-links");
  await nav.evaluate((el) => (el.style.width = "70px"));
  const hidden = await nav.evaluate(
    (el) => el.getBoundingClientRect().left - el.firstElementChild!.getBoundingClientRect().left,
  );
  expect(hidden).toBeLessThanOrEqual(0);
});

test("the button form presses one and sends it to the server", async ({ page, gotoExample }) => {
  await gotoExample("segmented", "basic");
  const group = page.locator("#seg-buttons");
  await expect(group.locator("button[aria-pressed=true]")).toHaveText("Day");
  await group.getByRole("button", { name: "Week" }).click();
  await expect(page.locator("#seg-mode")).toHaveText("week");
  await expect(group.locator("button[aria-pressed=true]")).toHaveText("Week");
});

test("range buttons keyboard: Tab then Enter", async ({ page, gotoExample }) => {
  await gotoExample("segmented", "range");
  const b30 = page.getByRole("button", { name: "30D" });
  await b30.focus();
  await page.keyboard.press("Enter");
  await expect(b30).toHaveAttribute("aria-pressed", "true");
  await expect(page.getByRole("button", { name: "14D" })).toHaveAttribute("aria-pressed", "false");
});

test("the live dot pulses, and is still under reduced motion", async ({ page, gotoExample }) => {
  await gotoExample("segmented", "range");
  const dot = page.locator("#live-text i");
  expect(await dot.evaluate((el) => getComputedStyle(el).animationName)).toBe("pulse");
  await page.emulateMedia({ reducedMotion: "reduce" });
  expect(await dot.evaluate((el) => getComputedStyle(el).animationName)).toBe("none");
  await expect(page.locator("#live-bare .sr-only")).toHaveText("Live");
});

test("the names are in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("segmented", "range", { locale: "sw" });
  await expect(page.getByRole("group", { name: "Kipindi" })).toBeVisible();
  await expect(page.locator("#live-bare .sr-only")).toHaveText("Moja kwa moja");
});
