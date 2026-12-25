// Marker: axe on every example in both themes, and the shine over the text of
// work in progress, which stands still with reduced motion.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["status", "shimmer", "separator"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`marker/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("marker", example, { theme });
        await expect(
          page.locator('[data-slot="marker"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shimmer", () => {
  const TEXT = '[data-slot="marker-content"]';
  const style = (page: import("@playwright/test").Page) =>
    page.locator(TEXT).evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        name: s.animationName,
        color: s.color,
        image: s.backgroundImage,
        x: s.backgroundPositionX,
      };
    });

  test("moves while the work goes on, and ends with it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("marker", "shimmer");
    const first = await style(page);
    expect(first.name).toBe("moja-shimmer");
    expect(first.image).toContain("linear-gradient");
    await expect.poll(async () => (await style(page)).x).not.toBe(first.x);
    await page.getByRole("button", { name: "Finish" }).click();
    await expect(page.getByRole("status")).toHaveText("12 invoices read");
    expect((await style(page)).name).toBe("none");
  });

  test("with reduced motion the text stands still in the colour of a marker", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("marker", "shimmer");
    const still = await style(page);
    expect(still.name).toBe("none");
    expect(still.image).toBe("none");
    expect(still.color).toBe(
      await page
        .locator('[data-slot="marker"]')
        .evaluate((el) => getComputedStyle(el).color),
    );
  });
});
