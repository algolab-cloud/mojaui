// Input, in the browser: the three looks and heights, the inset focus ring, the
// invalid state, and axe in both themes. Class A: no keys of its own. Its wiring
// with a label and an error is in field.spec.ts.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["looks", "invalid", "basic", "file"] as const;

for (const example of EXAMPLES) {
  test(`input/${example} passes axe in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("input", example, { theme });
      await expect(page.locator("#example-root input").first()).toBeVisible();
      await axeCheck(page);
    });
  });
}

test("the looks share one height, and the sizes have their own", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("input", "looks");
  for (const [id, height] of [
    ["outline", 36],
    ["filled", 36],
    ["underline", 36],
    ["small", 32],
    ["large", 40],
  ] as const) {
    const box = (await page.locator(`#example-${id}`).boundingBox())!;
    expect(box.height, id).toBe(height);
  }
});

test("filled has a ground and no line, underline only the line below", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("input", "looks");
  const look = (id: string) =>
    page.locator(`#example-${id}`).evaluate((el) => {
      const style = getComputedStyle(el);
      return {
        ground: style.backgroundColor,
        line: style.borderBottomColor,
        top: style.borderTopWidth,
        bottom: style.borderBottomWidth,
      };
    });
  const clear = "rgba(0, 0, 0, 0)";
  const [outline, filled, underline] = [
    await look("outline"),
    await look("filled"),
    await look("underline"),
  ];
  expect(outline.ground).toBe(clear);
  expect(filled.ground).not.toBe(clear);
  expect(filled.line).toBe(clear);
  expect(underline.ground).toBe(clear);
  expect(underline.top).toBe("0px");
  expect(underline.bottom).toBe("1px");
  expect(underline.line).not.toBe(outline.line);
});

test("every look shows the inset focus ring", async ({ page, gotoExample }) => {
  await gotoExample("input", "looks");
  for (const id of ["outline", "filled", "underline"]) {
    const input = page.locator(`#example-${id}`);
    await expect(input).not.toHaveCSS("box-shadow", /1\.5px inset/);
    await input.focus();
    await expect(input).toHaveCSS("box-shadow", /1\.5px inset/);
  }
});

test("an invalid input takes the danger colour and is described by its error", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("input", "invalid");
  const input = page.locator('#example-root input[aria-invalid="true"]');
  await expect(input).toHaveAccessibleDescription(/name@example\.com/);
  // The error text beside it has the same colour token.
  const danger = await page
    .getByRole("alert")
    .evaluate((el) => getComputedStyle(el).color);
  await expect(input).toHaveCSS("border-bottom-color", danger);
});
