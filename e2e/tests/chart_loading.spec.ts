// The chart library is a file of its own, fetched by the first chart on a page
// (docs/assets/js/load_echarts.js, the chart component's `window.loadEcharts`):
// not without a chart, once with many, under a strict content security policy,
// with no layout shift, and not at all in an app that sets `window.echarts` itself.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const LIBRARY = /\/assets\/js\/echarts[^/]*\.js/;

function downloads(page: Page) {
  const seen: string[] = [];
  page.on("request", (r) => LIBRARY.test(r.url()) && seen.push(r.url()));
  return seen;
}

const ready = (page: Page) =>
  page.locator('[data-slot="chart"] [data-state="ready"] svg');

test("a page without a chart does not fetch the library; a chart fetches it once", async ({
  page,
  gotoExample,
}) => {
  const seen = downloads(page);
  await gotoExample("icon", "basic");
  await page.waitForTimeout(300);
  expect(seen).toEqual([]);
  expect(await page.evaluate(() => "echarts" in window)).toBe(false);
  await gotoExample("chart", "bar");
  await expect(ready(page)).toHaveCount(1);
  expect(seen).toHaveLength(1);
});

test("live navigation to many charts fetches it once, and nothing moves @docs", async ({
  page,
  gotoPage,
}) => {
  await page.addInitScript(() => {
    (window as any).__shift = 0;
    new PerformanceObserver((list) => {
      for (const e of list.getEntries())
        (window as any).__shift += (e as any).value;
    }).observe({ type: "layout-shift", buffered: true });
  });
  const seen = downloads(page);
  // Late, so that the page is drawn well before the library is there.
  await page.route(LIBRARY, async (route) => {
    await new Promise((done) => setTimeout(done, 800));
    await route.continue();
  });
  await gotoPage("/colors");
  await page.waitForTimeout(300);
  expect(seen).toEqual([]);
  await page.evaluate(() =>
    (window as any).liveSocket.js().navigate("/charts/area"),
  );
  await expect(
    page.locator('[data-slot="chart"] [data-state="loading"]').first(),
  ).toBeAttached();
  const boxes = () =>
    page
      .locator('[data-slot="chart"]')
      .evaluateAll((els) =>
        els.map((el) => [(el as HTMLElement).offsetTop, el.clientHeight]),
      );
  const before = await boxes();
  const shift = await page.evaluate(() => (window as any).__shift);
  expect(before.length).toBeGreaterThan(5);
  await expect(ready(page)).toHaveCount(before.length);
  expect(await boxes()).toEqual(before);
  expect(await page.evaluate(() => (window as any).__shift)).toBe(shift);
  expect(seen).toHaveLength(1);
});

test("a chart far down the page is fetched for when it comes near", async ({
  page,
  gotoExample,
}) => {
  await page.addInitScript(() =>
    document.addEventListener("DOMContentLoaded", () => {
      const style = document.createElement("style");
      style.textContent = "body { padding-top: 4000px }";
      document.head.append(style);
    }),
  );
  const seen = downloads(page);
  await gotoExample("chart", "bar");
  await page.waitForTimeout(500);
  expect(seen).toEqual([]);
  await expect(ready(page)).toHaveCount(0);
  await page.locator("[data-slot=chart]").scrollIntoViewIfNeeded();
  await expect(ready(page)).toHaveCount(1);
  expect(seen).toHaveLength(1);
});

test("it loads and draws under a strict content security policy", async ({
  page,
  context,
  browserName,
  gotoExample,
}) => {
  // Chromium refuses a page answered by a route a WebSocket to this machine.
  if (browserName === "chromium")
    await context.grantPermissions(["local-network-access"]);
  const blocked: string[] = [];
  page.on("console", (m) => /echarts/.test(m.text()) && blocked.push(m.text()));
  await page.route("**/*", async (route) => {
    if (route.request().resourceType() !== "document") return route.fallback();
    // Firefox also accepts zstd, which `route.fetch()` does not decode.
    const response = await route.fetch({
      headers: { ...route.request().headers(), "accept-encoding": "gzip" },
    });
    const {
      "content-encoding": _,
      "content-length": __,
      ...headers
    } = response.headers();
    await route.fulfill({
      response,
      headers: {
        ...headers,
        "content-security-policy":
          "script-src 'self'; style-src 'self'; object-src 'none'; base-uri 'self'",
      },
    });
  });
  await gotoExample("chart", "bar");
  // The policy is on: a script written into the page does not run.
  expect(
    await page.evaluate(() => {
      const script = document.createElement("script");
      script.textContent = "window.__ran = true";
      document.body.append(script);
      return (window as any).__ran === true;
    }),
  ).toBe(false);
  await expect(ready(page)).toHaveCount(1);
  expect(blocked).toEqual([]);
});

test("an app that sets window.echarts itself draws as before, and fetches nothing", async ({
  page,
  request,
  gotoExample,
}) => {
  await gotoExample("chart", "bar");
  await expect(ready(page)).toHaveCount(1);
  const url = await page.evaluate(
    () => performance.getEntriesByType("resource").map((r) => r.name).find((n) => /\/js\/echarts/.test(n)),
  );
  const library = await (await request.get(url!)).text();
  const seen = downloads(page);
  // As such an app is: the library is in its own bundle.
  await page.route(/\/assets\/js\/(app|static)[^/]*\.js/, async (route) => {
    const app = await route.fetch({
      headers: { ...route.request().headers(), "accept-encoding": "gzip" },
    });
    const {
      "content-encoding": _,
      "content-length": __,
      ...headers
    } = app.headers();
    await route.fulfill({
      response: app,
      headers,
      body: `${library}\n${await app.text()}`,
    });
  });
  await page.reload();
  await expect(ready(page)).toHaveCount(1);
  await expect(page.locator('[data-state="missing"]')).toHaveCount(0);
  expect(seen).toEqual([]);
});

test("a download that fails says so, and the next change of the chart tries again", async ({
  page,
  gotoExample,
}) => {
  const errors: string[] = [];
  page.on("console", (m) => m.type() === "error" && errors.push(m.text()));
  await page.route(LIBRARY, (route) => route.abort());
  await gotoExample("chart", "bar_interactive");
  await expect(page.locator('[data-state="missing"]')).toContainText(
    "the chart library is not loaded",
  );
  expect(errors.join("\n")).toContain("window.loadEcharts failed");
  await page.unroute(LIBRARY);
  await page.locator('button[aria-pressed="false"]').first().click();
  await expect(ready(page)).toHaveCount(1);
});
