// Colour picker (class C through popover): the area and the sliders by pointer and by key,
// the text field, formats, swatches, the value on the server, a refusal and a patch.
import { test, expect, type Page } from "../fixtures/moja";

const value = (page: Page, id: string) => page.locator(`#${id}`).inputValue();
const kept = (page: Page) => page.locator("#example-kept");

async function dragArea(
  page: Page,
  id: string,
  to: [number, number],
  up = true,
) {
  const box = (await page
    .locator(`#${id}-picker [data-part=area]`)
    .boundingBox())!;
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.mouse.move(box.x + box.width * to[0], box.y + box.height * to[1], {
    steps: 4,
  });
  if (up) await page.mouse.up();
}

for (const example of [
  "basic",
  "inline",
  "form",
  "swatches",
  "formats",
  "server_value",
  "rtl",
]) {
  test(`${example}: no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("color_picker", example, { theme });
      await axeCheck(page);
    });
  });
}

test("the panel opens, stays open for a colour, and gives the focus back", async ({
  page,
  gotoExample,
  axeCheck,
}) => {
  await gotoExample("color_picker", "basic");
  const trigger = page.getByRole("button", { name: /^Accent colour/ });
  await expect(trigger).toHaveAccessibleName("Accent colour: #2f7fb8");
  await trigger.press("Enter");
  await expect(page.getByRole("slider", { name: "Hue" })).toBeVisible();
  await expect(page.locator("#accent-saturation")).toBeFocused();
  await axeCheck(page);
  await page.getByRole("button", { name: "#3f9a5c", exact: true }).click();
  await expect(kept(page)).toHaveText("#3f9a5c");
  await expect(
    page.getByRole("button", { name: "#3f9a5c", exact: true }),
  ).toHaveAttribute("aria-pressed", "true");
  await expect(page.locator("#accent-popover-content")).toBeVisible();
  // The other picker on the page follows the server.
  await expect.poll(() => value(page, "small")).toBe("#3f9a5c");
  await page.keyboard.press("Escape");
  await expect(page.locator("#accent-popover-content")).toBeHidden();
  await expect(trigger).toBeFocused();
  await expect(trigger).toHaveAccessibleName("Accent colour: #3f9a5c");
});

test("the area by pointer and by key", async ({ page, gotoExample }) => {
  await gotoExample("color_picker", "server_value");
  await dragArea(page, "brand-colour", [1.2, 0.5]);
  const saturation = page.getByRole("slider", { name: "Saturation" });
  const brightness = page.getByRole("slider", { name: "Brightness" });
  await expect(saturation).toHaveValue("100");
  await expect(brightness).toHaveValue("50");
  await expect
    .poll(
      async () =>
        (await kept(page).textContent()) ===
        (await value(page, "brand-colour")),
    )
    .toBe(true);

  await page.keyboard.press("ArrowLeft");
  await expect(saturation).toHaveValue("99");
  await expect(saturation).toBeFocused();
  await page.keyboard.press("Shift+ArrowLeft");
  await expect(saturation).toHaveValue("89");
  await page.keyboard.press("ArrowDown");
  await expect(brightness).toHaveValue("49");
  await expect(brightness).toBeFocused();
  await expect(brightness).toHaveAttribute("aria-valuetext", "49%");
  await page.keyboard.press("End");
  await expect(saturation).toHaveValue("100");
  await expect
    .poll(
      async () =>
        (await kept(page).textContent()) ===
        (await value(page, "brand-colour")),
    )
    .toBe(true);
});

test("the hue and the opacity by key; grey keeps its hue", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("color_picker", "inline");
  const hue = page.getByRole("slider", { name: "Hue" });
  await hue.focus();
  await page.keyboard.press("Home");
  await page.keyboard.press("ArrowRight");
  await expect(hue).toHaveValue("1");
  await expect(hue).toHaveAttribute("aria-valuetext", "1°");
  await page.getByRole("slider", { name: "Opacity" }).focus();
  await page.keyboard.press("Home");
  await expect.poll(() => value(page, "inline")).toMatch(/ \/ 0%\)$/);
  await page.keyboard.press("End");
  await expect
    .poll(() => value(page, "inline"))
    .toMatch(/^rgb\(\d+ \d+ \d+\)$/);
  await page.locator("#inline-saturation").focus();
  await page.keyboard.press("Home");
  await expect(hue).toHaveValue("1");
});

test("a lost connection leaves the mark on a wrong colour", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("color_picker", "inline");
  const field = page.getByRole("textbox", { name: "Colour as text" });
  await field.fill("no colour");
  await field.press("Enter");
  await expect(field).toHaveAttribute("aria-invalid", "true");
  // The page is drawn again when the connection is back.
  await reconnect(page);
  await expect(field).toHaveAttribute("aria-invalid", "true");
  await expect(field).toHaveValue("no colour");
});

test("the text field reads every format and writes the chosen one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("color_picker", "inline");
  const field = page.getByRole("textbox", { name: "Colour as text" });
  await expect(field).toHaveValue("rgb(47 127 184 / 90%)");
  await field.fill("oklch(0.6231 0.188 259.81)");
  await expect.poll(() => value(page, "inline")).toBe("rgb(59 130 246)");
  await field.press("Enter");
  await expect(field).toHaveValue("rgb(59 130 246)");
  await page.getByRole("combobox", { name: "Format" }).selectOption("hsl");
  await expect.poll(() => value(page, "inline")).toBe("hsl(217.2 91.2% 59.8%)");
  await expect(field).toHaveValue("hsl(217.2 91.2% 59.8%)");

  await field.fill("no colour");
  await field.press("Enter");
  await expect(field).toHaveAttribute("aria-invalid", "true");
  expect(await value(page, "inline")).toBe("hsl(217.2 91.2% 59.8%)");
  await field.fill("#fff");
  await expect(field).not.toHaveAttribute("aria-invalid", "true");
  await expect(page.locator("[data-part=contrast]")).toContainText("1.0:1");
  await expect(page.locator("[data-part=contrast]")).toContainText(
    "Hard to read",
  );
  await field.fill("#000");
  await expect(page.locator("[data-part=contrast]")).toContainText("21.0:1");
  await expect(page.locator("[data-part=contrast]")).toContainText(
    "Very easy to read",
  );
});

test("a drag and a half-typed colour live through a patch", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("color_picker", "inline");
  await dragArea(page, "inline", [0.9, 0.1], false);
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(page.locator("#inline-saturation")).toHaveValue("90");
  await dragArea(page, "inline", [0.2, 0.1]);
  await expect(page.locator("#inline-saturation")).toHaveValue("20");
  const field = page.getByRole("textbox", { name: "Colour as text" });
  await field.fill("#12");
  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(field).toHaveValue("#12");
});

test("a refused colour goes back, and the server's own has no echo", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("color_picker", "server_value");
  await expect(page.locator("#brand-colour-saturation")).toHaveValue("79");
  // Nearly white: refused.
  await dragArea(page, "brand-colour", [0.02, 0.02]);
  await page.waitForTimeout(300);
  await expect(kept(page)).not.toHaveText("#1e6b3a");
  await expect
    .poll(
      async () =>
        (await value(page, "brand-colour")) ===
        (await kept(page).textContent()),
    )
    .toBe(true);
  await expect(
    page.getByRole("textbox", { name: "Colour as text" }),
  ).toHaveValue((await kept(page).textContent())!);
  await page.waitForTimeout(300);
  const before = await pushCount(page);
  await page.getByRole("button", { name: "Set green" }).click();
  await expect.poll(() => value(page, "brand-colour")).toBe("#1e6b3a");
  await expect(
    page.getByRole("textbox", { name: "Colour as text" }),
  ).toHaveValue("#1e6b3a");
  await page.waitForTimeout(300);
  expect(await pushCount(page)).toBe(before + 1);
});

test("in a form: empty, invalid, saved, and kept through a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("color_picker", "form");
  const trigger = page.getByRole("button", { name: /^Colour of the shop/ });
  await expect(trigger).toHaveAccessibleName(
    "Colour of the shop Choose a colour",
  );
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByRole("alert")).toHaveText("can't be blank");
  await trigger.click();
  const field = page.getByRole("textbox", { name: "Colour as text" });
  await field.fill("#1d5c8a");
  await expect(page.getByRole("alert")).toHaveCount(0);
  await page.keyboard.press("Escape");
  await reconnect(page);
  expect(await value(page, "shop_colour")).toBe("#1d5c8a");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#example-saved")).toHaveText("Saved: #1d5c8a");
});

test("a phone has room for the panel", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 700 });
  await gotoExample("color_picker", "formats");
  expect(
    await page.evaluate(() => document.documentElement.scrollWidth),
  ).toBeLessThanOrEqual(390);
});
