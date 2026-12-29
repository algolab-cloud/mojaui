// Hold button (class B): held to the end it confirms once, let go early it does not,
// by mouse and by key, and a plain click from assistive technology asks again.
import { test, expect, type Page } from "../fixtures/moja";

const button = (page: Page) =>
  page.getByRole("button", { name: "Hold to delete" });
const count = (page: Page) => page.getByText("Deleted:");

test("no serious or critical finding, at rest and held", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("hold_button", "basic", { theme });
    await axeCheck(page);
    // The words stay readable on the colour that fills the button.
    await button(page).evaluate((el) => {
      const fill = el.querySelector<HTMLElement>(
        '[data-slot="hold-button-fill"]',
      )!;
      fill.style.width = "100%";
      fill.style.transition = "none";
    });
    await axeCheck(page);
  });
});

test("held to the end with the mouse it confirms once; let go early it does not", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("hold_button", "basic");
  await button(page).hover();
  await page.mouse.down();
  await expect(button(page)).toHaveAttribute("data-holding", "");
  await page.waitForTimeout(300);
  await page.mouse.up();
  await expect(button(page)).not.toHaveAttribute("data-holding", "");
  await page.waitForTimeout(1300);
  await expect(count(page)).toHaveText("Deleted: 0");

  await page.mouse.down();
  await expect(count(page)).toHaveText("Deleted: 1");
  // Still held: not a second time.
  await page.waitForTimeout(1500);
  await page.mouse.up();
  await expect(count(page)).toHaveText("Deleted: 1");
});

for (const key of ["Enter", "Space"]) {
  test(`${key} held to the end confirms once; Escape takes it back`, async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("hold_button", "basic");
    await button(page).focus();
    await page.keyboard.down(key);
    await page.keyboard.press("Escape");
    await page.keyboard.up(key);
    await page.waitForTimeout(1300);
    await expect(count(page)).toHaveText("Deleted: 0");

    await page.keyboard.down(key);
    await expect(count(page)).toHaveText("Deleted: 1");
    await page.keyboard.up(key);
    await page.waitForTimeout(200);
    await expect(count(page)).toHaveText("Deleted: 1");
  });
}

test("a click from assistive technology asks, and the second one confirms", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("hold_button", "basic");
  const click = () => button(page).evaluate((el: HTMLElement) => el.click());
  await click();
  const status = page.locator('[data-slot="hold-button-status"]');
  await expect(status).toHaveText("Press again to confirm");
  await expect(count(page)).toHaveText("Deleted: 0");
  await click();
  await expect(count(page)).toHaveText("Deleted: 1");
  await expect(status).toHaveText("");
});
