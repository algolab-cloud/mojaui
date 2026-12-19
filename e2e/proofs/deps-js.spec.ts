// Proof M0-02: JavaScript shipped through deps/.
// Run against the host app in proofs/deps-js/host on port 4102:
//   E2E_BASE_URL=http://localhost:4102 npx playwright test proofs/deps-js.spec.ts
import { expect, test } from "@playwright/test";

const pages = [
  { path: "/", bundle: "app", script: "/assets/js/app.js" },
  {
    path: "/colocated",
    bundle: "colocated",
    script: "/assets/js/app_colocated.js",
  },
  { path: "/split", bundle: "split", script: "/assets/split/app_split.js" },
];

for (const { path, bundle, script } of pages) {
  test.describe(`host page ${path} (${bundle} bundle)`, () => {
    test.beforeEach(async ({ page }) => {
      await page.goto(path);
      await expect(
        page.locator("[data-phx-main].phx-connected"),
      ).toBeAttached();
      await expect(page.locator("#bundle")).toHaveAttribute(
        "data-bundle",
        bundle,
      );
      // The colocated hook ran, so the bundle's phoenix-colocated import works.
      await expect(page.locator("#bundle")).toHaveAttribute(
        "data-hooked",
        "true",
      );
    });

    test("loads its own bundle", async ({ page }) => {
      const src = await page
        .locator("head script[src]")
        .first()
        .getAttribute("src");
      expect(src).toContain(script);
      if (bundle === "split") {
        await expect(page.locator("head script[src]").first()).toHaveAttribute(
          "type",
          "module",
        );
      }
    });

    test("defines ui-select and ui-menu", async ({ page }) => {
      // The split page loads menu with a dynamic import, so poll for it.
      await expect
        .poll(() =>
          page.evaluate(() => ({
            select: customElements.get("ui-select") !== undefined,
            menu: customElements.get("ui-menu") !== undefined,
          })),
        )
        .toEqual({ select: true, menu: true });
    });

    test("a select opens on click and takes a value", async ({ page }) => {
      const trigger = page.locator("#role-trigger");
      const listbox = page.getByRole("listbox");
      await expect(listbox).toBeHidden();
      await trigger.click();
      await expect(listbox).toBeVisible();
      await expect(page.getByRole("option", { name: "Editor" })).toBeVisible();
      await page.getByRole("option", { name: "Editor" }).click();
      await expect(listbox).toBeHidden();
      await expect(trigger).toHaveText("Editor");
    });

    test("a menu opens on click", async ({ page }) => {
      await expect
        .poll(() =>
          page.evaluate(() => customElements.get("ui-menu") !== undefined),
        )
        .toBe(true);
      const menu = page.getByRole("menu");
      await expect(menu).toBeHidden();
      await page.locator("#actions-trigger").click();
      await expect(menu).toBeVisible();
      await expect(
        page.getByRole("menuitem", { name: "Rename" }),
      ).toBeVisible();
    });
  });
}
