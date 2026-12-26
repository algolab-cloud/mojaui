// A theme from the builder, worn by the whole docs site, and the way back.
import { type Locator } from "@playwright/test";
import { test, expect, gotoPage, at } from "../fixtures/moja";

const colour = (button: Locator) =>
  button.evaluate(async (el) => {
    await Promise.allSettled(el.getAnimations().map((a) => a.finished));
    return getComputedStyle(el).backgroundColor;
  });

test("the whole site wears it, through a visit of other pages, and takes it off @docs", async ({ page }) => {
  await gotoPage(page, "/themes");
  const side = page.locator("aside").first();
  await side.getByRole("button", { name: /^Theme colour/ }).click();
  await page.locator('#side-accent-form label:has(input[value="teal"])').click();
  await expect(page).toHaveURL(at(/\/themes\/a\w+/));
  await page.keyboard.press("Escape");
  const preview = page.frameLocator("#preview-light-cards");
  await expect(preview.locator("[data-phx-main].phx-connected")).toBeAttached();
  const teal = await colour(preview.getByRole("button", { name: "See the whole report" }));
  await side.getByRole("button", { name: "Use on this site" }).click();
  const bar = page.locator("#site-theme-bar");
  await expect(bar).toBeVisible();
  const own = () => colour(bar.getByRole("button", { name: "Back to normal" }));
  expect(await own()).toBe(teal);
  await gotoPage(page, "/components/button");
  expect(await own()).toBe(teal);
  await bar.getByRole("button", { name: "Back to normal" }).click();
  await expect(bar).toHaveCount(0);
  await expect(page).toHaveURL(at(/\/components\/button$/));
  await expect(page.locator("#site-theme")).toHaveCount(0);
});
