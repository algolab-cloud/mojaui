// Collapsible (class A, native <details>): the browser opens and closes it, the
// open state survives server patches, and with on_open_change the server owns it.
import { test, expect } from "../fixtures/moja";

const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["basic", "tick", "server_owned"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("collapsible", example, { theme });
        await expect(page.locator("summary").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("show more", () => {
  test("the trigger shows and hides three more items, and swaps its words", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("collapsible", "basic");
    const root = page.locator("#collapsible-basic");
    const trigger = page.locator("#collapsible-basic-trigger");
    await expect(page.getByText("acme/billing")).toBeHidden();
    await expect(trigger).toContainText("Show 3 more");
    await expect(page.getByText("Show less")).toBeHidden();

    await trigger.click();
    await expect(root).toHaveAttribute("open", "");
    await expect(page.getByText("acme/billing")).toBeVisible();
    await expect(page.getByText("acme/dashboards")).toBeVisible();
    await expect(page.getByText("Show less")).toBeVisible();
    await expect(page.getByText("Show 3 more")).toBeHidden();

    await trigger.click();
    await expect(root).not.toHaveAttribute("open", "");
    await expect(page.getByText("acme/billing")).toBeHidden();
  });

  test("Tab reaches the trigger; Enter and Space open and close it", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("collapsible", "basic");
    const root = page.locator("#collapsible-basic");
    await page.keyboard.press(tabKey(browserName));
    await expect(page.locator("#collapsible-basic-trigger")).toBeFocused();

    await page.keyboard.press("Enter");
    await expect(root).toHaveAttribute("open", "");
    await page.keyboard.press("Space");
    await expect(root).not.toHaveAttribute("open", "");
    await page.keyboard.press("Enter");
    await expect(root).toHaveAttribute("open", "");
  });

  test("the trigger looks like a ghost button and shows the 2px focus outline", async ({
    page,
    browserName,
    gotoExample,
  }) => {
    await gotoExample("collapsible", "basic");
    const trigger = page.locator("#collapsible-basic-trigger");
    const box = await trigger.boundingBox();
    expect(box?.height).toBeCloseTo(32, 0);

    await page.keyboard.press(tabKey(browserName));
    await expect(trigger).toBeFocused();
    await expect
      .poll(() =>
        trigger.evaluate((el) => {
          const s = getComputedStyle(el);
          return `${s.outlineStyle} ${s.outlineWidth} ${s.outlineOffset}`;
        }),
      )
      .toBe("solid 2px 2px");
  });
});

test.describe("open state across a server patch", () => {
  test("the browser's open state holds while the server updates the content", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("collapsible", "tick");
    const root = page.locator("#collapsible-tick");
    await page.locator("#collapsible-tick-trigger").click();
    await expect(root).toHaveAttribute("open", "");

    const count = page.locator("#collapsible-tick-count");
    const before = await count.textContent();
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(root).toHaveAttribute("open", "");
    await expect.poll(() => count.textContent()).not.toBe(before);
  });

  test("a closed one stays closed across ticks", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("collapsible", "tick");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(page.locator("#collapsible-tick")).not.toHaveAttribute(
      "open",
      "",
    );
  });
});

test.describe("owned by the server (on_open_change)", () => {
  test("a click reaches the server once, and the server's state follows it", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("collapsible", "server_owned");
    const root = page.locator("#collapsible-server");
    const state = page.locator("#collapsible-server-state");
    const changes = page.locator("#collapsible-server-changes");
    await expect(state).toContainText("closed");

    const before = await pushCount(page);
    await page.locator("#collapsible-server-trigger").click();
    await expect(root).toHaveAttribute("open", "");
    await expect(state).toContainText("open");
    await expect(changes).toContainText("1");
    expect(await pushCount(page)).toBe(before + 1);

    await page.locator("#collapsible-server-trigger").click();
    await expect(root).not.toHaveAttribute("open", "");
    await expect(state).toContainText("closed");
    await expect(changes).toContainText("2");
  });

  test("the server opens and closes it, and it holds across ticks", async ({
    page,
    gotoExample,
    pushCount,
    serverTickWhileOpen,
  }) => {
    await gotoExample("collapsible", "server_owned");
    const root = page.locator("#collapsible-server");

    await page.locator("#collapsible-server-open").click();
    await expect(root).toHaveAttribute("open", "");
    const before = await pushCount(page);
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(root).toHaveAttribute("open", "");
    expect(await pushCount(page)).toBe(before);

    await page.locator("#collapsible-server-close").click();
    await expect(root).not.toHaveAttribute("open", "");
    await expect(page.locator("#collapsible-server-changes")).toContainText(
      "0",
    );
  });

  test("a section the person opened stays open across ticks; a reconnect gives the server's fresh state", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("collapsible", "server_owned");
    const root = page.locator("#collapsible-server");
    await page.locator("#collapsible-server-trigger").click();
    await expect(root).toHaveAttribute("open", "");
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(root).toHaveAttribute("open", "");
    // The server owns the state, and a reconnect mounts the example again:
    // the page and the server agree on what it is (closed, as at the start).
    await reconnect(page);
    await expect(page.locator("#collapsible-server-state")).toContainText(
      "closed",
    );
    await expect(root).not.toHaveAttribute("open", "");
  });
});

test.describe("languages", () => {
  test("the trigger and its accessible name read in both languages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("collapsible", "tick", { locale: "en" });
    await expect(page.getByLabel("Toggle details")).toBeVisible();

    await gotoExample("collapsible", "tick", { locale: "sw" });
    await expect(page.getByLabel("Onyesha au ficha maelezo")).toBeVisible();

    await gotoExample("collapsible", "basic", { locale: "sw" });
    await expect(page.getByText("Onyesha 3 zaidi")).toBeVisible();
  });
});

test("opens over its height where the browser can, and at once under reduced motion", async ({
  page,
  gotoExample,
}) => {
  const heights = () =>
    page
      .locator("details")
      .first()
      .evaluate(async (el) => {
        const seen = new Set<number>();
        el.querySelector("summary")!.click();
        const end = performance.now() + 1200;
        while (performance.now() < end) {
          seen.add(Math.round(el.getBoundingClientRect().height));
          await new Promise((r) => requestAnimationFrame(r));
        }
        return seen.size;
      });
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("collapsible", "basic");
  const can = await page.evaluate(() =>
    CSS.supports("interpolate-size: allow-keywords"),
  );
  // Slowly, so that a browser that draws few frames is seen between the two ends.
  await page.addStyleTag({ content: "html:root { --motion: 4 }" });
  if (can) expect(await heights()).toBeGreaterThan(3);
  await page.emulateMedia({ reducedMotion: "reduce" });
  await gotoExample("collapsible", "basic");
  expect(await heights()).toBeLessThanOrEqual(2);
});
