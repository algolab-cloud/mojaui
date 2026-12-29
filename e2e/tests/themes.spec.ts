// The theme builder: a choice shows in the preview without loading it again, the
// address keeps it, and the keys leave text fields alone.
import { type Locator, type Page } from "@playwright/test";
import { test, expect, gotoPage, axeCheck, reconnect, waitConnected, at } from "../fixtures/moja";

const frame = (page: Page, mode = "light", scene = "cards") =>
  page.frameLocator(`#preview-${mode}-${scene}`);
const side = (page: Page) => page.locator("aside").first();
const code = (page: Page) =>
  page.locator("#theme-builder").getAttribute("data-code");

async function open(page: Page, path = "/themes", opts = {}) {
  await gotoPage(page, path, opts);
  await expect(
    page
      .frameLocator("[data-theme-preview]")
      .first()
      .locator("[data-phx-main].phx-connected"),
  ).toBeAttached();
}

async function choose(page: Page, field: string, value: string) {
  await page.locator(`#side-${field}`).getByRole("button").first().click();
  const was = await code(page);
  await page
    .locator(`#side-${field}-form label:has(input[value="${value}"])`)
    .click();
  await expect.poll(() => code(page)).not.toBe(was);
}

// The colour a button has once its transition is over.
const settled = (button: Locator) =>
  button.evaluate(async (el) => {
    await Promise.allSettled(el.getAnimations().map((a) => a.finished));
    return getComputedStyle(el).backgroundColor;
  });

const colour = async (page: Page, mode = "light") => {
  await page.mouse.move(0, 0); // Not the colour under the pointer.
  return settled(
    frame(page, mode).getByRole("button", { name: "See the whole report" }),
  );
};

test.beforeEach(({}, info) => {
  info.setTimeout(60_000);
});

test("a choice shows at once in the same preview, and undo takes it back @docs", async ({
  page,
}) => {
  await open(page);
  const before = await colour(page);
  await frame(page)
    .locator("body")
    .evaluate((b) => (b.dataset.same = "yes"));
  await choose(page, "accent", "teal");
  await expect.poll(() => colour(page)).not.toBe(before);
  await choose(page, "radius", "none");
  await expect(
    frame(page).getByRole("button", { name: "See the whole report" }),
  ).toHaveCSS("border-radius", "0px");
  await expect(frame(page).locator("body")).toHaveAttribute("data-same", "yes");
  // The panel does not change its own look.
  await expect(
    side(page).getByRole("button", { name: "Get code" }),
  ).not.toHaveCSS("border-radius", "0px");
  await page.keyboard.press("Escape");
  for (const _ of [1, 2])
    await side(page).getByRole("button", { name: "Undo" }).click();
  await expect.poll(() => colour(page)).toBe(before);
});

test("charts take the new colours @docs", async ({ page }) => {
  await open(page);
  const chart = frame(page)
    .locator("#scene-bars canvas, #scene-bars svg")
    .first();
  await expect(chart).toBeVisible();
  const bars = () =>
    frame(page)
      .locator("#scene-bars svg path")
      .evaluateAll((all) => all.map((p) => p.getAttribute("fill")).join(" "));
  await expect.poll(bars).toContain("rgb");
  const before = await bars();
  await choose(page, "charts", "rose");
  await expect.poll(bars).not.toBe(before);
});

test("the address, a reload and a lost connection keep theme and steps @docs", async ({
  page,
}) => {
  await open(page);
  await choose(page, "base", "sand");
  await choose(page, "accent", "violet");
  await expect(page).toHaveURL(at(/\/themes\/a\w{6,}/));
  const wanted = await code(page);
  const shown = await colour(page);
  await reconnect(page);
  expect(await code(page)).toBe(wanted);
  await expect(side(page).getByRole("button", { name: "Undo" })).toBeEnabled();
  await page.reload();
  await waitConnected(page);
  expect(await code(page)).toBe(wanted);
  await expect.poll(() => colour(page)).toBe(shown);
  const undo = side(page).getByRole("button", { name: "Undo" });
  await expect(undo).toBeEnabled();
  await undo.click();
  // LiveView drops a click on a button whose last one is not answered yet.
  await expect.poll(() => code(page)).not.toBe(wanted);
  await undo.click();
  await expect(undo).toBeDisabled();
  await expect(page).toHaveURL(at(/\/themes(\?|$)/));
});

test("keys work on the page and in the preview, never while typing @docs", async ({
  page,
}) => {
  await open(page);
  const first = await code(page);
  await page.locator("body").press("r");
  await expect.poll(() => code(page)).not.toBe(first);
  const second = await code(page);
  await page.keyboard.press("ControlOrMeta+z");
  await expect.poll(() => code(page)).toBe(first);
  await page.keyboard.press("ControlOrMeta+Shift+z");
  await expect.poll(() => code(page)).toBe(second);
  await page.keyboard.press("Shift+R");
  await expect.poll(() => code(page)).toBe(first);

  // In the preview: a button there, then a text field there.
  await frame(page)
    .getByRole("button", { name: "See the whole report" })
    .press("r");
  await expect.poll(() => code(page)).not.toBe(first);
  const third = await code(page);
  await frame(page).locator("#scene-note").first().fill("");
  await frame(page).locator("#scene-note").first().pressSequentially("rdoc");
  await page.waitForTimeout(300);
  expect(await code(page)).toBe(third);

  // In the field for a code.
  await page
    .locator("h1")
    .first()
    .evaluate(() => (document.activeElement as HTMLElement)?.blur());
  await page.locator("body").press("o");
  const field = page.getByRole("textbox", { name: "Preset code" });
  await expect(field).toBeFocused();
  await field.pressSequentially("rdoc");
  await expect(field).toHaveValue("rdoc");
  expect(await code(page)).toBe(third);
  await field.press("Enter");
  await expect(
    page.getByRole("alert").filter({ hasText: "not a preset code" }),
  ).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(field).toBeHidden();
  await page.locator("body").press("d");
  await expect(page.locator("#preview-dark-cards")).toBeVisible();
});

test("the preview starts as the site is, and follows its switch until one is chosen @docs", async ({
  page,
}) => {
  await open(page, "/themes", { theme: "dark" });
  const html = (mode: string) => frame(page, mode).locator("html");
  await expect(html("dark")).toHaveClass(/dark/);
  await expect(
    page.getByRole("button", { name: "Dark", exact: true }).first(),
  ).toHaveAttribute("aria-pressed", "true");
  await page.evaluate(() =>
    window.dispatchEvent(new Event("moja-docs:toggle-theme")),
  );
  await expect(html("light")).not.toHaveClass(/dark/);
  await page.locator('button[phx-click="view"][value="dark"]').click();
  await expect(page).toHaveURL(/view=dark/);
  await expect(html("dark")).toHaveClass(/dark/);
});

test("opening a scene leaves the focus on the page @docs", async ({ page }) => {
  await open(page);
  const forms = page.getByRole("button", { name: "Forms", exact: true });
  await forms.focus();
  await page.keyboard.press("Enter");
  await expect(
    frame(page, "light", "forms").getByRole("menuitem", {
      name: "Mark as paid",
    }),
  ).toBeVisible();
  await page.waitForTimeout(500);
  await expect(forms).toBeFocused();
});

test("a font is fetched only when it is chosen @docs", async ({ page }) => {
  const fonts: string[] = [];
  page.on("request", (r) => r.url().endsWith(".woff2") && fonts.push(r.url()));
  // The site's own font comes with the page, and the list of fonts brings the letters of their names.
  const whole = () =>
    fonts.filter((f) => !/\/fonts\/(inter-latin\.|names\/)/.test(f));
  await open(page);
  expect(whole()).toEqual([]);
  expect(fonts.filter((f) => f.includes("/names/"))).toEqual([]);
  await choose(page, "font", "lora");
  await expect.poll(() => whole().length).toBeGreaterThan(0);
  expect(whole().every((f) => /\/fonts\/lora-/.test(f))).toBe(true);
  expect(
    fonts.some((f) => f.endsWith("/fonts/names/playfair-display.woff2")),
  ).toBe(true);
  await expect
    .poll(() =>
      frame(page)
        .locator("body")
        .evaluate((b) => b.ownerDocument.fonts.check("16px Lora")),
    )
    .toBe(true);
  await expect(frame(page).locator("body")).toHaveCSS("font-family", /Lora/);
});

test("the page's own text stays in the site's font when a style is added @docs", async ({
  page,
  browserName,
}) => {
  test.skip(browserName !== "chromium", "only Chromium asks the server again");
  // A new style makes the browser take its fonts again. If it has to ask the server first, it
  // draws the stand-in font meanwhile. A picture adds a style, so the first one showed it.
  const asked: number[] = [];
  page.on(
    "response",
    (r) => r.url().includes("/fonts/inter-latin.") && asked.push(r.status()),
  );
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/themes?locale=en");
  await waitConnected(page);
  await page.waitForTimeout(900);
  const [first, second] = [await page.screenshot(), await page.screenshot()];
  expect(asked.filter((status) => status === 304)).toEqual([]);
  expect(first.equals(second), "the first picture is like the second").toBe(
    true,
  );
});

test("an own colour that fails is named and mended @docs", async ({ page }) => {
  await open(page);
  await side(page).getByRole("button", { name: "Own colours" }).click();
  await page.locator("#side-light-primary-text").fill("#bbbbbb");
  await page.locator("#side-light-primary-text").blur();
  await expect.poll(() => colour(page)).toBe("rgb(187, 187, 187)");
  await side(page)
    .getByRole("button", { name: /Contrast/ })
    .click();
  const failures = page.locator("#side-failures");
  await expect(failures).toBeVisible();
  for (let i = 0; i < 20 && (await failures.isVisible()); i++) {
    const was = await code(page);
    await failures.getByRole("button", { name: /^Make/ }).first().click();
    await expect.poll(() => code(page)).not.toBe(was);
  }
  await expect(side(page)).toContainText("All 144 pairs pass");
});

test("get code: tabs, copy and download @docs", async ({
  page,
  browserName,
}) => {
  await open(page);
  await choose(page, "accent", "teal");
  await page.keyboard.press("Escape");
  const wanted = await code(page);
  await side(page).getByRole("button", { name: "Get code" }).click();
  const dialog = page.getByRole("dialog", { name: "Get code" });
  await expect(dialog).toContainText(`mix moja_ui.init --preset ${wanted}`);
  await dialog.getByRole("tab", { name: "App with mojaui" }).click();
  await expect(dialog.locator("#code-existing")).toContainText(
    `mix moja_ui.theme ${wanted}`,
  );
  await dialog.getByRole("tab", { name: "CSS" }).click();
  const download = page.waitForEvent("download");
  await dialog.getByRole("link", { name: "Download" }).click();
  expect((await download).suggestedFilename()).toBe("moja_ui.css");
  await page.keyboard.press("Escape");
  await expect(dialog).toBeHidden();
  if (browserName === "chromium") {
    await page
      .context()
      .grantPermissions(["clipboard-read", "clipboard-write"]);
    await side(page)
      .getByRole("button", { name: /Copy preset code/ })
      .click();
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe(
      wanted,
    );
  }
});

for (const theme of ["light", "dark"] as const)
  for (const locale of ["en", "sw"] as const)
    test(`names, contrast and width (${theme}, ${locale}) @docs`, async ({
      page,
    }) => {
      await open(page, "/themes?scene=forms", { theme, locale });
      await axeCheck(page);
      for (const panel of ["colours", "checks"]) {
        await side(page).locator(`button[value=${panel}]`).click();
        await expect(
          side(page).locator(`button[value=${panel}]`),
        ).toHaveAttribute("aria-pressed", "true");
        await axeCheck(page);
      }
      await page.setViewportSize({ width: 390, height: 844 });
      await expect(
        page.locator("#settings").getByRole("button").first(),
      ).toBeVisible();
      await axeCheck(page);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(390);
    });

test("on a phone the settings are in a drawer over the preview @docs", async ({
  page,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await open(page);
  const before = await colour(page);
  await page.getByRole("button", { name: "Change" }).click();
  const drawer = page.getByRole("dialog", { name: "Theme settings" });
  await expect(drawer).toBeVisible();
  // What changes stays in its true colours above the drawer.
  await expect(page.locator("#settings-backdrop")).toHaveCSS(
    "background-color",
    "rgba(0, 0, 0, 0)",
  );
  expect((await drawer.boundingBox())!.y).toBeGreaterThan(300);
  await drawer.locator("#sheet-accent").getByRole("button").first().click();
  await page
    .locator('#sheet-accent-form label:has(input[value="teal"])')
    .click();
  await expect.poll(() => colour(page)).not.toBe(before);
  await axeCheck(page);
  await page.keyboard.press("Escape");
  await expect(drawer).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(drawer).toBeHidden();
});

test("on a phone the open menu does not lie over the form @docs", async ({
  page,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await open(page, "/themes?scene=forms");
  const forms = frame(page, "light", "forms");
  const item = forms.getByRole("menuitem", { name: "Cancel the order" });
  await expect(item).toBeVisible();
  const menu = (await item.boundingBox())!;
  const form = (await forms.locator("#customer-form").boundingBox())!;
  expect(menu.y + menu.height).toBeLessThan(form.y);
});
