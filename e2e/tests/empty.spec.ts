// Empty (class A): the shadcn frame and media tile as the browser draws them, the
// layout of the parts, the Kiswahili text, and axe on every example in both themes.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["no_results", "inbox", "looks"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("empty", example, { theme });
        await expect(page.locator('[data-slot="empty"]').first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shape", () => {
  test("the media tile is 40px, muted and 10px round, with a 24px icon", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("empty", "no_results");
    const tile = page.locator('[data-slot="empty-icon"]');
    const box = await tile.boundingBox();
    expect(box?.width).toBeCloseTo(40, 0);
    expect(box?.height).toBeCloseTo(40, 0);
    const style = await tile.evaluate((el) => {
      const s = getComputedStyle(el);
      return { radius: s.borderTopLeftRadius, fill: s.backgroundColor };
    });
    expect(style.radius).toBe(corners.lg);
    expect(style.fill).not.toBe("rgba(0, 0, 0, 0)");
    const icon = await tile.locator("svg").boundingBox();
    expect(icon?.width).toBeCloseTo(24, 0);
  });

  test("the content is centred: media, title, description and actions share one axis", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("empty", "no_results");
    const frame = await page.locator('[data-slot="empty"]').boundingBox();
    const centre = frame!.x + frame!.width / 2;
    for (const slot of [
      "empty-icon",
      "empty-title",
      "empty-description",
      "empty-content",
    ]) {
      const box = await page.locator(`[data-slot="${slot}"]`).boundingBox();
      expect(box!.x + box!.width / 2, slot).toBeCloseTo(centre, 0);
    }
    const text = await page.locator('[data-slot="empty"]').evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        align: s.textAlign,
        border: s.borderTopStyle,
        radius: s.borderTopLeftRadius,
      };
    });
    expect(text.align).toBe("center");
    expect(text.border).toBe("dashed");
    expect(text.radius).toBe(corners.lg);
  });

  test("the title is 18px medium and the description is 14px and muted", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("empty", "no_results");
    const title = await page
      .locator('[data-slot="empty-title"]')
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return `${s.fontSize}/${s.fontWeight}`;
      });
    expect(title).toBe("18px/500");
    const description = await page
      .locator('[data-slot="empty-description"]')
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return { size: s.fontSize, color: s.color };
      });
    expect(description.size).toBe("14px");
    const titleColor = await page
      .locator('[data-slot="empty-title"]')
      .evaluate((el) => getComputedStyle(el).color);
    expect(description.color).not.toBe(titleColor);
  });

  test("a link in the description is underlined", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("empty", "inbox");
    const link = page.locator('[data-slot="empty-description"] a');
    await expect(link).toBeVisible();
    expect(
      await link.evaluate((el) => getComputedStyle(el).textDecorationLine),
    ).toBe("underline");
  });

  test("the title sits under the tile and above the actions", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("empty", "inbox");
    const y = async (slot: string) =>
      (await page.locator(`[data-slot="${slot}"]`).boundingBox())!.y;
    expect(await y("empty-icon")).toBeLessThan(await y("empty-title"));
    expect(await y("empty-title")).toBeLessThan(await y("empty-description"));
    expect(await y("empty-description")).toBeLessThan(await y("empty-content"));
  });
});

test.describe("languages", () => {
  test("no results reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("empty", "no_results", { locale: "en" });
    await expect(page.getByText("No results found")).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Clear filters" }),
    ).toBeVisible();

    await gotoExample("empty", "no_results", { locale: "sw" });
    await expect(page.getByText("Hakuna matokeo yaliyopatikana")).toBeVisible();
    await expect(
      page.getByRole("button", { name: "Futa vichujio" }),
    ).toBeVisible();
    await expect(page.getByText("No results found")).toHaveCount(0);
  });
});

test("the parts come in one after the other, and are there at once with less motion", async ({
  page,
  gotoExample,
}) => {
  const read = () =>
    page
      .locator("[data-slot=empty-header]")
      .first()
      .evaluate((el) =>
        [...el.children].map((child) => {
          const s = getComputedStyle(child);
          return [s.animationName, parseFloat(s.animationDelay)] as const;
        }),
      );
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await gotoExample("empty", "looks");
  const parts = await read();
  expect(parts.every(([name]) => name === "moja-enter")).toBe(true);
  expect(parts[1][1]).toBeGreaterThan(parts[0][1]);
  expect(parts[2][1]).toBeGreaterThan(parts[1][1]);

  await page.emulateMedia({ reducedMotion: "reduce" });
  await gotoExample("empty", "looks");
  expect((await read()).map(([, delay]) => delay)).toEqual([0, 0, 0]);
});
