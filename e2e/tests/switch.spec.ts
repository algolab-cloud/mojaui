// Switch (M2-01), in the browser: a native checkbox with role="switch", Space
// toggles it, the thumb moves, shadcn's 32 by 18.4 px track, a form sends false
// for an off switch, and every example passes axe in both themes.
import { test, expect } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to checkboxes, radios,
// buttons and the like with Option+Tab, because "Press Tab to highlight each
// item" is off by default. Elsewhere it is plain Tab.
const macWebkit = () =>
  test.info().project.name === "webkit" && process.platform === "darwin";
const tab = (shift = false) =>
  `${macWebkit() ? "Alt+" : ""}${shift ? "Shift+" : ""}Tab`;

const EXAMPLES = ["basic", "disabled", "with_field", "with_label"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`switch/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("switch", example, { theme });
        await expect(page.getByRole("switch").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("keyboard and pointer", () => {
  test("is a switch, named by its aria-label, and Space turns it on and off", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "basic");
    const sw = page.getByRole("switch", { name: "Airplane mode" });
    await expect(sw).not.toBeChecked();
    await sw.focus();
    await page.keyboard.press("Space");
    await expect(sw).toBeChecked();
    await expect(sw).toBeFocused();
    await page.keyboard.press("Space");
    await expect(sw).not.toBeChecked();
  });

  test("Tab reaches the switch and draws the 2 px outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "basic");
    await page.keyboard.press(tab());
    const sw = page.locator("#example-off");
    await expect(sw).toBeFocused();
    expect(
      await sw.evaluate((el) => {
        const s = getComputedStyle(el);
        return { width: s.outlineWidth, style: s.outlineStyle };
      }),
    ).toEqual({ width: "2px", style: "solid" });
  });

  test("clicking the label turns the switch on", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "with_label");
    await page.getByText("Airplane mode").click();
    await expect(page.locator("#example-airplane")).toBeChecked();
  });

  test("a disabled switch cannot be turned on", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "disabled");
    const off = page.locator("#example-off");
    await expect(off).toBeDisabled();
    await off.click({ force: true });
    await expect(off).not.toBeChecked();
    await expect(page.locator("#example-on")).toBeChecked();
  });
});

test.describe("shadcn's switch", () => {
  test("the track is 32 by 18.4 px and round, the small one 24 by 14", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "basic");
    const box = async (id: string) =>
      page.locator(`#${id}`).evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          width: parseFloat(s.width),
          height: parseFloat(s.height),
          radius: parseFloat(s.borderTopLeftRadius) > 100 ? "round" : s.borderTopLeftRadius,
        };
      });
    const normal = await box("example-off");
    expect(normal.width).toBe(32);
    expect(normal.height).toBeCloseTo(18.4, 1);
    expect(normal.radius).toBe("round");
    const small = await box("example-small");
    expect(small.width).toBe(24);
    expect(small.height).toBe(14);
  });

  test("the thumb sits at the start when off and at the end when on", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "basic");
    const sw = page.locator("#example-off");
    const thumb = page.locator("#example-off ~ [data-slot=switch-thumb]");
    const track = (await sw.boundingBox())!;
    const off = (await thumb.boundingBox())!;
    expect(off.x - track.x).toBeLessThan(3);
    await sw.check();
    // The thumb transition is short; wait for it to settle.
    await expect
      .poll(async () => (await thumb.boundingBox())!.x - track.x)
      .toBeGreaterThan(track.width - off.width - 3);
    const on = (await thumb.boundingBox())!;
    expect(track.x + track.width - (on.x + on.width)).toBeLessThan(3);
  });

  test("the track changes colour when on", async ({ page, gotoExample }) => {
    await gotoExample("switch", "basic");
    const colour = (id: string) =>
      page
        .locator(`#${id}`)
        .evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(await colour("example-on")).not.toBe(await colour("example-off"));
  });

  test("the thumb moves the other way in a right-to-left page", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "basic");
    await page.evaluate(() => document.documentElement.setAttribute("dir", "rtl"));
    const sw = page.locator("#example-off");
    const thumb = page.locator("#example-off ~ [data-slot=switch-thumb]");
    const track = (await sw.boundingBox())!;
    const off = (await thumb.boundingBox())!;
    // Off, in rtl: the thumb is at the right edge.
    expect(track.x + track.width - (off.x + off.width)).toBeLessThan(3);
    await sw.check();
    await expect
      .poll(async () => (await thumb.boundingBox())!.x - track.x)
      .toBeLessThan(3);
  });
});

test.describe("forms", () => {
  test("an off switch sends false, an on switch sends true", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "basic");
    const sent = () =>
      page.evaluate(() => {
        const form = document.createElement("form");
        const originals = [...document.querySelectorAll("#example input")] as HTMLInputElement[];
        for (const input of originals) {
          const copy = input.cloneNode() as HTMLInputElement;
          copy.checked = input.checked;
          form.appendChild(copy);
        }
        return [...new FormData(form).entries()];
      });
    const before = await sent();
    expect(before).toContainEqual(["off", "false"]);
    expect(before).toContainEqual(["on", "true"]);
    await page.locator("#example-off").check();
    expect(await sent()).toContainEqual(["off", "true"]);
  });
});

test.describe("in a field", () => {
  test("the label, the description and the error are wired to the switch", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("switch", "with_field");
    const sw = page.locator("#example-consent");
    await expect(sw).toHaveAttribute("aria-invalid", "true");
    await expect(sw).toHaveAccessibleName("Share usage data");
    await expect(sw).toHaveAccessibleDescription(
      /It helps us fix problems sooner\.\s*Turn this on to continue\./,
    );
    // The switch comes before its label in a horizontal field.
    const x = (await sw.boundingBox())!.x;
    const labelX = (await page.locator("#example-consent-label").boundingBox())!.x;
    expect(x).toBeLessThan(labelX);
  });
});
