// Alert (class A): no widget script, so this proves what the browser decides:
// the live-region roles, shadcn's box (10 px radius, 1 px border, 16 by 12
// padding), the icon column, the destructive colours, the Kiswahili text, and
// axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "destructive", "notice"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("alert", example, { theme });
        await expect(
          page.locator('#example-root [data-slot="alert"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("roles", () => {
  test("a default alert is a status and a destructive one is an alert", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert", "basic");
    const root = page.locator("#example-root");
    await expect(root.getByRole("status")).toHaveCount(2);
    await expect(root.getByRole("alert")).toHaveCount(0);

    await gotoExample("alert", "destructive");
    await expect(root.getByRole("alert")).toHaveCount(1);
    await expect(root.getByRole("status")).toHaveCount(0);

    await gotoExample("alert", "notice");
    await expect(root.getByRole("status")).toHaveCount(2);
    await expect(root.getByRole("alert")).toHaveCount(1);
  });

  test("the icon is hidden from assistive technology and the text names the alert", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert", "basic");
    const first = page.locator('#example-root [data-slot="alert"]').first();
    await expect(first.locator("> svg")).toHaveAttribute("aria-hidden", "true");
    await expect(first.getByRole("status")).toHaveCount(0);
    await expect(
      page.getByRole("status").filter({ hasText: "Payment received" }),
    ).toBeVisible();
  });
});

test.describe("shapes", () => {
  test("the box is rounded-lg (10px), 1px bordered, padded 16 by 12", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert", "basic");
    const alert = page.locator('#example-root [data-slot="alert"]').first();
    const s = await alert.evaluate((el) => {
      const c = getComputedStyle(el);
      return {
        radius: c.borderTopLeftRadius,
        border: c.borderTopWidth,
        px: c.paddingLeft,
        py: c.paddingTop,
        display: c.display,
        fontSize: c.fontSize,
      };
    });
    expect(s).toEqual({
      radius: "10px",
      border: "1px",
      px: "16px",
      py: "12px",
      display: "grid",
      fontSize: "14px",
    });
  });

  test("the icon takes a 16 px column and the text starts 12 px after it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert", "basic");
    const alert = page.locator('#example-root [data-slot="alert"]').first();
    const box = await alert.boundingBox();
    const svg = await alert.locator("> svg").boundingBox();
    const title = await alert
      .locator('[data-slot="alert-title"]')
      .boundingBox();
    // border 1 + padding 16
    expect(svg!.x - box!.x).toBeCloseTo(17, 0);
    expect(svg!.width).toBeCloseTo(16, 0);
    expect(title!.x - svg!.x).toBeCloseTo(16 + 12, 0);
  });

  test("with no icon the text uses the full width", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert", "notice");
    const alert = page.locator('#example-root [data-slot="alert"]').first();
    const box = await alert.boundingBox();
    const title = await alert
      .locator('[data-slot="alert-title"]')
      .boundingBox();
    expect(title!.x - box!.x).toBeCloseTo(17, 0);
  });
});

test.describe("colours", () => {
  test("a destructive alert's text is not the default text colour", async ({
    page,
    gotoExample,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("alert", "notice", { theme });
      const colors = await page
        .locator('#example-root [data-slot="alert"]')
        .evaluateAll((els) => els.map((el) => getComputedStyle(el).color));
      // default, default, destructive
      expect(colors[0]).toBe(colors[1]);
      expect(colors[2]).not.toBe(colors[0]);
    });
  });
});

test.describe("languages", () => {
  test("the text reads in English and in Kiswahili", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("alert", "destructive", { locale: "en" });
    await expect(page.getByRole("alert")).toContainText("Payment failed");

    await gotoExample("alert", "destructive", { locale: "sw" });
    await expect(page.getByRole("alert")).toContainText(
      "Malipo hayakufanikiwa",
    );
    await expect(page.getByText("Payment failed")).toHaveCount(0);
  });
});
