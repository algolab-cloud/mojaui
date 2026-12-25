// The blocks gallery: the preview's widths, the code of each file, the theme
// in the frames, and every page of it in both themes.
import { test, expect } from "../fixtures/moja";

const PAGES = ["/blocks", "/blocks/sidebar", "/blocks/sign-in", "/blocks/sign-up", "/blocks/dashboard", "/blocks/app"];

test.describe("blocks @docs", () => {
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

  test("the preview takes the width asked for, and the block answers to it", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 1440, height: 1000 });
    await gotoPage("/blocks/dashboard", { locale: "en" });
    const block = page.locator("#block-dashboard_simple");
    const frame = block.locator("iframe");
    const inside = block.frameLocator("iframe");
    await expect(inside.locator(".phx-connected[data-phx-main]")).toBeAttached({ timeout: 15_000 });
    const menu = inside.getByRole("link", { name: "Customers" });
    await expect(menu).toBeVisible();
    for (const [name, width] of [["Phone width", 388], ["Tablet width", 766]] as const) {
      await block.getByRole("button", { name }).click();
      await expect(block.getByRole("button", { name })).toHaveAttribute("aria-pressed", "true");
      await expect.poll(async () => Math.round((await frame.boundingBox())!.width)).toBe(width);
      if (width < 700) await expect(menu).toBeHidden();
    }
    await block.getByRole("button", { name: "Computer width" }).click();
    await expect(menu).toBeVisible();
    // It fills its frame, edge to edge.
    const gap = await inside.locator("#example-root > div").evaluate((el) => {
      const box = el.getBoundingClientRect();
      return [box.x, box.y, innerWidth - box.right, innerHeight - box.bottom];
    });
    expect(gap).toEqual([0, 0, 0, 0]);
  });

  test("the code of each file, and the preview is still there after it", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 1440, height: 1000 });
    await gotoPage("/blocks/sign-in", { locale: "en" });
    const block = page.locator("#block-sign_in_simple");
    const inside = block.frameLocator("iframe");
    const email = inside.getByLabel("Email");
    await email.fill("someone@example.com");
    await block.getByRole("button", { name: "Code", exact: true }).click();
    await expect(block.locator("[data-slot=code-block]")).toContainText("defmodule MyAppWeb.SignInSimpleBasic");
    await block.getByRole("button", { name: "input_otp.ex" }).click();
    await expect(block.locator("[data-slot=code-block]")).toContainText("defmodule MyAppWeb.Components.UI.InputOtp");
    await block.getByRole("button", { name: "Preview", exact: true }).click();
    await expect(email).toHaveValue("someone@example.com");
    await block.getByRole("button", { name: "Load again" }).click();
    await expect(email).toHaveValue("");
  });

  test("on a phone the file is chosen from a list", async ({ page, gotoPage }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await gotoPage("/blocks/sign-in", { locale: "en" });
    const block = page.locator("#block-sign_in_simple");
    await block.getByRole("button", { name: "Code", exact: true }).click();
    await block.getByLabel("File", { exact: true }).selectOption("sign_in_simple.ex");
    await expect(block.locator("[data-slot=code-block]")).toContainText("defmodule MyAppWeb.Components.UI.SignInSimple");
    expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
  });

  test("the theme switch reaches the previews", async ({ page }) => {
    await page.emulateMedia({ colorScheme: "light" });
    await page.goto("/blocks/dashboard?locale=en");
    const root = page.frameLocator("#block-dashboard_simple iframe").locator("html");
    await expect(root).toHaveAttribute("data-theme", "light");
    await page.locator("#theme-toggle").click();
    await expect(root).toHaveAttribute("data-theme", "dark");
  });
});
