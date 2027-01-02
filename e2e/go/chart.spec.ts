// Charts in one group: chart_looks.spec.ts makes its own of two charts of the
// docs site. Here it is the example.
import { expect, test } from "../fixtures/moja";

test("charts in one group show their tooltips together", async ({ page, gotoExample }) => {
  await gotoExample("chart", "group");
  const charts = page.locator('[data-slot="chart"] [data-state="ready"]');
  await expect(charts.locator("svg")).toHaveCount(2);
  const box = (await charts.first().boundingBox())!;
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  for (const n of [0, 1])
    await expect(charts.nth(n).locator(":scope > div").last()).toContainText(/\d/);
});
