// Rating, class B: native radios drawn as stars. The radio group keys, clear,
// the form, a server-set value, patches, a reconnect, the half star, and axe in
// both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = [
  "basic",
  "readonly",
  "form",
  "submit",
  "server_value",
] as const;

const star = (page: Page, id: string, n: number) =>
  page.locator(`#${id}-${n}`);
const pick = (page: Page, id: string, n: number) =>
  page.locator(`label:has(> #${id}-${n})`);
const filled = (page: Page, id: string) =>
  page
    .locator(`#${id} label:has(input[data-star]) svg`)
    .evaluateAll(
      (stars) => stars.filter((s) => getComputedStyle(s).fill !== "none").length,
    );

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`rating/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("rating", example, { theme });
        await expect(
          page.locator('#example [data-slot="rating"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("giving a rating", () => {
  test("a press fills that star and the ones before it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("rating", "basic");
    expect(await filled(page, "example-room")).toBe(0);
    await pick(page, "example-room", 4).click();
    await expect(star(page, "example-room", 4)).toBeChecked();
    expect(await filled(page, "example-room")).toBe(4);
    expect(await filled(page, "example-food")).toBe(3);
  });

  test("the arrow keys choose", async ({ page, gotoExample }) => {
    await gotoExample("rating", "basic");
    await star(page, "example-food", 3).focus();
    await page.keyboard.press("ArrowRight");
    await expect(star(page, "example-food", 4)).toBeChecked();
    await expect(star(page, "example-food", 4)).toBeFocused();
    await page.keyboard.press("ArrowLeft");
    await page.keyboard.press("ArrowLeft");
    await expect(star(page, "example-food", 2)).toBeChecked();
    expect(await filled(page, "example-food")).toBe(2);
  });

  test("the cross takes it back, and shows only when there is something", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("rating", "basic");
    const clear = page.locator("label:has(> #example-food-clear)");
    await expect(clear).toBeVisible();
    await clear.click();
    expect(await filled(page, "example-food")).toBe(0);
    await expect(clear).toBeHidden();
  });

  test("disabled stars cannot be chosen", async ({ page, gotoExample }) => {
    await gotoExample("rating", "basic");
    await expect(star(page, "example-off", 1)).toBeDisabled();
    await pick(page, "example-off", 5).click({ force: true });
    await expect(star(page, "example-off", 2)).toBeChecked();
  });

  test("the stars are named, in Kiswahili too", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("rating", "basic", { locale: "sw" });
    await expect(star(page, "example-room", 2)).toHaveAccessibleName("Nyota 2");
    await expect(page.locator("#example-room")).toHaveAccessibleName("Chumba");
  });
});

test.describe("showing a rating", () => {
  test("a half star is half a star wide", async ({ page, gotoExample }) => {
    await gotoExample("rating", "readonly");
    const first = page.getByRole("img", { name: "The room: 4.5 out of 5" });
    await expect(first).toBeVisible();
    const half = first.locator('[data-fill="half"]');
    const whole = (await half.boundingBox())!;
    const part = (await half.locator("span").boundingBox())!;
    expect(Math.round(part.width * 2)).toBe(Math.round(whole.width));
    await expect(
      page.getByRole("img", { name: "Parking: No rating" }),
    ).toBeVisible();
  });
});

test.describe("the form and the server", () => {
  test("an error when it is taken back, and a submit sends the number", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("rating", "form");
    await page.getByRole("button", { name: "Send" }).click();
    await expect(page.locator("#visit_score-error")).toBeVisible();
    await expect(page.locator("#visit_score")).toHaveAttribute(
      "aria-invalid",
      "true",
    );
    await pick(page, "visit_score", 5).click();
    await expect(page.locator("#visit_score-error")).toHaveCount(0);
    await page.getByRole("button", { name: "Send" }).click();
    await expect(page.locator("#example-sent")).toContainText("5");
  });

  test("a value the server sets fills the stars and sends nothing back", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("rating", "server_value");
    await page.locator("#example-set").click();
    await expect(star(page, "example-score", 4)).toBeChecked();
    const pushes = await pushCount(page);
    await page.waitForTimeout(300);
    expect(await pushCount(page)).toBe(pushes);
    await expect(page.locator("#example-changes")).toHaveText("0");
    await page.locator("#example-clear").click();
    await expect(star(page, "example-score", 4)).not.toBeChecked();
    expect(await filled(page, "example-score")).toBe(0);
  });

  test("without phx-change a chosen star stays across patches, and is sent", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("rating", "submit");
    await pick(page, "example-score", 4).click();
    // LiveView leaves a focused field alone, so the focus goes elsewhere.
    await star(page, "example-score", 4).blur();
    await serverTickWhileOpen(page);
    await expect(star(page, "example-score", 4)).toBeChecked();
    expect(await filled(page, "example-score")).toBe(4);
    await reconnect(page);
    await expect(star(page, "example-score", 4)).toBeChecked();
    await page.getByRole("button", { name: "Send" }).click();
    await expect(page.locator("#example-sent")).toContainText("4");
    // Taken back, it stays empty.
    await page.locator("label:has(> #example-score-clear)").click();
    await page.locator("#example-score-clear").blur();
    await serverTickWhileOpen(page);
    expect(await filled(page, "example-score")).toBe(0);
  });

  test("a chosen star stays across patches and a reconnect", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("rating", "server_value");
    await pick(page, "example-score", 2).click();
    await expect(page.locator("#example-value")).toHaveText("2");
    await serverTickWhileOpen(page);
    await expect(star(page, "example-score", 2)).toBeChecked();
    await reconnect(page);
    await expect(star(page, "example-score", 2)).toBeChecked();
  });
});
