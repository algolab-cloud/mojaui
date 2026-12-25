// app_inbox (block): a list and the open message,
// and axe on every example: light on a wide screen, dark on a phone in Kiswahili.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "empty", "error", "loading"] as const;

for (const example of EXAMPLES)
  test(`app_inbox/${example} passes axe and fits, wide and on a phone`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoExample("app_inbox", example, {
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

test("a message opens beside the list and is read", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("app_inbox", "basic");
  const first = page.locator("#example-block-message-1");
  await expect(first).toContainText("Unread");
  await first.click();
  await expect(first).toHaveAttribute("aria-current", "true");
  await expect(first).not.toContainText("Unread");
  await expect(page.getByText("Are they ready?").last()).toBeVisible();
  await page.getByLabel("Your answer").fill("Yes, come at four.");
  await page.getByRole("button", { name: "Answer", exact: true }).click();
  await expect(page.getByText("Sent.", { exact: true })).toBeVisible();
});

test("the search, what is unread, and an empty folder", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("app_inbox", "basic");
  const list = page.locator("a[id^=example-block-message-]");
  await page.getByRole("button", { name: "Unread" }).click();
  await expect(list).toHaveCount(2);
  await page.getByRole("button", { name: "All", exact: true }).click();
  await page.locator("#example-block-search-q").fill("daudi");
  await expect(list).toHaveCount(1);
  await page.locator("#example-block-search-q").fill("zzz");
  await expect(page.locator("#example-block")).toContainText("No message fits");
  await page.locator("#example-block-search-q").fill("");
  await page.locator("#example-block-folder-bin").click();
  await expect(page.locator("#example-block-list-title")).toContainText("Bin");
  await expect(list).toHaveCount(0);
});

test("on a phone there is one pane at a time, and a way back", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("app_inbox", "basic");
  const second = page.locator("#example-block-message-2");
  await second.click();
  await expect(second).toBeHidden();
  await expect(page.getByLabel("Your answer")).toBeVisible();
  await page.locator("#example-block-back").click();
  await expect(second).toBeVisible();
});
