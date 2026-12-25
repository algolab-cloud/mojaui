// app_settings (block): sections, and a bar when there is something to save,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading"] as const;

for (const example of EXAMPLES)
  test(`app_settings/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("app_settings", example, {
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

test("the bar comes with a change, and goes when it is saved or left", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("app_settings", "basic");
  const [bar, name] = [
    page.locator("[data-slot=save-bar]"),
    page.locator("#example-form_name"),
  ];
  await expect(bar).toHaveCount(0);
  const before = await name.inputValue();
  await name.fill("Another name");
  await expect(bar).toBeInViewport();
  await bar.getByRole("button", { name: "Discard" }).click();
  await expect(bar).toHaveCount(0);
  await expect(name).toHaveValue(before);
  await name.fill("Another name");
  await bar.locator("button[type=submit]").click();
  await expect(bar).toHaveCount(0);
  await expect(name).toHaveValue("Another name");
});

test("a section is a page of its own", async ({ page, gotoExample }) => {
  await gotoExample("app_settings", "basic");
  const look = page.locator("#example-block-section-look");
  await look.click();
  await expect(look).toHaveAttribute("aria-current", "page");
  await expect(page).toHaveURL(/look/);
});

test("on a phone every section can be reached", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("app_settings", "basic");
  const last = page.locator("#example-block-section-billing");
  await last.scrollIntoViewIfNeeded();
  await last.click();
  await expect(last).toHaveAttribute("aria-current", "page");
});
