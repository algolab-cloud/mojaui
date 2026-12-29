// Timeline: one heading per day, also after a stream adds and
// removes items and after a reconnect; Kiswahili and axe.
import { test, expect, type Page } from "../fixtures/moja";

const headings = (page: Page, id: string) => page.locator(`#${id} h3:visible`);

test("one heading for each day", async ({ page, gotoExample }) => {
  await gotoExample("timeline", "basic");
  await expect(headings(page, "timeline-basic")).toHaveText([
    "Today",
    "Yesterday",
    "18 December 2026",
  ]);
  // The line stops at the end of a day.
  await expect(
    page.locator("#timeline-basic [data-slot=timeline-line]:visible"),
  ).toHaveCount(1);
});

test("a policy that forbids inline styles changes nothing", async ({
  page,
  context,
  browserName,
  gotoExample,
}) => {
  // Chromium no longer knows that a page answered by a route is a local one, and
  // refuses it a WebSocket to this machine.
  if (browserName === "chromium")
    await context.grantPermissions(["local-network-access"]);
  await page.route("**/*", async (route) => {
    if (route.request().resourceType() !== "document") return route.fallback();
    // Firefox also accepts zstd, which `route.fetch()` does not decode.
    const response = await route.fetch({
      headers: { ...route.request().headers(), "accept-encoding": "gzip" },
    });
    const {
      "content-encoding": _,
      "content-length": __,
      ...rest
    } = response.headers();
    const headers = {
      ...rest,
      "content-security-policy": "style-src 'self'",
    };
    await route.fulfill({ response, headers });
  });
  await gotoExample("timeline", "basic");
  // The policy is on: a style put in the page has no effect.
  expect(
    await page.evaluate(() => {
      const style = document.createElement("style");
      style.textContent = "body { outline-width: 7px; outline-style: solid }";
      document.body.append(style);
      return getComputedStyle(document.body).outlineWidth;
    }),
  ).not.toBe("7px");
  await expect(headings(page, "timeline-basic")).toHaveCount(3);
  await expect(
    page.locator("#timeline-basic [data-slot=timeline-line]:visible"),
  ).toHaveCount(1);
});

test("a stream adds, removes and reconnects; the headings follow", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("timeline", "stream");
  const items = page.locator("#timeline-stream > li");
  await expect(headings(page, "timeline-stream")).toHaveText([
    "Today",
    "Yesterday",
  ]);

  await page.locator("#timeline-add").click();
  await expect(items).toHaveCount(3);
  await expect(items.first()).toContainText("Meter reading 3");
  await expect(headings(page, "timeline-stream")).toHaveText([
    "Today",
    "Yesterday",
  ]);
  await expect(items.first().locator("h3")).toBeVisible();
  await expect(items.nth(1).locator("h3")).toBeHidden();

  // The first of the day goes: the next one takes the heading.
  await items.first().getByRole("button", { name: "Remove" }).focus();
  await page.keyboard.press("Enter");
  await expect(items).toHaveCount(2);
  await expect(items.first().locator("h3")).toBeVisible();

  await reconnect(page);
  await expect(headings(page, "timeline-stream")).toHaveText([
    "Today",
    "Yesterday",
  ]);
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("timeline", "basic", { locale: "sw" });
  await expect(headings(page, "timeline-basic")).toHaveText([
    "Leo",
    "Jana",
    "18 Desemba 2026",
  ]);
});

for (const example of ["basic", "avatars", "stream", "compact"]) {
  for (const theme of ["light", "dark"] as const) {
    test(`axe: ${example}, ${theme}`, async ({
      page,
      gotoExample,
      axeCheck,
    }) => {
      await gotoExample("timeline", example, { theme });
      await axeCheck(page);
    });
  }
}
