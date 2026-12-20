// The parts working together on one page (data_table "workspace"): a date range
// and a toolbar filter the calls, the table pages and selects them, a bulk
// action acts on the selected calls that are still on the list (TableQuery.keep/2),
// and the figures and the chart above follow the list. English and Kiswahili.
import { test, expect } from "../fixtures/moja";

// October 2026 holds 23 calls, 6 of them missed. "chausiku" is 4 calls, none
// missed; "amina" is 6 calls, all missed.
test("filter, page, select and archive: the figures and the table follow", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "workspace");
  const total = page.locator("#workspace-total");
  const range = page.locator("#calls-range");
  await expect(total).toContainText("23");
  await expect(page.locator("#workspace-missed")).toContainText("6");
  await expect(page.locator("#workspace-rate")).toContainText("74");
  await expect(range).toHaveText("Showing 1–5 of 23");

  // Pages.
  await page.locator("#calls-next").click();
  await expect(range).toHaveText("Showing 6–10 of 23");

  // Select a call on page 2, then filter so that it is hidden. A filter puts
  // the table back on page 1.
  const hidden = page.locator("[id^=calls-row-][id$=-select]").first();
  await hidden.click();
  await expect(page.locator("#calls-bulk")).toContainText("1 row selected");
  await page.locator("#workspace-q").fill("chausiku");
  await expect(total).toContainText("4");
  await expect(page.locator("#workspace-missed")).toContainText("0");
  await expect(page.locator("#workspace-rate")).toContainText("100");
  await expect(range).toHaveText("Showing 1–4 of 4");

  // The hidden call stays selected, but the bar counts only what the list shows.
  await expect(page.locator("#calls-bulk")).toHaveCount(0);

  // Select a shown call and archive it. The server takes one call, not two:
  // `keep/2` cuts the selection to the calls on the list.
  await page.locator("[id^=calls-row-][id$=-select]").first().click();
  await expect(page.locator("#calls-bulk")).toContainText("1 row selected");
  await page.locator("#calls-bulk").getByRole("button", { name: "Archive" }).click();
  await expect(page.locator("#workspace-archived")).toHaveText("Archived: 1");
  await expect(total).toContainText("3");
  await expect(range).toHaveText("Showing 1–3 of 3");

  // Clear the filters: the table lists the other calls of October again.
  await page.locator("#workspace-toolbar-clear").click();
  await expect(total).toContainText("22");
  await expect(range).toHaveText("Showing 1–5 of 22");
  // The call that was hidden is still selected, and was never archived.
  await expect(page.locator("#calls-bulk")).toContainText("1 row selected");
});

test("more filters narrow the list, and the date range changes the month", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "workspace");
  await page.locator("#workspace-toolbar-more-trigger-button").click();
  await page.locator("#workspace-agent").fill("neema");
  await expect(page.locator("[data-more-count]")).toHaveText("1");
  await page.getByRole("button", { name: "Show results" }).click();
  await expect(page.locator("#workspace-total")).toContainText("8");

  await page.locator("#workspace-toolbar-clear").click();
  await expect(page.locator("#workspace-total")).toContainText("23");
  await page.locator("#workspace-range-preset-trigger").click();
  await page.getByRole("option", { name: "Last month" }).click();
  await expect(page.locator("#workspace-total")).toContainText("25");
  await expect(page.locator("#calls-range")).toHaveText("Showing 1–5 of 25");
});

test("in Kiswahili the page reads in Kiswahili and the bulk action works", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("data_table", "workspace", { locale: "sw" });
  await expect(page.locator("#workspace-q")).toHaveAttribute("placeholder", "Tafuta simu");
  await expect(page.locator("#workspace-toolbar-more-trigger-button")).toContainText("Vichujio");
  await expect(page.locator("#workspace-archived")).toHaveText("Vilivyohifadhiwa: 0");
  await page.locator("[id^=calls-row-][id$=-select]").first().click();
  await page
    .locator("#calls-bulk")
    .getByRole("button", { name: "Hifadhi kumbukumbu" })
    .click();
  await expect(page.locator("#workspace-archived")).toHaveText("Vilivyohifadhiwa: 1");
  await expect(page.locator("#workspace-total")).toContainText("22");
});

for (const width of [1440, 390]) {
  test(`no serious or critical finding at ${width} px, both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await page.setViewportSize({ width, height: 900 });
    await forEachTheme(async (theme) => {
      await gotoExample("data_table", "workspace", { theme });
      await axeCheck(page);
    });
  });
}
