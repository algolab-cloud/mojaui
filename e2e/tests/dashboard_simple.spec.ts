// dashboard_simple (block): search, sort and pages answered by the host, the
// loading and empty states, a phone, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "loading", "empty"] as const;

for (const example of EXAMPLES) {
  test(`dashboard_simple/${example} passes axe in both themes and widths`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    for (const width of [1280, 390]) {
      await page.setViewportSize({ width, height: 900 });
      await forEachTheme(async (theme) => {
        await gotoExample("dashboard_simple", example, { theme });
        await expect(page.locator("#example-app-dashboard")).toBeAttached();
        await axeCheck(page);
      });
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    }
  });
}

test("the search, the pages and a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("dashboard_simple", "basic");
  const table = page.getByRole("table", { name: "Records" });
  await page.locator("#example-app-rows-next").click();
  await expect(table.getByText("A-1046")).toBeVisible();

  const search = page.getByRole("searchbox", { name: "Search" }).or(
    page.getByRole("textbox", { name: "Search" }),
  );
  await search.fill("neema");
  await expect(table.getByText("Neema J.")).toBeVisible();
  await expect(table.getByText("Asha K.")).toHaveCount(0);
  await reconnect(page);
  await expect(search).toHaveValue("neema");
  await page.getByRole("button", { name: "Clear search" }).click();
  await expect(search).toHaveValue("");
  await expect(table.getByText("Asha K.")).toBeVisible();
});

test("loading shows no data", async ({ page, gotoExample }) => {
  await gotoExample("dashboard_simple", "loading");
  await expect(page.locator("#example-app-dashboard")).toHaveAttribute(
    "aria-busy",
    "true",
  );
  await expect(page.locator("[data-part=chart-skeleton]")).toBeVisible();
  await expect(page.locator("#example-app-chart")).toHaveCount(0);
});

test("the list sits beside the table only where there is room", async ({
  page,
  gotoExample,
}) => {
  const list = page.locator("#example-app-recent-title");
  const records = page.locator("#example-app-records");
  await page.setViewportSize({ width: 1440, height: 900 });
  await gotoExample("dashboard_simple", "basic");
  expect((await list.boundingBox())!.y).toBeCloseTo(
    (await records.boundingBox())!.y,
    0,
  );
  await page.setViewportSize({ width: 390, height: 900 });
  expect((await list.boundingBox())!.y).toBeGreaterThan(
    (await records.boundingBox())!.y + 100,
  );
});
