// Progress (class A): the ARIA values, the track and indicator as the browser draws
// them, the indeterminate animation and its reduced-motion stop, the Kiswahili
// names, and axe on every example in both themes.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["values", "indeterminate", "with_label"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("progress", example, { theme });
        await expect(page.getByRole("progressbar").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("aria", () => {
  test("each bar has a name, a range and a value", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("progress", "values");
    const bars = page.getByRole("progressbar");
    await expect(bars).toHaveCount(5);
    const read = await bars.evaluateAll((els) =>
      els.map((el) => ({
        name: el.getAttribute("aria-label"),
        min: el.getAttribute("aria-valuemin"),
        max: el.getAttribute("aria-valuemax"),
        now: el.getAttribute("aria-valuenow"),
      })),
    );
    expect(read).toEqual([
      { name: "Not started", min: "0", max: "100", now: "0" },
      { name: "A third done", min: "0", max: "100", now: "33" },
      { name: "Nearly there", min: "0", max: "100", now: "72" },
      { name: "Finished", min: "0", max: "100", now: "100" },
      { name: "Three of twelve steps", min: "0", max: "12", now: "3" },
    ]);
    // Playwright reads the same through the accessibility tree
    await expect(
      page.getByRole("progressbar", { name: "Nearly there" }),
    ).toHaveAttribute("aria-valuenow", "72");
  });

  test("an indeterminate bar has no aria-valuenow", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("progress", "indeterminate");
    const bar = page.getByRole("progressbar", {
      name: "Preparing your report",
    });
    await expect(bar).toBeVisible();
    await expect(bar).not.toHaveAttribute("aria-valuenow", /.*/);
    await expect(bar).toHaveAttribute("aria-valuemax", "100");
  });
});

test.describe("shape", () => {
  test("the track is 8px tall, round and tinted; the indicator is as wide as the value", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("progress", "values");
    const track = page.getByRole("progressbar", { name: "A third done" });
    const trackBox = await track.boundingBox();
    expect(trackBox?.height).toBeCloseTo(8, 0);
    const style = await track.evaluate((el) => {
      const s = getComputedStyle(el);
      return {
        radius: s.borderTopLeftRadius,
        fill: s.backgroundColor,
        overflow: s.overflow,
      };
    });
    expect(parseFloat(style.radius)).toBeGreaterThanOrEqual(4);
    expect(style.overflow).toBe("hidden");
    expect(style.fill).not.toBe("rgba(0, 0, 0, 0)");

    const indicator = track.locator('[data-slot="progress-indicator"]');
    const indicatorBox = await indicator.boundingBox();
    expect(indicatorBox!.width / trackBox!.width).toBeCloseTo(0.33, 2);
    // the indicator uses the solid primary colour, the track a tint of it
    const fills = await page.evaluate(() => {
      const bar = document.querySelector('[aria-label="A third done"]')!;
      return [
        getComputedStyle(bar).backgroundColor,
        getComputedStyle(bar.firstElementChild!).backgroundColor,
      ];
    });
    expect(fills[0]).not.toBe(fills[1]);
  });

  test("the full bar fills the track and the empty bar has no width", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("progress", "values");
    const full = page.getByRole("progressbar", { name: "Finished" });
    const fullTrack = await full.boundingBox();
    const fullBar = await full.locator("div").boundingBox();
    expect(fullBar?.width).toBeCloseTo(fullTrack!.width, 0);
    const empty = page.getByRole("progressbar", { name: "Not started" });
    expect((await empty.locator("div").boundingBox())?.width ?? 0).toBeCloseTo(
      0,
      0,
    );
  });

  test("the bar fills from the end in a right-to-left page", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("progress", "values");
    await page.evaluate(() =>
      document.documentElement.setAttribute("dir", "rtl"),
    );
    const track = page.getByRole("progressbar", { name: "A third done" });
    const trackBox = await track.boundingBox();
    const indicator = await track.locator("div").boundingBox();
    expect(indicator!.x + indicator!.width).toBeCloseTo(
      trackBox!.x + trackBox!.width,
      0,
    );
  });
});

test.describe("indeterminate", () => {
  test("the indicator travels", async ({ page, gotoExample }) => {
    await page.emulateMedia({ reducedMotion: "no-preference" });
    await gotoExample("progress", "indeterminate");
    const name = await page
      .locator('[data-slot="progress-indicator"]')
      .evaluate((el) => getComputedStyle(el).animationName);
    expect(name).toBe("moja-travel");
  });

  test("the travel stops under reduced motion and the indicator stays", async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("progress", "indeterminate");
    const indicator = page.locator('[data-slot="progress-indicator"]');
    expect(
      await indicator.evaluate((el) => getComputedStyle(el).animationName),
    ).toBe("none");
    expect((await indicator.boundingBox())?.width).toBeGreaterThan(0);
  });
});

test.describe("with a visible label", () => {
  test("the bar is named like the text above it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("progress", "with_label");
    await expect(page.getByText("Uploading photos").first()).toBeVisible();
    await expect(
      page.getByRole("progressbar", { name: "Uploading photos" }),
    ).toHaveAttribute("aria-valuenow", "64");
  });
});

test.describe("languages", () => {
  test("the bars are named in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("progress", "values", { locale: "sw" });
    await expect(
      page.getByRole("progressbar", { name: "Haijaanza" }),
    ).toBeVisible();
    await expect(
      page.getByRole("progressbar", { name: "Not started" }),
    ).toHaveCount(0);
    await gotoExample("progress", "indeterminate", { locale: "sw" });
    await expect(
      page.getByRole("progressbar", { name: "Inaandaa ripoti yako" }),
    ).toBeVisible();
  });
});
