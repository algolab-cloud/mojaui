// sidebar_grouped (block): groups open and close by pointer and keyboard, a
// closed one shows its count, the server can own the state, and axe.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "counts", "server"] as const;

for (const example of EXAMPLES) {
  test(`sidebar_grouped/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("sidebar_grouped", example, { theme });
      await expect(page.locator("#example-app-group-work")).toBeAttached();
      await axeCheck(page);
    });
  });
}

test("a group opens and closes from the keyboard and stays so across a patch", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("sidebar_grouped", "basic");
  const group = page.locator("#example-app-group-talk");
  const summary = group.locator("summary");
  const count = summary.locator("[data-slot=group-count]");
  await expect(count).toBeHidden();
  await summary.focus();
  await page.keyboard.press("Enter");
  await expect(group).not.toHaveAttribute("open", "");
  await expect(count).toHaveText("5");
  await expect(count).toBeVisible();
  await page.locator("#example-app-nav-orders").click();
  await expect(page.locator("#example-app-nav-orders")).toHaveAttribute(
    "aria-current",
    "page",
  );
  await expect(group).not.toHaveAttribute("open", "");
  await summary.press("Space");
  await expect(group).toHaveAttribute("open", "");
});

test("the server keeps what is open, across a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("sidebar_grouped", "server");
  const shut = page.locator("#example-shut");
  await expect(shut).toHaveText("1");
  await page.locator("#example-app-group-work summary").click();
  await expect(shut).toHaveText("2");
  await expect(page.locator("#example-app-group-work")).not.toHaveAttribute(
    "open",
    "",
  );
  await page.locator("#example-app-group-work summary").click();
  await expect(shut).toHaveText("1");
  await reconnect(page);
  await expect(page.locator("#example-app-group-account")).not.toHaveAttribute(
    "open",
    "",
  );
});

test("groups work in the phone sheet", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("sidebar_grouped", "server");
  await page.locator("button[data-sidebar=trigger]").click();
  const summary = page.locator("#example-app-group-account-mobile summary");
  await expect(summary).toBeVisible();
  expect((await summary.boundingBox())!.height).toBeGreaterThanOrEqual(40);
  await summary.click();
  await expect(
    page.locator("#example-app-nav-billing-mobile"),
  ).toBeVisible();
});

// Each count against the row it belongs to, on a phone and on a desktop. The
// buttons of `sidebar_icons` have a tooltip, which wraps them.
for (const [block, example] of [
  ["sidebar_grouped", "counts"],
  ["sidebar_icons", "basic"],
] as const)
for (const dir of ["ltr", "rtl"] as const) {
  test(`${block}: a count sits in the middle of its row (${dir})`, async ({
    page,
    gotoExample,
  }) => {
    const gaps = (scope: string) =>
      page.locator(`${scope} [data-sidebar=menu-badge]:visible`).evaluateAll(
        (badges) =>
          badges.map((badge) => {
            const row = badge.parentElement!.querySelector(
              "[data-sidebar=menu-button]",
            )!;
            const a = badge.getBoundingClientRect();
            const b = row.getBoundingClientRect();
            const rtl = getComputedStyle(badge).direction === "rtl";
            return {
              middle: Math.abs(a.top + a.height / 2 - (b.top + b.height / 2)),
              end: rtl ? a.left - b.left : b.right - a.right,
            };
          }),
      );
    const check = async (scope: string) => {
      await expect.poll(async () => (await gaps(scope)).length).toBeGreaterThan(0);
      // Where it comes to rest: a panel that opens is still moving.
      await expect(async () => {
        for (const gap of await gaps(scope)) {
          expect(gap.middle).toBeLessThanOrEqual(0.5);
          expect(gap.end).toBeCloseTo(4, 0);
        }
      }).toPass({ timeout: 3000 });
    };
    await gotoExample(block, example);
    await page.evaluate((d) => (document.documentElement.dir = d), dir);
    await check("#example-app-sidebar");
    await page.setViewportSize({ width: 390, height: 844 });
    await page.locator("button[data-sidebar=trigger]").click();
    await check("[role=dialog]");
  });
}
