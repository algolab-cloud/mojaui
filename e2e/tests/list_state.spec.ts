// List state (class A): axe on every example in both themes, the retry from the
// keyboard, and the Kiswahili texts.
import { test, expect } from "../fixtures/moja";

for (const example of ["empty", "error", "loading"] as const) {
  test(`the ${example} example has no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("list_state", example, { theme });
      await axeCheck(page);
    });
  });
}

test("Try again works from the keyboard and shows the loading rows", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("list_state", "error");
  await expect(page.getByRole("alert")).toContainText("Could not load.");
  await page.getByRole("button", { name: "Try again" }).focus();
  await page.keyboard.press("Enter");
  await expect(page.locator("[data-slot=list-skeleton-row]")).toHaveCount(3);
  await expect(page.getByRole("alert")).toHaveCount(0);
});

test("the texts in Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("list_state", "error", { locale: "sw" });
  await expect(page.getByRole("button", { name: "Jaribu tena" })).toBeVisible();
  await gotoExample("list_state", "empty", { locale: "sw" });
  await expect(page.getByText("Hakuna simu bado")).toBeVisible();
});
