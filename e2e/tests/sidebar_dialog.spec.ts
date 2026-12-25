// sidebar_dialog (block): settings with their own menu, in a dialog,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading"] as const;

for (const example of EXAMPLES)
  test(`sidebar_dialog/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("sidebar_dialog", example, {
        theme,
        locale: theme === "dark" ? "sw" : "en",
      });
      await expect(
        page.locator("#example-root, [id^=example]").first(),
      ).toBeAttached();
      // The colours fade from one theme to the other.
      await page.waitForTimeout(250);
      await axeCheck(page);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    });
  });

test("opens, changes section, and gives the focus back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_dialog", "basic");
  const open = page.locator("#example-settings-trigger-button");
  await open.click();
  const dialog = page.getByRole("dialog");
  await expect(dialog).toBeVisible();
  const look = page.locator("#example-settings-section-look");
  await look.click();
  await expect(look).toHaveAttribute("aria-current", "true");
  await expect(page.locator("#example-settings-heading")).toContainText(
    "Appearance",
  );
  await page.keyboard.press("Escape");
  await expect(dialog).toBeHidden();
  await expect(open).toBeFocused();
});

test("on a phone every section can be reached", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_dialog", "basic");
  await page.locator("#example-settings-trigger-button").click();
  const last = page.locator("#example-settings-section-advanced");
  await last.scrollIntoViewIfNeeded();
  await last.click();
  await expect(page.locator("#example-settings-heading")).toContainText(
    "Advanced",
  );
  const box = (await page.getByRole("dialog").boundingBox())!;
  expect(box.x).toBeGreaterThanOrEqual(0);
  expect(box.x + box.width).toBeLessThanOrEqual(390);
});

test("the open dialog passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("sidebar_dialog", "basic", { theme });
    await page.locator("#example-settings-trigger-button").click();
    await expect(page.locator("#example-settings-heading")).toBeVisible();
    await page.waitForTimeout(300);
    await axeCheck(page);
  });
});
