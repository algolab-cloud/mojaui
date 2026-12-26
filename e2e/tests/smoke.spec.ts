import { test, expect } from "../fixtures/moja";

test("the home page loads and the LiveView connects", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
});
