// The landmarks of the site's pages: one `<main>`, not inside another, and no two
// with the same role and name (axe's best-practice rules, beside the WCAG ones the
// other specs check). A frame is a page of its own and is judged as one.
import AxeBuilder from "@axe-core/playwright";
import type { Page } from "@playwright/test";
import { test, expect } from "../fixtures/moja";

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
