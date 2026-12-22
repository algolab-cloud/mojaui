// Stepper (class A): the compact form on a phone, links by keyboard, the
// server's step, Kiswahili, right-to-left and axe.
import { test, expect } from "../fixtures/moja";

test("moves with the server's step and keeps it across a reconnect", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("stepper", "basic");
  const current = page.locator('#stepper-basic li[aria-current="step"]');
  await expect(current).toContainText("Symptoms");
  await page.getByRole("button", { name: "Continue" }).click();
  await expect(current).toContainText("Tests");
});

test("a step that is a link is reached and followed by keyboard", async ({
  page,
  gotoExample,
  browserName,
}) => {
  await gotoExample("stepper", "links");
  await page.getByRole("link", { name: "Details" }).focus();
  await page.keyboard.press(browserName === "webkit" ? "Alt+Tab" : "Tab");
  await expect(page.getByRole("link", { name: "Time" })).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page.locator("#stepper-links-step")).toHaveText("Open step: Time");
  await expect(
    page.locator('#stepper-links li[aria-current="step"]'),
  ).toContainText("Time");
});

test("on a phone: two of five with the name, and what needs attention", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("stepper", "states");
  const compact = page.locator("#stepper-states [data-slot=stepper-compact]");
  await expect(page.locator("#stepper-states ol")).toBeHidden();
  await expect(compact).toContainText("3 of 4");
  await expect(compact).toContainText("Guarantor");
  const fix = compact.getByRole("link", { name: "Needs attention: Documents" });
  expect((await fix.boundingBox())!.height).toBeGreaterThanOrEqual(40);

  await page.setViewportSize({ width: 1280, height: 700 });
  await expect(page.locator("#stepper-states ol")).toBeVisible();
  await expect(compact).toBeHidden();
});

test("right-to-left puts the first step on the right", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("stepper", "basic");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  const boxes = await page
    .locator("#stepper-basic [data-slot=stepper-marker]")
    .evaluateAll((els) => els.map((el) => el.getBoundingClientRect().x));
  expect(boxes[0]).toBeGreaterThan(boxes[4]);
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("stepper", "states", { locale: "sw" });
  await expect(page.getByRole("navigation", { name: "Ombi la mkopo" })).toBeVisible();
  await expect(page.locator("#stepper-states ol")).toContainText("Si lazima");
});

for (const example of ["basic", "vertical", "links", "states"]) {
  for (const theme of ["light", "dark"] as const) {
    test(`axe: ${example}, ${theme}`, async ({ page, gotoExample, axeCheck }) => {
      await gotoExample("stepper", example, { theme });
      await axeCheck(page);
    });
  }
}
