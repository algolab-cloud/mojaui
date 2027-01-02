// What tests/emoji_picker.spec.ts checks of the quick row, with a wait for the picker to
// have closed (see skips/emoji_picker.json).
import { test, expect } from "../fixtures/moja";

test("the quick row opens into all emoji, and is short again once it has closed", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("emoji_picker", "reactions");
  const add = page.getByRole("button", { name: "Add a reaction" });
  const search = page.locator("[data-search]");
  await add.click();
  await expect(search).toBeHidden();
  await page.getByRole("button", { name: "All emoji" }).click();
  await expect(search).toBeFocused();
  await expect(page.getByRole("gridcell").first()).toBeVisible();
  const box = (await page.locator("[data-slot=emoji-picker]").boundingBox())!;
  const view = page.viewportSize()!;
  expect(box.x).toBeGreaterThanOrEqual(0);
  expect(box.x + box.width).toBeLessThanOrEqual(view.width);
  expect(box.y + box.height).toBeLessThanOrEqual(view.height);
  await search.fill("rocket");
  await search.press("Enter");
  await expect(
    page.locator("[data-slot=emoji-reaction]", { hasText: "🚀" }),
  ).toBeVisible();
  await expect(search).toBeHidden();
  await add.click();
  await expect(page.locator("[data-quick]").first()).toBeVisible();
  await expect(search).toBeHidden();
});
