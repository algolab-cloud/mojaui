// The landmarks of the site's pages: one `<main>`, not inside another, and no two
// with the same role and name (axe's best-practice rules, beside the WCAG ones the
// other specs check). The block pages are judged together with all their frames.
import AxeBuilder from "@axe-core/playwright";
import type { Page } from "@playwright/test";
import { test, expect, staticBase } from "../fixtures/moja";

const notes = async (page: Page) =>
  (
    await new AxeBuilder({ page })
      .setLegacyMode()
      .exclude("iframe")
      .options({ runOnly: { type: "tag", values: ["cat.semantics", "cat.keyboard"] } })
      .analyze()
  ).violations
    .filter((v) => v.id.startsWith("landmark"))
    .flatMap((v) => v.nodes.map((n) => `${v.id} ${n.target}`));

test.describe("landmarks @docs", () => {
  for (const path of ["/blocks", "/blocks/sidebar", "/blocks/dashboard", "/blocks/app"])
    test(`${path} with its frames: names and heading order`, async ({ page, gotoPage }) => {
      test.setTimeout(90_000);
      await page.setViewportSize({ width: 1440, height: 900 });
      await gotoPage(path, { locale: "en" });
      const frames = page.locator("main iframe");
      const count = await frames.count();
      expect(count).toBeGreaterThan(1);
      for (let i = 0; i < count; i++) {
        await frames.nth(i).scrollIntoViewIfNeeded();
        await expect(
          frames.nth(i).contentFrame().locator("[data-phx-main].phx-connected"),
        ).toBeAttached({ timeout: 30_000 });
      }
      const { violations } = await new AxeBuilder({ page })
        .options({ runOnly: { type: "tag", values: ["cat.semantics", "cat.keyboard"] } })
        .analyze();
      expect(
        violations
          .filter((v) => /^(landmark|region|heading)/.test(v.id))
          .flatMap((v) => v.nodes.map((n) => `${v.id} ${JSON.stringify(n.target)}`)),
      ).toEqual([]);
    });

  for (const path of [
    "/",
    "/blocks",
    "/blocks/sidebar",
    "/blocks/dashboard",
    "/themes",
    "/themes?scene=dashboard&view=both",
    "/examples/dashboard",
    "/components/carousel",
    "/components/data_table",
    "/components/sidebar",
  ])
    for (const width of [1440, 390])
      test(`${path} at ${width} px`, async ({ page, gotoPage }) => {
        await page.setViewportSize({ width, height: 900 });
        await gotoPage(path, { locale: "en" });
        expect(await notes(page)).toEqual([]);
      });

  test("the theme builder's previews have names of their own beside the page's", async ({
    page,
    gotoPage,
  }) => {
    // The static page was written with one preview, and a preview is never loaded twice.
    test.skip(staticBase !== undefined, "there the first is called Preview");
    await gotoPage("/themes?view=both", { locale: "en" });
    for (const name of ["Preview, light", "Preview, dark"])
      await expect(
        page.frameLocator(`iframe[title="${name}"]`).getByRole("main", { name }),
      ).toBeAttached();
  });
});

for (const [block, example] of [
  ["dashboard_full", "basic"],
  ["dashboard_simple", "basic"],
  ["sidebar_teams", "basic"],
  ["sidebar_raised", "basic"],
  ["sidebar_topbar", "basic"],
  ["sidebar_both", "basic"],
  ["sidebar_dialog", "basic"],
  ["sign_in_card", "basic"],
  ["app_inbox", "basic"],
])
  test(`${block} is a page with one main @docs`, async ({ page, gotoExample }) => {
    await gotoExample(block, example);
    await expect(page.locator("main")).toHaveCount(1);
    expect(await notes(page)).toEqual([]);
  });
