// The fresh-install check's browser test (plan 8.4). scripts/install-check.sh
// runs it against the slice app it builds in a temporary directory, with its
// own Playwright config (INSTALL_BASE_URL), never against the docs app.
//
// The page is scripts/install-fixture/slice_live.ex: the six slice components
// as a host uses them after `mix moja_ui.init` and `mix moja_ui.add`.
import type { Page } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";
import { test, expect, applyTheme, waitConnected } from "../fixtures/moja";

const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

async function open(page: Page, query = "") {
  await page.goto(`/slice${query}`);
  await waitConnected(page);
}

test("the page loads and the LiveView connects", async ({ page }) => {
  await open(page);
  await expect(
    page.getByRole("heading", { level: 1, name: "mojaui slice" }),
  ).toBeVisible();
  // One copy of each widget's custom elements is defined by the host bundle.
  for (const tag of ["ui-select", "ui-menu", "ui-dialog", "ui-tooltip"]) {
    expect(
      await page.evaluate((t) => !!customElements.get(t), tag),
      `${tag} is defined`,
    ).toBe(true);
  }
});

test("the select opens and a choice submits with the form", async ({
  page,
}) => {
  await open(page);
  await page.getByLabel("Name").fill("Ada");
  const trigger = page.locator("#profile-fruit-trigger");
  await trigger.click();
  const list = page.locator("#profile-fruit-content");
  await expect(list).toBeVisible();
  await list.getByRole("option", { name: "Mango", exact: true }).click();
  await expect(list).toBeHidden();
  await expect(trigger).toContainText("Mango");

  await page.locator("#profile-save").click();
  await expect(page.locator("#profile-saved")).toHaveText("Ada / mango");
});

test("a menu item reaches the server", async ({ page }) => {
  await open(page);
  await page.locator("#slice-menu-button").click();
  const item = page.getByRole("menuitem", { name: "Billing" });
  await expect(item).toBeVisible();
  await item.click();
  await expect(page.locator("#menu-chosen")).toHaveText("billing");
  await expect(page.locator("#menu-chosen")).toHaveAttribute("data-count", "1");
});

test("the dialog opens, traps focus, and its form reaches the server", async ({
  page,
}) => {
  await open(page);
  const trigger = page.getByRole("button", { name: "Invite a member" });
  const content = page.locator("#invite-content");

  await trigger.focus();
  await page.keyboard.press("Enter");
  await expect(content).toBeVisible();
  await expect(
    page.getByRole("dialog", { name: "Invite a member" }),
  ).toBeVisible();
  await expect(page.locator("#dialog-state")).toHaveText("open");

  const inside = () =>
    page.evaluate(() =>
      document
        .getElementById("invite-content")!
        .contains(document.activeElement),
    );
  expect(await inside()).toBe(true);
  for (let i = 0; i < 6; i++) {
    await page.keyboard.press("Tab");
    expect(await inside(), `focus inside after Tab ${i + 1}`).toBe(true);
  }
  for (let i = 0; i < 3; i++) {
    await page.keyboard.press("Shift+Tab");
    expect(await inside(), `focus inside after Shift+Tab ${i + 1}`).toBe(true);
  }

  await page.keyboard.press("Escape");
  await expect(content).toBeHidden();
  await expect(trigger).toBeFocused();
  await expect(page.locator("#dialog-state")).toHaveText("closed");

  // The dialog's form.
  await trigger.click();
  await expect(content).toBeVisible();
  await content.getByLabel("Email").fill("ada@example.com");
  await content.getByRole("button", { name: "Send invite" }).click();
  await expect(page.locator("#invited")).toHaveText("ada@example.com");
  await expect(content).toBeHidden();
});

test("the tooltip shows on keyboard focus", async ({ page, browserName }) => {
  await open(page);
  const button = page.getByRole("button", { name: "Hover or focus" });
  const bubble = page.locator("ui-tooltip-content");
  await expect(bubble).toBeHidden();

  // The control before it, then the keyboard, so the focus is :focus-visible.
  await page.getByRole("button", { name: "Invite a member" }).focus();
  await page.keyboard.press(tabKey(browserName));
  await expect(button).toBeFocused();
  await expect(bubble).toBeVisible();
  await expect(bubble).toHaveText("Saved to your library");
  await expect(bubble).toHaveAttribute("role", "tooltip");
});

test("dark mode: the theme tokens and the dark: utilities both switch", async ({
  page,
}) => {
  await open(page);
  const input = page.getByLabel("Name");
  const look = () =>
    page.evaluate(() => {
      const body = getComputedStyle(document.body).backgroundColor;
      const card = getComputedStyle(
        document.querySelector("section")!,
      ).backgroundColor;
      const field = getComputedStyle(
        document.querySelector("#profile-form input[type=text]")!,
      ).backgroundColor;
      return { body, card, field };
    });

  await applyTheme(page, "light");
  const light = await look();
  await expect(input).toBeVisible();

  // The host's own switch (phx.new's theme toggle sets data-theme on <html>)
  // and mojaui's documented `.dark` class must each give the dark look.
  await page.evaluate(() => {
    document.documentElement.setAttribute("data-theme", "dark");
  });
  const viaDataTheme = await look();
  await page.evaluate(() => {
    document.documentElement.removeAttribute("data-theme");
    document.documentElement.classList.add("dark");
  });
  const viaClass = await look();

  for (const [how, dark] of [
    ["data-theme=dark", viaDataTheme],
    ["class=dark", viaClass],
  ] as const) {
    expect(dark.card, `${how}: the card token switches`).not.toBe(light.card);
    // shadcn's input has `dark:bg-input/30`: transparent in light, a tint in
    // dark. It only applies when the host's `dark` variant matches.
    expect(dark.field, `${how}: the dark: utility applies`).not.toBe(
      light.field,
    );
  }
});

// The same rules as the fixtures' axeCheck. phx.new's own navbar (a logo with
// no alt text, theme buttons with no names) is the generator's markup, not
// mojaui's, so it is left out; the rest of the page is checked.
async function axeOutsideNavbar(page: Page) {
  // Wait for running transitions (the dialog's 200 ms fade, the buttons'
  // colours after a theme switch): axe would measure colours half-way.
  await expect
    .poll(() =>
      page.evaluate(
        () =>
          document.getAnimations().filter((a) => a.playState === "running")
            .length,
      ),
    )
    .toBe(0);
  const results = await new AxeBuilder({ page })
    .withTags([
      "wcag2a",
      "wcag2aa",
      "wcag21a",
      "wcag21aa",
      "wcag22a",
      "wcag22aa",
    ])
    .exclude("header.navbar")
    .analyze();
  const blocking = results.violations
    .filter((v) => v.impact === "serious" || v.impact === "critical")
    .map(
      (v) =>
        `[${v.impact}] ${v.id}: ${v.nodes.map((n) => n.target.join(" ")).join(", ")}`,
    );
  expect(blocking, "axe: serious or critical findings").toEqual([]);
}

test("no serious or critical axe findings, light and dark, dialog open", async ({
  page,
}) => {
  await open(page);
  for (const theme of ["light", "dark"] as const) {
    await test.step(`theme: ${theme}`, async () => {
      await applyTheme(page, theme);
      await axeOutsideNavbar(page);
    });
  }
  await page.getByRole("button", { name: "Invite a member" }).click();
  await expect(page.locator("#invite-content")).toBeVisible();
  await axeOutsideNavbar(page);
});

test("Kiswahili: the dialog's close button reads Funga", async ({ page }) => {
  await open(page, "?locale=sw");
  await page.getByRole("button", { name: "Invite a member" }).click();
  const content = page.locator("#invite-content");
  await expect(content).toBeVisible();
  await expect(content.getByRole("button", { name: "Funga" })).toBeVisible();
});
