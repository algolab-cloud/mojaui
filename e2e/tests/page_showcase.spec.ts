// The example pages: they pass axe, fit a phone, and work as an app does.
import { test, expect } from "../fixtures/moja";

const PAGES = ["/examples/dashboard", "/examples/dashboard?view=orders", "/examples/tasks", "/examples/sign-in"];

test.describe("example pages @docs", () => {
  for (const path of PAGES)
    test(`${path} passes axe and fits a phone and a wide screen`, async ({ page, gotoPage, axeCheck, forEachTheme }) => {
      await forEachTheme(async (theme) => {
        const width = theme === "dark" ? 390 : 1440;
        await page.setViewportSize({ width, height: 900 });
        await gotoPage(path, { theme, locale: theme === "dark" ? "sw" : "en" });
        await page.waitForTimeout(300);
        await axeCheck(page);
        expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(width);
      });
    });

  test("the dashboard follows its period, and its menu is in the address", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 1440, height: 1000 });
    await gotoPage("/examples/dashboard", { locale: "en" });
    const app = page.locator("#page-dashboard");
    await expect(app.locator("[data-slot=chart-table] tbody tr")).toHaveCount(30);
    const sales = app.locator("[data-slot=stat]").first();
    const before = await sales.innerText();
    await app.getByRole("button", { name: "7 d", exact: true }).click();
    await expect(app.locator("[data-slot=chart-table] tbody tr")).toHaveCount(7);
    expect(await sales.innerText()).not.toBe(before);
    await app.getByRole("link", { name: "Customers" }).click();
    await expect(page).toHaveURL(/view=customers/);
    await expect(app.getByRole("heading", { name: "Best customers" })).toBeVisible();
    await page.goBack();
    await expect(app.locator("[data-slot=chart]")).toBeVisible();
    // The app stays in its frame: its menu does not lie over the site.
    const [frame, menu] = [await app.boundingBox(), await app.getByRole("link", { name: "Orders" }).boundingBox()];
    expect(menu!.y).toBeGreaterThanOrEqual(frame!.y);
    expect(menu!.x).toBeGreaterThanOrEqual(frame!.x);
  });

  test("a task is added in the dialog, changed in its menu and deleted, with the keyboard", async ({ page, gotoPage }) => {
    await gotoPage("/examples/tasks", { locale: "en" });
    const add = page.getByRole("button", { name: "Add a task" });
    await add.focus();
    await page.keyboard.press("Enter");
    const dialog = page.getByRole("dialog", { name: "Add a task" });
    const title = dialog.getByLabel("What must be done");
    await expect(title).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(dialog.getByText("in 3 letters or more")).toBeVisible();
    await title.fill("Water the plants");
    await page.keyboard.press("Enter");
    await expect(dialog).toBeHidden();
    await expect(add).toBeFocused();

    const row = page.locator("#page-tasks-list tbody tr").first();
    await expect(row).toContainText("Water the plants");
    const menu = row.getByRole("button", { name: "Actions for T-201" });
    await menu.focus();
    await page.keyboard.press("Enter");
    await expect(page.getByRole("menuitem", { name: "In progress" })).toBeVisible();
    await page.keyboard.press("Enter");
    await expect(row).toContainText("In progress");
    await menu.click();
    await page.getByRole("menuitem", { name: "Delete" }).click();
    await expect(page.locator("#page-tasks-list")).not.toContainText("Water the plants");
  });

  test("sign-in goes from the password to the code to the dashboard", async ({ page, gotoPage }) => {
    await gotoPage("/examples/sign-in", { locale: "en" });
    const app = page.locator("#page-sign-in");
    await app.getByLabel("Email").fill("alex@example.com");
    await app.getByLabel("Password", { exact: true }).fill("long enough");
    await page.keyboard.press("Enter");
    const code = app.getByRole("textbox").first();
    await expect(app.getByText("Type any 6 numbers")).toBeVisible();
    await code.focus();
    await page.keyboard.type("123456");
    await app.getByRole("button", { name: /Sign in|Verify|Continue/ }).click();
    await expect(app.getByRole("heading", { name: "You are in" })).toBeVisible();
    await app.getByRole("link", { name: "Open the dashboard" }).click();
    await expect(page.locator("#page-dashboard")).toBeVisible();
  });
});
