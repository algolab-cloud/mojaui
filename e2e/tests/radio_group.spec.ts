// Radio group (M2-01), in the browser: native radios that share a name, so the
// arrow keys move and choose with no script, Tab enters at the chosen radio,
// disabled radios are skipped, the dot shows, shadcn's 16 px round radio, and
// every example passes axe in both themes.
import { test, expect } from "../fixtures/moja";

// Safari (and Playwright's WebKit on a Mac) moves focus to checkboxes, radios,
// buttons and the like with Option+Tab, because "Press Tab to highlight each
// item" is off by default. Elsewhere it is plain Tab.
const macWebkit = () =>
  test.info().project.name === "webkit" && process.platform === "darwin";
const tab = (shift = false) =>
  `${macWebkit() ? "Alt+" : ""}${shift ? "Shift+" : ""}Tab`;

const EXAMPLES = ["basic", "disabled", "with_field", "horizontal"] as const;

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`radio_group/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("radio_group", example, { theme });
        await expect(page.getByRole("radio").first()).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("keyboard (APG radio group)", () => {
  test("is a radiogroup, named, with the radios named by their labels", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const group = page.getByRole("radiogroup", { name: "Density" });
    await expect(group).toBeVisible();
    await expect(group.getByRole("radio")).toHaveCount(3);
    await expect(
      group.getByRole("radio", { name: "Comfortable" }),
    ).toBeChecked();
  });

  test("Tab enters the group at the chosen radio", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    await page.keyboard.press(tab());
    await expect(
      page.getByRole("radio", { name: "Comfortable" }),
    ).toBeFocused();
  });

  test("ArrowDown and ArrowRight move to the next radio and choose it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const radio = (name: string) => page.getByRole("radio", { name });
    await radio("Default").focus();
    await page.keyboard.press("ArrowDown");
    await expect(radio("Comfortable")).toBeFocused();
    await expect(radio("Comfortable")).toBeChecked();
    await page.keyboard.press("ArrowRight");
    await expect(radio("Compact")).toBeFocused();
    await expect(radio("Compact")).toBeChecked();
    await expect(radio("Comfortable")).not.toBeChecked();
  });

  test("ArrowUp and ArrowLeft move to the previous radio and choose it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const radio = (name: string) => page.getByRole("radio", { name });
    await radio("Compact").focus();
    await page.keyboard.press("ArrowUp");
    await expect(radio("Comfortable")).toBeFocused();
    await expect(radio("Comfortable")).toBeChecked();
    await page.keyboard.press("ArrowLeft");
    await expect(radio("Default")).toBeFocused();
    await expect(radio("Default")).toBeChecked();
  });

  test("a horizontal group moves the same way", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "horizontal");
    const radio = (name: string) => page.getByRole("radio", { name });
    await radio("Medium").focus();
    await page.keyboard.press("ArrowRight");
    await expect(radio("Large")).toBeChecked();
  });

  test("arrow keys never choose a disabled radio", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "disabled");
    const plan = page.getByRole("radiogroup", { name: "Plan", exact: true });
    const team = plan.getByRole("radio", { name: "Team, not available yet" });
    await expect(team).toBeDisabled();
    await plan.getByRole("radio", { name: "Pro" }).focus();
    await page.keyboard.press("ArrowDown");
    // Team follows Pro and is disabled: it is skipped (the browser may wrap to
    // Free or stay on Pro), and it is never the chosen one.
    await expect(team).not.toBeChecked();
    await expect(team).not.toBeFocused();
    await expect(plan.getByRole("radio", { checked: true })).toHaveCount(1);
  });

  test("a disabled group cannot be changed", async ({ page, gotoExample }) => {
    await gotoExample("radio_group", "disabled");
    const pro = page.locator("#example-all-pro");
    await expect(pro).toBeDisabled();
    await pro.click({ force: true });
    await expect(page.locator("#example-all-free")).toBeChecked();
  });

  test("Tab leaves the group, and Shift+Tab comes back to the chosen radio", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const radio = (name: string) => page.getByRole("radio", { name });
    await radio("Default").focus();
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press(tab());
    await expect(radio("Comfortable")).not.toBeFocused();
    await page.keyboard.press(tab(true));
    await expect(radio("Comfortable")).toBeFocused();
  });

  test("the focused radio draws the 2 px outline", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    await page.keyboard.press(tab());
    const style = await page
      .getByRole("radio", { name: "Comfortable" })
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return { width: s.outlineWidth, style: s.outlineStyle };
      });
    expect(style).toEqual({ width: "2px", style: "solid" });
  });

  test("clicking a label chooses its radio", async ({ page, gotoExample }) => {
    await gotoExample("radio_group", "basic");
    await page.getByText("Compact", { exact: true }).click();
    await expect(page.getByRole("radio", { name: "Compact" })).toBeChecked();
  });
});

test.describe("shadcn's radio", () => {
  test("is 16 px square and round, bordered, with the dot only when chosen", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const style = await page
      .locator("#example-density-default")
      .evaluate((el) => {
        const s = getComputedStyle(el);
        return {
          width: s.width,
          height: s.height,
          radius:
            parseFloat(s.borderTopLeftRadius) >= 8
              ? "round"
              : s.borderTopLeftRadius,
          border: s.borderTopWidth,
          appearance: s.appearance,
        };
      });
    expect(style).toEqual({
      width: "16px",
      height: "16px",
      radius: "round",
      border: "1px",
      appearance: "none",
    });
    await expect(
      page.locator("#example-density-comfortable ~ svg"),
    ).toBeVisible();
    await expect(page.locator("#example-density-default ~ svg")).toBeHidden();
  });

  test("the dot is 8 px and centred in the radio", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const radio = (await page
      .locator("#example-density-comfortable")
      .boundingBox())!;
    const dot = (await page
      .locator("#example-density-comfortable ~ svg")
      .boundingBox())!;
    expect(dot.width).toBeCloseTo(8, 0);
    expect(dot.x + dot.width / 2).toBeCloseTo(radio.x + radio.width / 2, 0);
    expect(dot.y + dot.height / 2).toBeCloseTo(radio.y + radio.height / 2, 0);
  });

  test("a horizontal group lays its radios in a row", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "horizontal");
    const a = (await page.locator("#example-size-s").boundingBox())!;
    const b = (await page.locator("#example-size-m").boundingBox())!;
    expect(Math.abs(a.y - b.y)).toBeLessThan(2);
    expect(b.x).toBeGreaterThan(a.x);
  });
});

test.describe("forms", () => {
  test("the group sends the chosen value under its name", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "basic");
    const sent = () =>
      page.evaluate(() => {
        const form = document.createElement("form");
        for (const input of document.querySelectorAll<HTMLInputElement>(
          "#example input",
        )) {
          const copy = input.cloneNode() as HTMLInputElement;
          copy.checked = input.checked;
          form.appendChild(copy);
        }
        return [...new FormData(form).entries()];
      });
    expect(await sent()).toEqual([["density", "comfortable"]]);
    await page.getByRole("radio", { name: "Compact" }).check();
    expect(await sent()).toEqual([["density", "compact"]]);
  });
});

test.describe("in a field", () => {
  test("the group is named by the field's label, and the error is announced", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("radio_group", "with_field");
    const group = page.getByRole("radiogroup", { name: "Plan" });
    await expect(group).toHaveAttribute("aria-invalid", "true");
    await expect(group).toHaveAccessibleDescription(
      "Choose a plan to continue.",
    );
    await expect(page.locator("#example-plan-free")).toHaveAttribute(
      "aria-invalid",
      "true",
    );
    const sized = page.getByRole("radiogroup", { name: "Size" });
    await expect(sized).toHaveAccessibleDescription("You can change it later.");
    await expect(sized).not.toHaveAttribute("aria-invalid", "true");
  });
});

test("radio_group/cards passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("radio_group", "cards", { theme });
    await axeCheck(page);
  });
});

test("the whole card chooses, and its text names and describes the radio", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("radio_group", "cards");
  const email = page.getByRole("radio", { name: "Email", exact: true });
  await expect(email).toHaveAccessibleDescription("With the receipt attached.");
  await page.getByText("With the receipt attached.").click();
  await expect(email).toBeChecked();
  await email.press("ArrowLeft");
  await expect(
    page.getByRole("radio", { name: "Phone", exact: true }),
  ).toBeChecked();
});

test("cards side by side have the same height and top", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("radio_group", "cards");
  const cards = page.locator('[data-slot="radio-group-card"]');
  const [a, b] = [
    (await cards.nth(0).boundingBox())!,
    (await cards.nth(1).boundingBox())!,
  ];
  expect(Math.abs(a.y - b.y)).toBeLessThan(1);
  expect(Math.abs(a.height - b.height)).toBeLessThan(1);
});
