
// The choice between LiveView and Go on the pages of the components.
import { expect, test, waitConnected } from "../fixtures/moja";

test("a page shows the code and the reference of the chosen edition, and keeps the choice @docs", async ({
  page,
}) => {
  await page.goto("/components/slider?locale=en");
  const choice = page.getByRole("group", { name: "Code for" });
  const live = choice.getByRole("button", { name: "LiveView" });
  const go = choice.getByRole("button", { name: "Go" });
  await expect(live).toHaveAttribute("aria-pressed", "true");
  await expect(page.locator("#install-tabs")).toBeVisible();
  await expect(page.locator("#go-Slider")).toBeHidden();
  await expect(page.locator("#install-go")).toBeHidden();

  await waitConnected(page);
  await go.focus();
  await page.keyboard.press("Enter");
  await expect(go).toHaveAttribute("aria-pressed", "true");
  await expect(live).toHaveAttribute("aria-pressed", "false");
  await expect(go).toBeFocused();
  await expect(page.locator("#install-go-command")).toContainText("go get");
  await expect(page.locator("#install-tabs")).toBeHidden();
  await expect(page.locator("#api-slider")).toBeHidden();
  await expect(page.locator("#go-Slider tr[data-field=MinDistance]")).toContainText("float64");
  await expect(page.locator("#usage")).toBeHidden();
  await expect(page.locator("#accessibility")).toBeVisible();

  // One button for each example, and it opens the code in Go.
  await page.getByRole("button", { name: "View code: Slider", exact: true }).click();
  await expect(page.locator("#go-basic-source")).toContainText("@ui.Slider(ui.SliderProps{");
  await expect(go).toHaveAttribute("aria-pressed", "true");

  // On another page, and after a reload.
  await page.goto("/components/dialog?locale=en");
  await waitConnected(page);
  await expect(page.locator("#go-DialogContent")).toBeVisible();
  await expect(page.getByRole("button", { name: "Go", exact: true })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await page.getByRole("button", { name: "LiveView", exact: true }).click();
  await expect(page.locator("#go-DialogContent")).toBeHidden();
  await expect(page.locator("#api-dialog_content")).toBeVisible();
});

test("'On this page' follows the edition that shows @docs", async ({ page }) => {
  await page.setViewportSize({ width: 1400, height: 900 });
  await page.goto("/components/slider?locale=en");
  await waitConnected(page);
  await page.getByRole("button", { name: "Go", exact: true }).click();
  const toc = page.locator("#toc");
  await expect(toc.getByRole("link", { name: "Installation" })).toBeVisible();
  await expect(toc.locator('a[href="#api-slider"]')).toBeHidden();
  await toc.locator('a[href="#go-Slider"]').click();
  await expect(page.locator("#go-Slider")).toBeInViewport();
  await expect(toc.locator("[aria-current]")).toHaveAttribute("href", "#go-Slider");
});
