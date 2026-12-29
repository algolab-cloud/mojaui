// Questionnaire (class B): by keyboard alone, skip and back, the required
// error, focus on the new question, a reconnect in the middle, axe on every
// step in both themes, and the Kiswahili text.
import { test, expect } from "../fixtures/moja";

const item = (page, field: string) => page.locator(`#setup-questions-${field}`);
const next = (page) => page.locator("#setup-questions-next");

test("works by keyboard alone", async ({ page, gotoExample }) => {
  await gotoExample("questionnaire", "basic");
  const role = item(page, "role");
  await expect(role).toBeVisible();
  await expect(item(page, "tools")).toBeHidden();

  // Enter on a radio goes on; the arrows choose.
  await role.getByRole("radio").first().focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowDown");
  await expect(role.getByRole("radio", { name: "Engineering" })).toBeChecked();
  await page.keyboard.press("Enter");

  const tools = item(page, "tools");
  await expect(tools).toBeFocused();
  await expect(tools).toHaveAccessibleName("Which tools do you use today?");
  await expect(tools).toHaveAccessibleDescription(
    "Question 2 of 3 Choose as many as you like.",
  );
  await tools.getByRole("checkbox", { name: "Spreadsheets" }).focus();
  await page.keyboard.press("Space");
  await tools.getByRole("checkbox", { name: "Calendar" }).focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("Enter");

  await expect(item(page, "notes")).toBeFocused();
  await item(page, "notes").getByRole("textbox").focus();
  await page.keyboard.type("Nothing more");
  await next(page).focus();
  await page.keyboard.press("Enter");

  const done = page.locator("#setup-done");
  await expect(done).toContainText("Engineering");
  await expect(done).toContainText("Spreadsheets, Calendar");
  await expect(done).toContainText("Nothing more");
});

test("a required question keeps the step and shows its error", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("questionnaire", "basic");
  await next(page).click();
  await expect(item(page, "role").getByRole("alert")).toHaveText(
    "Choose an answer to continue.",
  );
  await expect(item(page, "role").getByRole("radio").first()).toHaveAttribute(
    "aria-invalid",
    "true",
  );
  await item(page, "role").getByRole("radio", { name: "Design" }).check();
  await expect(item(page, "role").getByRole("alert")).toHaveCount(0);
  await next(page).click();
  await expect(item(page, "tools")).toBeVisible();
});

test("Previous keeps the answers and Skip clears the one it skips", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("questionnaire", "basic");
  await item(page, "role").getByText("Support").click();
  await next(page).click();
  const chat = item(page, "tools").getByRole("checkbox", { name: "Chat" });
  await chat.check();
  await page.getByRole("button", { name: "Previous" }).click();
  await expect(item(page, "role")).toBeFocused();
  await expect(
    item(page, "role").getByRole("radio", { name: "Support" }),
  ).toBeChecked();

  await next(page).click();
  await expect(chat).toBeChecked();
  await page.getByRole("button", { name: "Skip" }).click();
  await expect(item(page, "notes")).toBeFocused();
  await page.getByRole("button", { name: "Previous" }).click();
  await expect(item(page, "tools")).toBeVisible();
  await expect(chat).not.toBeChecked();
});

test("the step and the answers survive a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("questionnaire", "basic");
  await item(page, "role").getByText("Support").click();
  await next(page).click();
  await item(page, "tools").getByText("Chat").click();
  await next(page).click();
  await item(page, "notes").getByRole("textbox").fill("Half an ans");

  await reconnect(page);
  await expect(item(page, "notes")).toBeVisible();
  await expect(item(page, "notes").getByRole("textbox")).toHaveValue(
    "Half an ans",
  );
  // The server has them again, not only the page.
  await next(page).click();
  const done = page.locator("#setup-done");
  await expect(done).toContainText("Support");
  await expect(done).toContainText("Chat");
  await expect(done).toContainText("Half an ans");
});

test("axe finds nothing on any step, in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("questionnaire", "basic", { theme });
    await next(page).click();
    await expect(item(page, "role").getByRole("alert")).toBeVisible();
    await axeCheck(page);
    await item(page, "role").getByText("Support").click();
    await next(page).click();
    await item(page, "tools").getByText("Chat").click();
    await axeCheck(page);
    await next(page).click();
    await expect(item(page, "notes")).toBeVisible();
    await axeCheck(page);
  });
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("questionnaire", "basic", { locale: "sw" });
  await expect(page.locator("#setup-questions-progress")).toHaveText(
    "Swali la 1 kati ya 3",
  );
  await expect(next(page)).toHaveText("Inayofuata");
});

test("a chosen answer is filled, and the focus outline is on its box", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("questionnaire", "basic");
  const choice = page.locator('[data-slot="questionnaire-choice"]').last();
  const background = () =>
    choice.evaluate((el) => getComputedStyle(el).backgroundColor);
  await page.mouse.move(0, 0);
  const before = await background();
  await item(page, "role").getByRole("radio").last().focus();
  await page.keyboard.press("Space");
  const radio = item(page, "role").getByRole("radio", { name: "Support" });
  await expect(radio).toBeChecked();
  await expect(radio).toHaveCSS("outline-style", "solid");
  const chosen = radio.locator("xpath=ancestor::label");
  await expect
    .poll(() => chosen.evaluate((el) => getComputedStyle(el).backgroundColor))
    .not.toBe(before);
});

test("the bar moves with the step", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("questionnaire", "bar", { theme });
    await axeCheck(page);
  });
  const fill = page.locator('[data-slot="progress-indicator"]');
  const before = (await fill.boundingBox())!.width;
  await page.getByRole("button", { name: "Next" }).click();
  await expect(
    page.getByRole("group", { name: "Which tools do you use today?" }),
  ).toBeVisible();
  await expect
    .poll(async () => (await fill.boundingBox())!.width)
    .toBeGreaterThan(before * 1.8);
});
