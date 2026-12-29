// Kbd (class A): the shadcn key shape in the browser, the colours it takes inside a
// tooltip surface, a hidden label for an icon-only key, and axe on every example in
// both themes.
import { test, expect, corners } from "../fixtures/moja";

const EXAMPLES = ["keys", "combination", "hint", "looks"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("kbd", example, { theme });
        await expect(page.locator("kbd").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shape", () => {
  test("a key is 20px tall, at least 20px wide, with rounded-xs corners and a muted fill", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("kbd", "keys");
    const keys = page.locator('kbd[data-slot="kbd"]');
    await expect(keys).toHaveCount(6);
    for (const i of [0, 4]) {
      const key = keys.nth(i);
      const box = await key.boundingBox();
      expect(box?.height, `key ${i} height`).toBeCloseTo(20, 0);
      expect(box?.width, `key ${i} width`).toBeGreaterThanOrEqual(20);
      const style = await key.evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          radius: s.borderTopLeftRadius,
          fill: s.backgroundColor,
          size: s.fontSize,
        };
      });
      expect(style.radius).toBe(corners.xs);
      expect(style.size).toBe("12px");
      expect(style.fill).not.toBe("rgba(0, 0, 0, 0)");
    }
  });

  test("a combination keeps its keys 4px apart", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("kbd", "combination");
    const group = page.locator('kbd[data-slot="kbd-group"]').nth(1);
    const keys = group.locator('kbd[data-slot="kbd"]');
    await expect(keys).toHaveCount(3);
    const a = await keys.nth(0).boundingBox();
    const b = await keys.nth(1).boundingBox();
    expect(b!.x - (a!.x + a!.width)).toBeCloseTo(4, 0);
  });

  test("an icon key is 12px of icon, named for a screen reader and not for the eye", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("kbd", "combination", { locale: "en" });
    const key = page.locator('kbd[data-slot="kbd"]').first();
    const icon = await key.locator("svg").boundingBox();
    expect(icon?.width).toBeCloseTo(12, 0);
    await expect(key.locator(".sr-only")).toHaveText("Command");
    // sr-only text takes no room: the key is as wide as its icon plus padding
    const box = await key.boundingBox();
    expect(box?.width).toBeLessThan(30);
  });
});

test.describe("tooltip surface", () => {
  test("a key inside a tooltip is drawn in the tooltip's colours, not the muted fill", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("kbd", "hint");
    const plain = page.locator("p kbd[data-slot=kbd]").first();
    const inside = page
      .locator('[data-slot="tooltip-content"] kbd[data-slot=kbd]')
      .first();
    const plainStyle = await plain.evaluate((el) => {
      const s = getComputedStyle(el);
      return { fill: s.backgroundColor, color: s.color };
    });
    const insideStyle = await inside.evaluate((el) => {
      const s = getComputedStyle(el);
      return { fill: s.backgroundColor, color: s.color };
    });
    expect(insideStyle.fill).not.toBe(plainStyle.fill);
    expect(insideStyle.color).not.toBe(plainStyle.color);
  });
});

test.describe("languages", () => {
  test("the hint reads in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("kbd", "hint", { locale: "sw" });
    await expect(page.getByText("Bonyeza")).toBeVisible();
    await expect(page.getByText("ili kufungua utafutaji.")).toBeVisible();
  });
});

test("a raised key sinks while K is held, and comes back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("kbd", "looks");
  const key = page.locator("[data-slot=kbd]", { hasText: "K" }).last();
  await expect(key).not.toHaveAttribute("data-pressed", /.*/);
  await page.keyboard.down("k");
  await expect(key).toHaveAttribute("data-pressed", "");
  await page.keyboard.up("k");
  await expect(key).not.toHaveAttribute("data-pressed", /.*/);
});
