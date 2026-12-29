// Tree (class C, strategy attrs): APG "Tree View" keys and typeahead, the
// server's value and open state with no echo, choices across server ticks and
// a reconnect, checkboxes with their parents in a form, children loaded from
// the server, links, right-to-left, Kiswahili and axe.
import AxeBuilder from "@axe-core/playwright";
import { test, expect, type Page } from "../fixtures/moja";

const item = (page: Page, tree: string, value: string) =>
  page.locator(`#${tree}-tree ui-tree-item[value="${value}"]`);
const row = (page: Page, tree: string, value: string) =>
  item(page, tree, value).locator(":scope > ui-tree-item-label");

async function ready(page: Page, tree: string) {
  await expect(page.locator(`#${tree}-tree`)).toHaveAttribute("role", "tree");
}

test("arrows, Home, End, typing and Enter", async ({ page, gotoExample }) => {
  await gotoExample("tree", "basic");
  await ready(page, "tree-basic");
  const at = (value: string) => item(page, "tree-basic", value);
  await expect(at("office")).toHaveAttribute("aria-expanded", "false");
  await expect(at("letters")).toBeHidden();
  await at("office").focus();

  await page.keyboard.press("ArrowRight");
  await expect(at("office")).toHaveAttribute("aria-expanded", "true");
  await expect(at("letters")).toBeVisible();
  await page.keyboard.press("ArrowRight");
  await expect(at("letters")).toBeFocused();
  await expect(at("letters")).toHaveAttribute("aria-selected", "true");

  await page.keyboard.press("ArrowDown");
  await expect(at("invoices")).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page.locator("#tree-basic-value")).toHaveText("Invoices");
  await expect(at("invoices")).toHaveAttribute("aria-selected", "true");

  await page.keyboard.press("ArrowLeft");
  await expect(at("office")).toBeFocused();
  await page.keyboard.press("End");
  await expect(at("archive")).toBeFocused();
  await page.keyboard.press("Home");
  await expect(at("office")).toBeFocused();
  await page.keyboard.type("fie");
  await expect(at("field")).toBeFocused();
});

test("the server sets the value with no echo; open branches and the choice stay", async ({
  page,
  gotoExample,
  pushCount,
  serverTickWhileOpen,
  reconnect,
}) => {
  await gotoExample("tree", "basic");
  await ready(page, "tree-basic");
  await row(page, "tree-basic", "office").click();
  await expect(item(page, "tree-basic", "letters")).toBeVisible();
  await row(page, "tree-basic", "invoices").click();
  await expect(page.locator("#tree-basic-value")).toHaveText("Invoices");

  await serverTickWhileOpen(page, { ticks: 2 });
  await expect(item(page, "tree-basic", "invoices")).toBeVisible();
  await expect(item(page, "tree-basic", "invoices")).toHaveAttribute(
    "aria-selected",
    "true",
  );

  const before = await pushCount(page);
  await page.locator("#tree-basic-reset").click();
  await expect(item(page, "tree-basic", "letters")).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await page.waitForTimeout(300);
  expect((await pushCount(page)) - before).toBe(1);

  await reconnect(page);
  await serverTickWhileOpen(page, { ticks: 1 });
  await expect(item(page, "tree-basic", "letters")).toBeVisible();
  await row(page, "tree-basic", "invoices").click();
  await expect(page.locator("#tree-basic-value")).toHaveText("Invoices");
});

test("the server keeps the open branches, and opens them itself", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("tree", "basic");
  await ready(page, "tree-basic");
  await row(page, "tree-basic", "office").click();
  await expect(page.getByText("Open folders: 1")).toBeVisible();

  await page.locator("#tree-basic-all").click();
  await expect(item(page, "tree-basic", "leave")).toBeVisible();
  await expect(item(page, "tree-basic", "visits")).toBeVisible();
  await serverTickWhileOpen(page, { ticks: 1 });
  await expect(item(page, "tree-basic", "staff")).toHaveAttribute(
    "aria-expanded",
    "true",
  );

  // Open branches: everything but axe's experimental name rule, which reads a
  // branch's whole subtree as its visible label (APG names it by its own row).
  const results = await new AxeBuilder({ page })
    .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"])
    .disableRules(["label-content-name-mismatch"])
    .analyze();
  expect(
    results.violations.filter(
      (v) => v.impact === "serious" || v.impact === "critical",
    ),
  ).toEqual([]);
});

// Where the chevron really points: its own `rotate` and `scale` applied to
// "right". CSS scales first, then rotates.
const chevron = (page: Page, tree: string, value: string) =>
  item(page, tree, value)
    .locator(":scope > ui-tree-item-label ui-tree-item-indicator svg")
    .first()
    .evaluate((el) => {
      const s = getComputedStyle(el);
      const flip = s.scale === "none" ? 1 : parseFloat(s.scale);
      const turn =
        s.rotate === "none" ? 0 : (parseFloat(s.rotate) * Math.PI) / 180;
      const x = Math.round(flip * Math.cos(turn));
      const y = Math.round(flip * Math.sin(turn));
      return y === 1 ? "down" : y === -1 ? "up" : x === 1 ? "right" : "left";
    });

for (const dir of ["ltr", "rtl"] as const) {
  test(`the chevron turns down when open, ${dir}`, async ({
    page,
    gotoPage,
    serverTickWhileOpen,
  }) => {
    const closed = dir === "ltr" ? "right" : "left";
    await gotoPage("/examples/tree/basic?open=office");
    await ready(page, "tree-basic");
    await page.evaluate((d) => (document.documentElement.dir = d), dir);
    // The turn and the mirroring are both animated: measure when they are over.
    await page.waitForTimeout(400);
    const at = (value: string) => () => chevron(page, "tree-basic", value);

    // Open from the first render.
    await expect.poll(at("office")).toBe("down");
    await expect.poll(at("field")).toBe(closed);
    // Opened by a click.
    await row(page, "tree-basic", "field").click();
    await expect.poll(at("field")).toBe("down");
    // Closed again.
    await row(page, "tree-basic", "field").click();
    await expect.poll(at("field")).toBe(closed);
    // After a patch from the server.
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect.poll(at("office")).toBe("down");
    await expect.poll(at("field")).toBe(closed);
    await page.locator("#tree-basic-all").click();
    await expect.poll(at("field")).toBe("down");
    await expect.poll(at("staff")).toBe("down");
  });
}

test("checkboxes: parent state, the form's values and the server's", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("tree", "multiple");
  await ready(page, "tree-areas");
  const at = (value: string) => item(page, "tree-areas", value);
  const inputs = () =>
    page
      .locator('#tree-form input[name="role[areas][]"]')
      .evaluateAll((els) => els.map((el) => (el as HTMLInputElement).value));

  await expect(page.locator("#tree-saved")).toHaveCount(0);
  await expect(page.getByText("Saved:")).toHaveCount(0);
  await expect(at("records")).toHaveAttribute("aria-checked", "mixed");
  await at("records").focus();
  await page.keyboard.press("Space");
  await expect(at("records")).toHaveAttribute("aria-checked", "true");
  await expect.poll(inputs).toEqual(["read", "write"]);

  await page.keyboard.press("Space");
  await expect.poll(inputs).toEqual([""]);
  await expect(
    page.getByText("Choose at least one", { exact: false }),
  ).toBeVisible();
  await expect(page.locator("#tree-areas-tree")).toHaveAttribute(
    "aria-invalid",
    "true",
  );

  await page.keyboard.press("Space");
  await page.keyboard.press("End");
  await page.keyboard.press("Space");
  await expect.poll(inputs).toEqual(["read", "write", "money"]);
  await expect(page.locator("#tree-areas-tree")).not.toHaveAttribute(
    "aria-invalid",
    "true",
  );
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#tree-saved")).toHaveText(
    "Read, Change, Payments",
  );

  await reconnect(page);
  await expect(at("money")).toHaveAttribute("aria-checked", "true");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.locator("#tree-saved")).toHaveText(
    "Read, Change, Payments",
  );
});

test("the server checks everything", async ({ page, gotoExample }) => {
  await gotoExample("tree", "multiple");
  await ready(page, "tree-areas");
  await page.locator("#tree-all").click();
  await expect(item(page, "tree-areas", "money")).toHaveAttribute(
    "aria-checked",
    "true",
  );
  await expect(item(page, "tree-areas", "records")).toHaveAttribute(
    "aria-checked",
    "true",
  );
  await expect(
    page.locator('#tree-form input[type="hidden"][name="role[areas][]"]'),
  ).toHaveCount(3);
});

test("children come from the server, and a failure can be tried again", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("tree", "lazy");
  await ready(page, "tree-lazy");
  const at = (value: string) => item(page, "tree-lazy", value);

  await at("north").focus();
  await page.keyboard.press("ArrowRight");
  await expect(at("north-2")).toBeVisible();
  await expect(at("north")).toHaveAttribute("aria-expanded", "true");
  await page.keyboard.press("ArrowRight");
  await expect(at("north-1")).toBeFocused();

  await at("north-1").press("End");
  await expect(at("west")).toBeFocused();
  await page.keyboard.press("ArrowRight");
  await expect(at("west")).toHaveAttribute("data-failed", "");
  await expect(at("west")).toHaveAttribute("aria-expanded", "false");
  await page.keyboard.press("ArrowRight");
  await expect(at("west-3")).toBeVisible();

  // The server forgets what was loaded: the branch closes and loads again.
  await reconnect(page);
  await expect(at("north")).toHaveAttribute("aria-expanded", "false");
  await row(page, "tree-lazy", "north").click();
  await expect(at("north-1")).toBeVisible();
});

test("links: the current page is marked and Enter follows", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("tree", "links");
  await ready(page, "tree-links");
  const at = (value: string) => item(page, "tree-links", value);
  await expect(
    page.locator("#tree-links-tree [aria-current=page]"),
  ).toContainText("Settings");
  await at("people").focus();
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("ArrowRight");
  await expect(at("members")).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(at("guests")).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page.locator("#tree-links-page")).toHaveText(
    "Open page: Guests",
  );
  await expect(
    page.locator("#tree-links-tree [aria-current=page]"),
  ).toContainText("Guests");
});

test("disabled, invalid and empty", async ({ page, gotoExample }) => {
  await gotoExample("tree", "states");
  await ready(page, "tree-disabled");
  await expect(item(page, "tree-states", "yearly")).toHaveAttribute(
    "aria-disabled",
    "true",
  );
  await expect(item(page, "tree-disabled", "monthly")).toHaveAttribute(
    "aria-disabled",
    "true",
  );
  await expect(page.locator("#tree-invalid-tree")).toHaveAttribute(
    "aria-invalid",
    "true",
  );
  await expect(page.locator("#tree-invalid-tree")).toHaveAttribute(
    "aria-describedby",
    "tree-invalid-error",
  );
  await expect(page.getByText("Nothing here.")).toBeVisible();
});

test("right-to-left swaps the side arrows", async ({ page, gotoExample }) => {
  await gotoExample("tree", "basic");
  await ready(page, "tree-basic");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await item(page, "tree-basic", "office").focus();
  await page.keyboard.press("ArrowLeft");
  await expect(item(page, "tree-basic", "office")).toHaveAttribute(
    "aria-expanded",
    "true",
  );
});

test("rows are 40 px on a phone", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("tree", "basic");
  await ready(page, "tree-basic");
  expect((await row(page, "tree-basic", "office").boundingBox())!.height).toBe(
    40,
  );
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("tree", "basic", { locale: "sw" });
  await expect(page.getByRole("tree", { name: "Folda" })).toBeVisible();
});

for (const example of [
  "basic",
  "multiple",
  "lazy",
  "links",
  "states",
  "looks",
]) {
  for (const theme of ["light", "dark"] as const) {
    test(`axe: ${example}, ${theme}`, async ({
      page,
      gotoExample,
      axeCheck,
    }) => {
      await gotoExample("tree", example, { theme });
      await ready(
        page,
        example === "multiple" ? "tree-areas" : `tree-${example}`,
      );
      if (example !== "looks") return void (await axeCheck(page));
      // An open branch from the start: axe reads its whole subtree as its visible label,
      // as above. Its name is its own row, which is what that rule is there for.
      const office = item(page, "tree-looks", "office");
      await expect(office).toHaveAttribute("aria-expanded", "true");
      await expect(office).toHaveAccessibleName("Office");
      await axeCheck(page, { without: ["label-content-name-mismatch"] });
    });
  }
}

test("a guide stands under the middle of the arrow of its branch", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("tree", "looks");
  await ready(page, "tree-looks");
  const office = item(page, "tree-looks", "office");
  await expect(item(page, "tree-looks", "letters")).toBeVisible();
  const arrow = (await office
    .locator("ui-tree-item-indicator")
    .first()
    .boundingBox())!;
  const group = (await office.locator(":scope > ui-tree-group").boundingBox())!;
  expect(Math.abs(group.x + 0.5 - (arrow.x + arrow.width / 2))).toBeLessThan(
    1.5,
  );
  expect(
    (await row(page, "tree-looks", "letters").boundingBox())!.height,
  ).toBeCloseTo(28, 0);
});
