// Avatar (class A): no keyboard widget, so this proves what the browser decides:
// the shadcn sizes and shapes, the fallback with no picture and with a picture that
// fails to load, the group's overlap and ring, the Kiswahili text, and axe on every
// example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = [
  "image",
  "fallback",
  "sizes",
  "group",
  "status",
  "looks",
] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("avatar", example, { theme });
        await expect(
          page.locator('[data-slot="avatar"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shapes", () => {
  test("sm, default and lg are 24, 32 and 40 px and round", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("avatar", "sizes");
    const expected: Record<string, number> = { sm: 24, default: 32, lg: 40 };
    for (const [size, edge] of Object.entries(expected)) {
      const avatar = page.locator(`[data-slot="avatar"][data-size="${size}"]`);
      const box = await avatar.boundingBox();
      expect(box?.width, `${size} width`).toBeCloseTo(edge, 0);
      expect(box?.height, `${size} height`).toBeCloseTo(edge, 0);
      const radius = await avatar.evaluate(
        (el) => getComputedStyle(el).borderTopLeftRadius,
      );
      // rounded-full is a very large radius, so the box is a circle
      expect(parseFloat(radius)).toBeGreaterThanOrEqual(edge / 2);
    }
  });

  test("the fallback fills the avatar and is muted, with smaller text at sm", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("avatar", "sizes");
    const sm = page.locator('[data-size="sm"] [data-slot="avatar-fallback"]');
    const md = page.locator(
      '[data-size="default"] [data-slot="avatar-fallback"]',
    );
    const smBox = await sm.boundingBox();
    expect(smBox?.width).toBeCloseTo(24, 0);
    expect(await sm.evaluate((el) => getComputedStyle(el).fontSize)).toBe(
      "12px",
    );
    expect(await md.evaluate((el) => getComputedStyle(el).fontSize)).toBe(
      "14px",
    );
    const background = await md.evaluate(
      (el) => getComputedStyle(el).backgroundColor,
    );
    expect(background).not.toBe("rgba(0, 0, 0, 0)");
  });
});

test.describe("the picture", () => {
  test("a picture is drawn over the fallback and is named by its alt, in both languages", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("avatar", "image", { locale: "en" });
    const image = page.getByRole("img", { name: "Amina Juma" });
    await expect(image).toBeVisible();
    const background = await image.evaluate(
      (el) => getComputedStyle(el).backgroundImage,
    );
    expect(background).toMatch(/^url\("data:image\/svg\+xml,/);
    // no <img> element: a failed one would paint a broken-image icon
    await expect(page.locator("img")).toHaveCount(0);

    // the image lies over the fallback, in the same box
    const fallback = page.locator('[data-slot="avatar-fallback"]').first();
    const imageBox = await image.boundingBox();
    const fallbackBox = await fallback.boundingBox();
    expect(imageBox?.x).toBeCloseTo(fallbackBox!.x, 0);
    expect(imageBox?.width).toBeCloseTo(fallbackBox!.width, 0);
    const top = await image.evaluate((el) => {
      const r = el.getBoundingClientRect();
      return document
        .elementFromPoint(r.x + r.width / 2, r.y + r.height / 2)
        ?.getAttribute("data-slot");
    });
    expect(top).toBe("avatar-image");

    await gotoExample("avatar", "image", { locale: "sw" });
    await expect(page.getByRole("img", { name: "Amina Juma" })).toBeVisible();
  });

  test("with no src the initials show", async ({ page, gotoExample }) => {
    await gotoExample("avatar", "fallback");
    const avatar = page.locator("#example-no-src");
    await expect(avatar.locator('[data-slot="avatar-image"]')).toHaveCount(0);
    await expect(avatar.locator('[data-slot="avatar-fallback"]')).toHaveText(
      "NK",
    );
    await expect(avatar.locator('[data-slot="avatar-fallback"]')).toBeVisible();
  });

  test("with a src that fails to load the initials still show, and nothing is painted over them", async ({
    page,
    gotoExample,
  }) => {
    const failed: string[] = [];
    page.on("requestfailed", (r) => failed.push(r.url()));
    page.on("response", (r) => {
      if (r.status() >= 400) failed.push(r.url());
    });
    await gotoExample("avatar", "fallback");
    const avatar = page.locator("#example-broken");
    await expect(avatar.locator('[data-slot="avatar-image"]')).toHaveCount(1);
    await expect
      .poll(() => failed.some((u) => u.includes("missing-avatar.png")))
      .toBe(true);

    const fallback = avatar.locator('[data-slot="avatar-fallback"]');
    await expect(fallback).toHaveText("JA");
    await expect(fallback).toBeVisible();

    // The image span is transparent, so what is seen at the centre is the fallback's
    // background, and the text is not covered by a broken-image icon or alt text.
    const painted = await avatar
      .locator('[data-slot="avatar-image"]')
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          color: s.backgroundColor,
          text: el.textContent,
          children: el.children.length,
        };
      });
    expect(painted.color).toBe("rgba(0, 0, 0, 0)");
    expect(painted.text).toBe("");
    expect(painted.children).toBe(0);
  });
});

test.describe("group", () => {
  test("avatars overlap by 8px and carry a 2px background ring, with the count last", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("avatar", "group");
    const group = page.locator('[data-slot="avatar-group"]').first();
    const avatars = group.locator('[data-slot="avatar"]');
    await expect(avatars).toHaveCount(3);
    const first = await avatars.nth(0).boundingBox();
    const second = await avatars.nth(1).boundingBox();
    expect(second!.x - (first!.x + first!.width)).toBeCloseTo(-8, 0);

    const ring = await avatars.nth(0).evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        shadow: s.boxShadow,
        background: getComputedStyle(document.body).backgroundColor,
      };
    });
    // ring-2 is a 2px spread in the page background colour
    expect(ring.shadow).toContain("2px");
    expect(ring.shadow).toContain(ring.background);

    const count = group.locator('[data-slot="avatar-group-count"]');
    await expect(count).toHaveText("+3");
    const box = await count.boundingBox();
    expect(box?.width).toBeCloseTo(32, 0);
    expect(box?.height).toBeCloseTo(32, 0);
  });

  test("the overlap reverses in a right-to-left page", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("avatar", "group");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl"),
    );
    const avatars = page
      .locator('[data-slot="avatar-group"]')
      .first()
      .locator('[data-slot="avatar"]');
    const first = await avatars.nth(0).boundingBox();
    const second = await avatars.nth(1).boundingBox();
    // the second avatar now sits to the left of the first
    expect(second!.x).toBeLessThan(first!.x);
    expect(first!.x - (second!.x + second!.width)).toBeCloseTo(-8, 0);
  });
});

test.describe("languages", () => {
  test("the examples read in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("avatar", "fallback", { locale: "sw" });
    await expect(
      page.getByText("Hakuna picha: herufi za kwanza zinaonekana."),
    ).toBeVisible();
    await expect(page.getByText("No picture")).toHaveCount(0);
  });
});

test.describe("status", () => {
  test("the dot stands on the corner and is not clipped, and has a word", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("avatar", "status");
    const avatar = page.locator("[data-slot=avatar]").first();
    const dot = avatar.locator("[data-slot=avatar-status]");
    await expect(dot).toHaveText("Online");
    const [a, d] = [await avatar.boundingBox(), await dot.boundingBox()];
    expect(d!.x + d!.width).toBeCloseTo(a!.x + a!.width, 0);
    expect(d!.y + d!.height).toBeCloseTo(a!.y + a!.height, 0);
    expect(await avatar.evaluate((el) => getComputedStyle(el).overflow)).toBe(
      "visible",
    );
  });
});
