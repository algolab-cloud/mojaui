// Filter builder (class C through popover): the steps by pointer and by key, chips that are
// changed and removed, all or any, a refusal, a patch in the middle, and the focus.
import { test, expect, type Page } from "../fixtures/moja";

const add = (page: Page) => page.getByRole("button", { name: "Add filter" });
const chips = (page: Page) => page.locator("[data-chip]");
const chip = (page: Page, i: number) =>
  chips(page).nth(i).getByRole("button").first();
const rows = (page: Page) => page.locator("#invoices li");
const choice = (page: Page, name: string) =>
  page
    .locator("[data-steps]:visible")
    .getByRole("button", { name, exact: true });

for (const example of ["basic", "url", "many_fields", "options", "rtl"]) {
  test(`${example}: no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("filter_builder", example, { theme });
      await axeCheck(page);
    });
  });
}

test("three steps with the pointer make a chip, and the list follows", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("filter_builder", "basic");
  await expect(rows(page)).toHaveCount(2);
  await add(page).click();
  await axeCheck(page);
  await choice(page, "Amount").click();
  await choice(page, "is more than").click();
  await axeCheck(page);
  const value = page.getByRole("spinbutton", { name: "Amount: Value" });
  await expect(value).toBeFocused();
  // An empty value is asked for, not sent.
  await choice(page, "Apply").click();
  await expect(value).toHaveAttribute("aria-invalid", "true");
  await value.fill("300000");
  await choice(page, "Apply").click();
  await expect(chip(page, 1)).toHaveText(/Amount\s+is more than\s+300,000 TZS/);
  await expect(rows(page)).toHaveCount(1);
  await expect(add(page)).toBeFocused();

  // Any of them.
  await page
    .getByRole("combobox", { name: "How the filters are put together" })
    .selectOption("any");
  await expect(rows(page)).toHaveCount(5);
});

test("the same with keys only", async ({ page, gotoExample }) => {
  await gotoExample("filter_builder", "basic");
  await add(page).focus();
  await page.keyboard.press("Enter");
  await expect(choice(page, "Tenant")).toBeFocused();
  await page.keyboard.press("ArrowUp");
  await expect(choice(page, "Due date")).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(choice(page, "contains")).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(
    page.getByRole("textbox", { name: "Tenant: Value" }),
  ).toBeFocused();
  await page.keyboard.type("juma");
  await page.keyboard.press("Enter");
  await expect(chip(page, 1)).toHaveText(/Tenant\s+contains\s+juma/);
  await expect(rows(page)).toHaveCount(1);
  await expect(add(page)).toBeFocused();

  // Delete on a chip takes it away, and the focus goes to the one that is left.
  await chip(page, 1).focus();
  await page.keyboard.press("Delete");
  await expect(chips(page)).toHaveCount(1);
  await expect(chip(page, 0)).toBeFocused();
  await page.keyboard.press("Backspace");
  await expect(chips(page)).toHaveCount(0);
  await expect(add(page)).toBeFocused();
  await expect(rows(page)).toHaveCount(5);
});

test("a chip opens at its value and is changed, one step back too", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_builder", "basic");
  await chip(page, 0).click();
  await expect(choice(page, "Overdue")).toHaveAttribute("aria-current", "true");
  await expect(choice(page, "Overdue")).toBeFocused();
  await choice(page, "Back").click();
  await expect(choice(page, "is")).toHaveAttribute("aria-current", "true");
  await choice(page, "is any of").click();
  // The value that was there is still chosen.
  const overdue = page.getByRole("checkbox", { name: "Overdue" });
  await expect(overdue).toBeChecked();
  await overdue.uncheck();
  await page.getByRole("checkbox", { name: "Paid", exact: true }).check();
  await page.getByRole("checkbox", { name: "Not paid yet" }).check();
  await choice(page, "Apply").click();
  await expect(chip(page, 0)).toHaveText(
    /Status\s+is any of\s+Paid, Not paid yet/,
  );
  await expect(chip(page, 0)).toBeFocused();
  await expect(rows(page)).toHaveCount(3);
  // Opened again it shows what is chosen; Escape changes nothing.
  await chip(page, 0).click();
  await expect(
    page.getByRole("checkbox", { name: "Paid", exact: true }),
  ).toBeChecked();
  await expect(
    page.getByRole("checkbox", { name: "Overdue" }),
  ).not.toBeChecked();
  await page.getByRole("checkbox", { name: "Overdue" }).check();
  await page.keyboard.press("Escape");
  await expect(rows(page)).toHaveCount(3);
  await chip(page, 0).click();
  await expect(
    page.getByRole("checkbox", { name: "Overdue" }),
  ).not.toBeChecked();
});

test("the same chip is changed twice, with all its parts there", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_builder", "basic");
  const box = (name: string) =>
    page.getByRole("checkbox", { name, exact: true });
  await chip(page, 0).click();
  await choice(page, "Back").click();
  await choice(page, "is any of").click();
  await box("Paid").check();
  await choice(page, "Apply").click();
  await expect(chip(page, 0)).toHaveText(/is any of\s+Paid, Overdue/);
  for (const name of ["Not paid yet", "Overdue"]) {
    await chip(page, 0).click();
    await expect(choice(page, "Back")).toBeVisible();
    await expect(choice(page, "Apply")).toHaveText("Apply");
    await expect(page.getByRole("checkbox")).toHaveCount(3);
    await expect(box("Paid")).toBeChecked();
    await box(name).setChecked(name !== "Overdue");
    await choice(page, "Apply").click();
    await expect(chip(page, 0)).toBeFocused();
  }
  await expect(chip(page, 0)).toHaveText(/is any of\s+Paid, Not paid yet/);
});

test("a key right after the opening is not lost", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_builder", "basic");
  await add(page).focus();
  // Pressed as soon as the box has the focus, before its opening is told.
  await page.evaluate(() => {
    const down = (e: FocusEvent) => {
      const el = e.target as HTMLElement;
      if (!el.closest("[data-steps]")) return;
      document.removeEventListener("focusin", down);
      queueMicrotask(() =>
        document.activeElement!.dispatchEvent(
          new KeyboardEvent("keydown", {
            key: "ArrowUp",
            bubbles: true,
            cancelable: true,
          }),
        ),
      );
    };
    document.addEventListener("focusin", down);
  });
  await page.keyboard.press("Enter");
  await expect(choice(page, "Due date")).toBeFocused();
  await page.waitForTimeout(200);
  await expect(choice(page, "Due date")).toBeFocused();
});

test("a step and a half-typed value live through a patch", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("filter_builder", "basic");
  await add(page).click();
  await choice(page, "Tenant").click();
  await choice(page, "starts with").click();
  const value = page.getByRole("textbox", { name: "Tenant: Value" });
  await value.fill("Ne");
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(value).toHaveValue("Ne");
  await expect(value).toBeFocused();
  await value.press("Enter");
  await expect(chip(page, 1)).toHaveText(/Tenant\s+starts with\s+Ne/);
});

test("two quick changes do not undo each other", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_builder", "url");
  await page.evaluate(() => (window as any).liveSocket.enableLatencySim(300));
  await page.evaluate(() => {
    for (const el of document.querySelectorAll<HTMLElement>("[data-remove]"))
      el.click();
  });
  await expect(chips(page)).toHaveCount(0);
  await page.waitForTimeout(700);
  await expect(chips(page)).toHaveCount(0);
  await page.evaluate(() => (window as any).liveSocket.disableLatencySim());
});

test("a refused filter does not stay, and the next change starts from the server's", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("filter_builder", "url");
  const free = async () => {
    await add(page).click();
    await choice(page, "Free now").click();
    // One operator is no question.
    await choice(page, "Yes").click();
  };
  await free();
  await expect(chips(page)).toHaveCount(3);
  await expect(page.locator("#example-kept")).toContainText(
    '"operator" => "is"',
  );
  await free();
  await page.waitForTimeout(400);
  await expect(chips(page)).toHaveCount(3);
  await chips(page).nth(0).locator("[data-remove]").click();
  await expect(chips(page)).toHaveCount(2);
  await page.getByRole("button", { name: "Clear filters" }).click();
  await expect(chips(page)).toHaveCount(0);
  await expect(add(page)).toBeFocused();
});

test("long lists are searched", async ({ page, gotoExample }) => {
  await gotoExample("filter_builder", "many_fields");
  await add(page).click();
  const fields = page.getByRole("textbox", { name: "Search a field" });
  await expect(fields).toBeFocused();
  await fields.fill("zzz");
  await expect(
    page
      .locator("[data-steps]:visible")
      .getByText("No results")
      .filter({ visible: true }),
  ).toBeVisible();
  await fields.fill("reg");
  await fields.press("Enter");
  await choice(page, "is").click();
  await page.getByRole("textbox", { name: "Search a value" }).fill("mwa");
  await expect(choice(page, "Mwanza")).toBeVisible();
  await expect(choice(page, "Tanga")).toBeHidden();
  await page.keyboard.press("ArrowDown");
  await expect(choice(page, "Mwanza")).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(chip(page, 0)).toHaveText(/Region\s+is\s+Mwanza/);
});

test("a phone has room for it", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 700 });
  await gotoExample("filter_builder", "url");
  await chip(page, 1).click();
  await expect(page.locator("[data-steps]:visible")).toBeInViewport({
    ratio: 1,
  });
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(390);
});
