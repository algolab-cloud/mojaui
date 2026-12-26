// No text label on the pages of the docs site is a pill. The examples are
// looked at in every_example.spec.ts.
import { test, expect } from "../fixtures/moja";
import { pills } from "../fixtures/pills";

for (const path of ["/", "/blocks", "/components", "/components/badge", "/charts/area", "/colors", "/themes", "/docs/theming"])
  test(`${path} has no text label with round ends @docs`, async ({ page, gotoPage }) => {
    await gotoPage(path, { locale: "en" });
    expect(await pills(page)).toEqual([]);
  });

test("the check sees a pill @docs", async ({ page, gotoPage }) => {
  await gotoPage("/components/badge", { locale: "en" });
  await page.locator('[data-slot="badge"]').first().evaluate((el) => (el.style.borderRadius = "99px"));
  expect((await pills(page)).length).toBeGreaterThan(0);
});
