// Copy button (class B): it copies, shows the tick, says so, and says when it could not.
import { test, expect } from "../fixtures/moja";

test("no serious or critical finding", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("copy_button", "basic", { theme });
    await axeCheck(page);
  });
});

test("a press copies the value, says so and goes back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("copy_button", "basic");
  // The clipboard is stood in for: not every engine lets a test read it.
  await page.evaluate(() => {
    Object.defineProperty(navigator, "clipboard", {
      value: {
        writeText: async (text: string) => {
          document.body.dataset.copied = text;
        },
      },
    });
  });
  const button = page.getByRole("button", { name: "Copy the number" });
  await button.press("Enter");
  await expect(page.locator("body")).toHaveAttribute(
    "data-copied",
    "0712 345 678",
  );
  await expect(button).toHaveAttribute("data-copied", "");
  await expect(
    page.locator('[data-slot="copy-button-status"]').first(),
  ).toHaveText("Copied");
  await expect(button).not.toHaveAttribute("data-copied", "", {
    timeout: 4000,
  });
});

test("a refusal is said, and there is no tick", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("copy_button", "basic");
  await page.evaluate(() => {
    Object.defineProperty(navigator, "clipboard", {
      value: { writeText: () => Promise.reject(new Error("no")) },
    });
    document.execCommand = () => false;
  });
  const button = page.getByRole("button", { name: "Copy link" });
  const width = (await button.boundingBox())!.width;
  await button.click();
  await expect(
    page.locator('[data-slot="copy-button-status"]').last(),
  ).toHaveText("Could not copy");
  await expect(button).not.toHaveAttribute("data-copied", "");
  expect((await button.boundingBox())!.width).toBe(width);
});
