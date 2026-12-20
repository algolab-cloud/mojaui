// Trace (class A): opens by keyboard alone, keeps what the person opened while
// the server counts, axe in both themes with every step open, and Kiswahili.
import { test, expect } from "../fixtures/moja";

test("steps open and close by keyboard, the inner ones too", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("trace", "basic");
  const thought = page.locator("#trace-thought-details");
  const calendar = page.locator("#trace-calendar-details");
  await expect(thought).not.toHaveAttribute("open");

  await thought.locator("summary").focus();
  await page.keyboard.press("Enter");
  await expect(thought).toHaveAttribute("open");
  await expect(page.getByText("The question is about")).toBeVisible();

  await calendar.locator("summary").focus();
  await page.keyboard.press("Space");
  await expect(page.getByText("The calendar did not answer")).toBeVisible();

  await page.locator("#trace-search-details > summary").focus();
  await page.keyboard.press("Enter");
  await expect(calendar).toBeHidden();
});

test("a step stays as the person left it while the server updates", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("trace", "basic");
  await page.locator("#trace-thought summary").click();
  await page.locator("#trace-search-details > summary").click();
  await serverTickWhileOpen(page);
  await expect(page.locator("#trace-thought-details")).toHaveAttribute("open");
  await expect(page.locator("#trace-search-details")).not.toHaveAttribute(
    "open",
  );
  await expect(page.locator("#trace-write")).toContainText(/[1-9]\d* s/);
});

test("axe finds nothing with every step open, in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("trace", "basic", { theme });
    await page.locator("#trace-thought summary").click();
    await page.locator("#trace-calendar summary").click();
    await axeCheck(page);
  });
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("trace", "basic", { locale: "sw" });
  await expect(page.locator("#trace-write")).toContainText("Inaendelea");
  await expect(page.locator("#trace-search > details > summary")).toContainText(
    "sek. 1.2",
  );
});

test("a closed step inside an open one has the closed arrow", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("trace", "basic");
  const arrow = (id: string) =>
    page.locator(`#${id}-details > summary > svg`).last();
  await expect(arrow("trace-search")).toHaveCSS("rotate", "90deg");
  await expect(arrow("trace-calendar")).toHaveCSS("rotate", "none");
  await page.locator("#trace-calendar summary").click();
  await expect(arrow("trace-calendar")).toHaveCSS("rotate", "90deg");
});
