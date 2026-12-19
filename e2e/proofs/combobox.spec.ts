// Proof M0-03: a server-searched UI SDK combobox behind phx-update="ignore".
// Run against the lab app in proofs/combobox (port 4103):
//   E2E_BASE_URL=http://localhost:4103 npx playwright test \
//     -c ../proofs/combobox/playwright.config.ts --repeat-each=10
import { expect, test, type Page } from "@playwright/test";

const input = (page: Page) => page.locator("#person-input");
const options = (page: Page) => page.locator("#person-list [role=option]");
const count = async (page: Page, id: string) =>
  Number(await page.locator(`#${id}`).textContent());

async function open(page: Page, query = "") {
  await page.goto(`/${query}`);
  await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();
  // The hook has mounted once the runtime seed holds state for the element.
  await page.waitForFunction(() => {
    const el = document.querySelector("#person-cb [data-moja-el]") as any;
    return !!el?.__moja && customElements.get("ui-combobox") !== undefined;
  });
}

const seqState = (page: Page) =>
  page.evaluate(() => {
    const el = document.querySelector("#person-cb [data-moja-el]") as any;
    return {
      sent: el.__moja.sent,
      applied: el.__moja.applied,
      dropped: el.__moja.dropped,
    };
  });

// Types one character at a time, waiting longer than the 200 ms debounce, so
// every prefix is pushed as its own search.
async function typeSlowly(page: Page, text: string) {
  for (const ch of text) {
    await page.keyboard.type(ch);
    await page.waitForTimeout(260);
  }
}

async function expectLatestOnly(page: Page, query: string) {
  // Every search has been answered...
  await expect
    .poll(
      async () =>
        (await count(page, "count-replies")) ===
        (await count(page, "count-search")),
      {
        timeout: 5_000,
      },
    )
    .toBe(true);
  // ...every visible option matches the last query...
  await expect(options(page).first()).toBeVisible();
  const labels = (await options(page).allTextContents()).map((t) =>
    t.trim().toLowerCase(),
  );
  expect(labels.length).toBeGreaterThan(0);
  for (const label of labels) expect(label).toContain(query);
  // ...and the reply applied last is the one for the last query sent.
  const s = await seqState(page);
  expect(s.applied).toBe(s.sent);
}

test.describe("server-searched combobox", () => {
  test("random delays: a burst of fast typing shows results for the latest query only", async ({
    page,
  }) => {
    await open(page);
    await input(page).click();
    // Fast burst (collapsed by the debounce), then slow typing (one push per key).
    await page.keyboard.type("ama", { delay: 20 });
    await page.waitForTimeout(260);
    await typeSlowly(page, "ni m");
    await expectLatestOnly(page, "amani m");
    expect(await count(page, "count-search")).toBeGreaterThanOrEqual(4);
  });

  test("replies that arrive in reverse order are dropped by the sequence check", async ({
    page,
  }) => {
    // Each reply is answered faster than the one before it, so every older
    // reply arrives after a newer one.
    await open(page, "?delays=1600,1200,800,400,0");
    await input(page).click();
    // The results for "n", "ne", ... do not all contain "neema".
    await typeSlowly(page, "neema");
    await expectLatestOnly(page, "neema");
    // Let every stale reply land, then check again.
    await page.waitForTimeout(1_000);
    await expectLatestOnly(page, "neema");
    expect((await seqState(page)).dropped).toBeGreaterThan(0);
  });

  test("arrow keys, Enter and Escape follow the APG combobox pattern", async ({
    page,
  }) => {
    await open(page);
    const box = input(page);
    await box.click();
    await expect(box).toHaveAttribute("role", "combobox");
    await expect(box).toHaveAttribute("aria-autocomplete", "list");
    await expect(box).toHaveAttribute("aria-labelledby", /.+/);
    await page.keyboard.type("amani m");
    await expect(options(page).first()).toHaveText(/Amani Mushi/);
    await expect(box).toHaveAttribute("aria-expanded", "true");
    await expect(box).toHaveAttribute("aria-controls", "person-list");

    // ArrowDown highlights the first option, focus stays in the input.
    await page.keyboard.press("ArrowDown");
    const first = await options(page).nth(0).getAttribute("id");
    const second = await options(page).nth(1).getAttribute("id");
    await expect(box).toHaveAttribute("aria-activedescendant", first!);
    await expect(box).toBeFocused();
    await page.keyboard.press("ArrowDown");
    await expect(box).toHaveAttribute("aria-activedescendant", second!);
    await page.keyboard.press("ArrowUp");
    await expect(box).toHaveAttribute("aria-activedescendant", first!);

    // Enter chooses it and closes the list; the value reaches the server.
    await page.keyboard.press("Enter");
    await expect(box).toHaveValue("Amani Mushi");
    await expect(box).toHaveAttribute("aria-expanded", "false");
    await expect(page.locator("#server-value")).toHaveText("p-0001");

    // Typing reopens; Escape closes and restores the chosen label.
    await page.keyboard.type("x");
    await expect(box).toHaveAttribute("aria-expanded", "true");
    await page.keyboard.press("Escape");
    await expect(box).toHaveAttribute("aria-expanded", "false");
    await expect(box).toHaveValue("Amani Mushi");
    await expect(box).toBeFocused();
  });

  test("the chosen value is submitted with the form", async ({ page }) => {
    await open(page);
    await input(page).click();
    await page.keyboard.type("halima k");
    await expect(options(page).first()).toHaveText(/Halima Kimaro/);
    await options(page).first().click();
    await expect(input(page)).toHaveValue("Halima Kimaro");
    await page.locator("#save").click();
    await expect(page.locator("#submitted")).toHaveText("p-0704");
  });

  test("a server-set value shows with no change pushed back", async ({
    page,
  }) => {
    await open(page);
    const validate = await count(page, "count-validate");
    const changes = await count(page, "count-value-change");
    await page.locator("#server-set").click();
    await expect(input(page)).toHaveValue("Amani Mwakalinga");
    expect(
      await page.evaluate(
        () =>
          (document.querySelector("#person-cb [data-moja-el]") as any).value,
      ),
    ).toBe("p-0042");
    await page.waitForTimeout(500);
    expect(await count(page, "count-validate")).toBe(validate);
    expect(await count(page, "count-value-change")).toBe(changes);
  });

  test("a reconnect keeps the chosen value", async ({ page }) => {
    await open(page);
    await input(page).click();
    await page.keyboard.type("neema t");
    await expect(options(page).first()).toHaveText(/Neema Temba/);
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Enter");
    await expect(page.locator("#server-value")).toHaveText("p-1307");

    await page.evaluate(() => (window as any).liveSocket.disconnect());
    await expect(page.locator("[data-phx-main].phx-connected")).toHaveCount(0);
    await page.evaluate(() => (window as any).liveSocket.connect());
    await expect(page.locator("[data-phx-main].phx-connected")).toBeVisible();

    // The new LiveView process learns the value through form recovery.
    await expect(page.locator("#server-value")).toHaveText("p-1307");
    await expect(input(page)).toHaveValue("Neema Temba");
    expect(
      await page.evaluate(
        () =>
          (document.querySelector("#person-cb [data-moja-el]") as any).value,
      ),
    ).toBe("p-1307");
  });

  test("an empty result shows the server's text, not UI SDK's English", async ({
    page,
  }) => {
    await open(page, "?locale=sw");
    await expect(input(page)).toHaveAttribute("placeholder", "Tafuta watu");
    await input(page).click();
    await page.keyboard.type("zzzz");
    const empty = page.locator("#person-empty");
    await expect(empty).toBeVisible();
    await expect(empty).toHaveText("Hakuna matokeo");
    await expect(options(page)).toHaveCount(0);
    expect(await page.locator("body").innerText()).not.toMatch(/No results/);

    // The result count UI SDK announces after typing pauses uses the server's
    // words too ("Matokeo 50", not "50 results").
    const announcer = page.locator('[data-ui-sdk-announcer=""]');
    await page.keyboard.press("Escape");
    await input(page).fill("");
    await page.keyboard.type("amani");
    await expect(announcer).toHaveText(/^(Matokeo \d+|Tokeo 1|Inapakia)$/);
    await expect(announcer).toHaveText(/^Matokeo 50$/);
  });
});
