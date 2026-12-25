// The blocks gallery: the preview's widths, the code of each file, the theme
// in the frames, and every page of it in both themes.
import AxeBuilder from "@axe-core/playwright";
import { test, expect } from "../fixtures/moja";

const PAGES = [
  "/blocks",
  "/blocks/sidebar",
  "/blocks/sign-in",
  "/blocks/sign-up",
  "/blocks/dashboard",
  "/blocks/app",
];

test.describe("blocks @docs", () => {
  for (const path of PAGES)
    test(`${path} passes axe and fits a phone and a wide screen`, async ({
      page,
      gotoPage,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        const width = theme === "dark" ? 390 : 1440;
        await page.setViewportSize({ width, height: 900 });
        await gotoPage(path, { theme, locale: theme === "dark" ? "sw" : "en" });
        await page.waitForTimeout(300);
        // The blocks in the frames are judged by their own specs.
        const { violations } = await new AxeBuilder({ page })
          .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"])
          .exclude("iframe")
          .analyze();
        expect(
          violations.filter(
            (v) => v.impact === "serious" || v.impact === "critical",
          ),
        ).toEqual([]);
        expect(
          await page.evaluate(() => document.documentElement.scrollWidth),
        ).toBeLessThanOrEqual(width);
      });
    });

  test("the preview takes the width asked for, and the block answers to it", async ({
    page,
    gotoPage,
  }) => {
    await page.setViewportSize({ width: 1440, height: 1000 });
    await gotoPage("/blocks/dashboard", { locale: "en" });
    const block = page.locator("#block-dashboard_simple");
    const frame = block.locator("iframe");
    const inside = block.frameLocator("iframe");
    await expect(inside.locator(".phx-connected[data-phx-main]")).toBeAttached({
      timeout: 15_000,
    });
    const menu = inside.getByRole("link", { name: "Customers" });
    await expect(menu).toBeVisible();
    for (const [name, width] of [
      ["Phone width", 388],
      ["Tablet width", 766],
    ] as const) {
      await block.getByRole("button", { name }).click();
      await expect(block.getByRole("button", { name })).toHaveAttribute(
        "aria-pressed",
        "true",
      );
      await expect
        .poll(async () => Math.round((await frame.boundingBox())!.width))
        .toBe(width);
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

  test("the code of each file, and the preview is still there after it", async ({
    page,
    gotoPage,
  }) => {
    await page.setViewportSize({ width: 1440, height: 1000 });
    await gotoPage("/blocks/sign-in", { locale: "en" });
    const block = page.locator("#block-sign_in_simple");
    const inside = block.frameLocator("iframe");
    // The frames load as they come near.
    await block.scrollIntoViewIfNeeded();
    await expect(inside.locator(".phx-connected[data-phx-main]")).toBeAttached({
      timeout: 15_000,
    });
    const email = inside.getByLabel("Email");
    await email.click();
    await email.fill("someone@example.com");
    await block.getByRole("button", { name: "Code", exact: true }).click();
    await expect(block.locator("[data-slot=code-block]")).toContainText(
      "defmodule MyAppWeb.SignInSimpleBasic",
    );
    await block.getByRole("button", { name: "input_otp.ex" }).click();
    await expect(block.locator("[data-slot=code-block]")).toContainText(
      "defmodule MyAppWeb.Components.UI.InputOtp",
    );
    await block.getByRole("button", { name: "Preview", exact: true }).click();
    await expect(email).toHaveValue("someone@example.com");
    await block.getByRole("button", { name: "Load again" }).click();
    await expect(email).toHaveValue("");
  });

  test("on a phone the file is chosen from a list", async ({
    page,
    gotoPage,
  }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await gotoPage("/blocks/sign-in", { locale: "en" });
    const block = page.locator("#block-sign_in_simple");
    await block.getByRole("button", { name: "Code", exact: true }).click();
    await block
      .getByLabel("File", { exact: true })
      .selectOption("sign_in_simple.ex");
    await expect(block.locator("[data-slot=code-block]")).toContainText(
      "defmodule MyAppWeb.Components.UI.SignInSimple",
    );
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(390);
  });

  test("the theme switch reaches the previews", async ({ page }) => {
    await page.emulateMedia({ colorScheme: "light" });
    await page.goto("/blocks/dashboard?locale=en");
    await page.locator("#block-dashboard_simple").scrollIntoViewIfNeeded();
    const root = page
      .frameLocator("#block-dashboard_simple iframe")
      .locator("html");
    await expect(root).toHaveAttribute("data-theme", "light");
    await page.locator("#theme-toggle").click();
    await expect(root).toHaveAttribute("data-theme", "dark");
  });

  test("another example of the block is chosen from a list, with its code", async ({
    page,
    gotoPage,
  }) => {
    await page.setViewportSize({ width: 1440, height: 1000 });
    await gotoPage("/blocks/app", { locale: "en" });
    const block = page.locator("#block-app_inbox");
    await block.locator("select").first().selectOption({ index: 1 });
    await expect(block.locator("iframe")).toHaveAttribute(
      "src",
      /app_inbox\/(?!basic)/,
    );
    await block.getByRole("button", { name: "Code", exact: true }).click();
    await expect(block.locator("[data-slot=code-block]")).not.toContainText(
      "AppInboxBasic",
    );
  });

  test("a block that focuses itself does not move the page, until its frame is used", async ({
    page,
    gotoPage,
  }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await gotoPage("/blocks/sign-in", { locale: "en" });
    await page.waitForTimeout(3000);
    expect(
      await page.evaluate(() => [scrollY, document.activeElement?.tagName]),
    ).toEqual([0, "BODY"]);

    await gotoPage("/blocks/sidebar", { locale: "en" });
    const block = page.locator("#block-sidebar_dialog");
    const inside = block.frameLocator("iframe");
    await block.scrollIntoViewIfNeeded();
    await expect(inside.getByRole("dialog")).toBeVisible({ timeout: 15_000 });
    expect(await page.evaluate(() => document.activeElement?.tagName)).toBe(
      "BODY",
    );
    // Used, it works as in a page of its own.
    await inside
      .getByRole("dialog")
      .getByRole("button", { name: "Appearance" })
      .click();
    await page.keyboard.press("Escape");
    await expect(inside.getByRole("dialog")).toBeHidden();
    await expect(
      inside.locator("#example-settings-trigger-button"),
    ).toBeFocused();
  });
});
