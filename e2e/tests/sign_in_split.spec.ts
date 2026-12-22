// sign_in_split (block): two halves where there is room, one where there is not, the
// form still working, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "picture", "second_step"] as const;

for (const example of EXAMPLES) {
  test(`sign_in_split/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sign_in_split", example, { theme });
      await expect(page.locator("#example-block form")).toBeAttached();
      await axeCheck(page);
    });
  });
}

test("shows the second half only where there is room", async ({
  page,
  gotoExample,
}) => {
  const aside = page.locator("[data-slot=auth-aside]");
  await page.setViewportSize({ width: 1280, height: 800 });
  await gotoExample("sign_in_split", "basic");
  await expect(aside).toBeVisible();

  await page.setViewportSize({ width: 390, height: 844 });
  await expect(aside).toBeHidden();
  await expect(page.locator("#example-block form")).toBeVisible();
  const width = await page.evaluate(() => document.documentElement.scrollWidth);
  expect(width).toBeLessThanOrEqual(390);
});

test("the aside's side follows the writing direction", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 1280, height: 800 });
  await gotoExample("sign_in_split", "basic");
  const gap = async () => {
    const form = (await page.locator("#example-block form").boundingBox())!;
    const aside = (await page.locator("[data-slot=auth-aside]").boundingBox())!;
    return Math.sign(aside.x - form.x);
  };
  const ltr = await gap();
  await page.evaluate(() => document.documentElement.setAttribute("dir", "rtl"));
  expect(await gap()).toBe(-ltr);
});

test("takes the second step in its half", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("sign_in_split", "second_step");
  await page.locator("#step_email").fill("a@example.com");
  await page.locator("#step_password").fill("long enough");
  await page.keyboard.press("Enter");
  await expect(page.locator("#step_code")).toBeFocused();
  await axeCheck(page);
  await page.keyboard.type("123456");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-done")).toBeVisible();
});
