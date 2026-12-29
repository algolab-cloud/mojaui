// Swap (class A): one content shows, only that one is read, and the place keeps its size.
import { test, expect } from "../fixtures/moja";

test("no serious or critical finding", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("swap", "basic", { theme });
    await axeCheck(page);
  });
});

test("the server changes what shows; the size stays and only that one is visible", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("swap", "basic");
  const words = page.locator('[data-slot="swap"]').last();
  const size = await words.boundingBox();
  const next = page.getByRole("button", { name: "Next step" });
  for (const text of ["Being packed", "On its way", "Order received"]) {
    await next.click();
    await expect(words.getByText(text)).toBeVisible();
    await expect(words.locator(":scope > span:visible")).toHaveCount(1);
    expect(await words.boundingBox()).toEqual(size);
  }
});

test("a transition without a length of its own follows the switch", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("pagination", "basic");
  const length = () =>
    page
      .locator('[data-slot="pagination-link"]')
      .first()
      .evaluate((el) => getComputedStyle(el).transitionDuration);
  const usual = await length();
  await page.addStyleTag({ content: "html:root { --motion: 0 }" });
  expect(usual).toBe("0.15s");
  expect(await length()).toBe("0s");
});
