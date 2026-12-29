// Cascader (class C through popover): the levels by pointer and by key, the way back, the
// search, columns, the form, a refusal, a patch and right to left.
import { test, expect, type Page } from "../fixtures/moja";

const trigger = (page: Page, id: string) =>
  page.locator(`#${id}-popover-trigger-button`);
const option = (page: Page, name: string) =>
  page
    .locator("[data-panel]:visible [data-columns]")
    .getByRole("button", { name, exact: true });
const text = (page: Page, id: string) => page.locator(`#${id}-text`);

for (const example of [
  "basic",
  "columns",
  "form",
  "any_level",
  "server_value",
  "rtl",
]) {
  test(`${example}: no serious or critical finding, closed and open`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("cascader", example, { theme });
      await axeCheck(page);
      await page.getByRole("button").first().click();
      await expect(page.locator("[data-panel]:visible")).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("three levels with the pointer, and the way back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("cascader", "basic");
  await trigger(page, "place").click();
  await option(page, "Dar es Salaam").click();
  await option(page, "Temeke").click();
  await expect(option(page, "Mbagala")).toBeVisible();
  await page.getByRole("button", { name: "Back" }).click();
  // Back on the district it came from.
  await expect(option(page, "Temeke")).toBeFocused();
  await option(page, "Ilala").click();
  await option(page, "Upanga").click();
  await expect(text(page, "place")).toHaveText(
    "Dar es Salaam / Ilala / Upanga",
  );
  await expect(page.locator("#example-kept")).toHaveText("upanga");
  await expect(page.locator("#place-panel")).toBeHidden();
  await expect(trigger(page, "place")).toBeFocused();
  await expect(trigger(page, "place")).toHaveAccessibleName(
    "Ward: Dar es Salaam / Ilala / Upanga",
  );
  // Opened again, it is where the choice is.
  await trigger(page, "place").click();
  await expect(option(page, "Upanga")).toBeFocused();
  await expect(option(page, "Upanga")).toHaveAttribute("aria-current", "true");
});

test("the same with keys only", async ({ page, gotoExample }) => {
  await gotoExample("cascader", "basic");
  await trigger(page, "place").focus();
  await page.keyboard.press("Enter");
  await expect(option(page, "Dar es Salaam")).toBeFocused();
  await page.keyboard.press("End");
  await expect(option(page, "Mwanza")).toBeFocused();
  await page.keyboard.press("ArrowRight");
  await expect(option(page, "Ilemela")).toBeFocused();
  await expect(page.locator("#place-panel [data-status]")).toHaveText(
    "Mwanza: District",
  );
  await page.keyboard.press("ArrowLeft");
  await expect(option(page, "Mwanza")).toBeFocused();
  await page.keyboard.press("Enter");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(text(page, "place")).toHaveText("Mwanza / Nyamagana / Igoma");
  await expect(trigger(page, "place")).toBeFocused();
  await page.keyboard.press("Enter");
  await page.keyboard.press("Backspace");
  await page.keyboard.press("Escape");
  await expect(text(page, "place")).toHaveText("Mwanza / Nyamagana / Igoma");
});

test("opened again while it closes, it starts at the choice", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("cascader", "basic");
  await trigger(page, "place").click();
  await option(page, "Arusha").click();
  await expect(option(page, "Karatu")).toBeVisible();
  await page.keyboard.press("Escape");
  await trigger(page, "place").click();
  await expect(option(page, "Dar es Salaam")).toBeFocused();
  await expect(option(page, "Karatu")).toHaveCount(0);
});

test("the search looks through all levels, and lives through a patch", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("cascader", "basic");
  await trigger(page, "place").click();
  const search = page.getByRole("textbox", { name: "Search all levels" });
  await search.fill("k");
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(search).toHaveValue("k");
  await search.fill("ki");
  const results = page.locator("#place-panel [data-columns] button");
  await expect(results).toHaveCount(1);
  await expect(results.first()).toContainText("Mwanza / Ilemela");
  await expect(page.locator("#place-panel [data-status]")).toHaveText(
    "Results: 1",
  );
  await search.fill("zzz");
  await expect(
    page.locator("#place-panel").getByText("No results"),
  ).toBeVisible();
  await search.fill("ki");
  await search.press("Enter");
  await expect(text(page, "place")).toHaveText("Mwanza / Ilemela / Kirumba");
});

test("an open level stays through a patch", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("cascader", "basic");
  await trigger(page, "place").click();
  await option(page, "Arusha").click();
  await expect(option(page, "Arusha Mjini")).toBeFocused();
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(option(page, "Arusha Mjini")).toBeFocused();
});

test("columns side by side, and one at a time on a phone", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("cascader", "columns");
  const lists = page.locator("#columns-panel [data-columns] > ul");
  await expect(text(page, "columns")).toHaveText("Mikocheni");
  await trigger(page, "columns").click();
  await expect(lists).toHaveCount(3);
  await expect(lists.nth(1)).toHaveAttribute("aria-label", "District");
  await expect(option(page, "Dar es Salaam")).toHaveAttribute(
    "aria-expanded",
    "true",
  );
  await expect(option(page, "Mikocheni")).toBeFocused();
  await page.keyboard.press("ArrowLeft");
  await expect(lists).toHaveCount(2);
  await expect(option(page, "Kinondoni")).toBeFocused();
  await option(page, "Arusha").click();
  await expect(lists).toHaveCount(2);
  await expect(option(page, "Karatu")).toBeVisible();
  // A window that gets narrow while it is open.
  await page.setViewportSize({ width: 390, height: 700 });
  await expect(lists).toHaveCount(1);
  await page.keyboard.press("Escape");
  await expect(page.locator("#columns-panel")).toBeHidden();

  await trigger(page, "columns").click();
  await expect(lists).toHaveCount(1);
  await expect(page.locator("#columns-panel")).toBeInViewport({ ratio: 1 });
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(390);
});

test("a whole level, a disabled option, and the choice taken back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("cascader", "any_level");
  await trigger(page, "goods").click();
  await expect(option(page, "Roof sheets")).toBeDisabled();
  await option(page, "All of For building").click();
  await expect(text(page, "goods")).toHaveText("For building");
  await expect(page.locator("#goods")).toHaveValue("building");
  await page.getByRole("button", { name: "Clear selection" }).click();
  await expect(text(page, "goods")).toHaveText("Select an option");
  await expect(page.locator("#goods")).toHaveValue("");
  await expect(trigger(page, "goods")).toBeFocused();
  await expect(
    page.getByRole("button", { name: "Clear selection" }),
  ).toBeHidden();
  await expect(trigger(page, "goods-off")).toBeDisabled();
});

test("in a form: asked for, saved, kept through a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("cascader", "form");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByRole("alert")).toHaveText("can't be blank");
  await trigger(page, "address_ward").click();
  await page.getByRole("textbox", { name: "Search all levels" }).fill("rho");
  await page.keyboard.press("Enter");
  await expect(page.getByRole("alert")).toHaveCount(0);
  await reconnect(page);
  await expect(page.locator("#address_ward")).toHaveValue("rhotia");
  await expect(text(page, "address_ward")).toHaveText(
    "Arusha / Karatu / Rhotia",
  );
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#example-saved")).toHaveText(
    "Rhotia, Karatu, Arusha",
  );
});

test("a refused choice goes back; the server's own has no echo", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("cascader", "server_value");
  await trigger(page, "to").click();
  await page.getByRole("textbox", { name: "Search all levels" }).fill("sekei");
  await page.keyboard.press("Enter");
  await expect(page.locator("#to")).toHaveValue("upanga");
  await expect(text(page, "to")).toHaveText("Dar es Salaam / Ilala / Upanga");
  await page.waitForTimeout(300);
  const before = await pushCount(page);
  await page.getByRole("button", { name: "Set Igoma" }).click();
  await expect(text(page, "to")).toHaveText("Mwanza / Nyamagana / Igoma");
  await page.waitForTimeout(300);
  expect(await pushCount(page)).toBe(before + 1);
});

test("right to left the arrows turn", async ({ page, gotoExample }) => {
  await gotoExample("cascader", "rtl");
  await trigger(page, "rtl-place").press("Enter");
  await expect(option(page, "القاهرة")).toBeFocused();
  await page.keyboard.press("ArrowLeft");
  await expect(option(page, "المعادي")).toBeFocused();
  await page.keyboard.press("ArrowRight");
  await expect(option(page, "القاهرة")).toBeFocused();
});
