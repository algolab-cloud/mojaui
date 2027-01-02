// What htmx does to the widgets in the Go edition: parts of the page are
// replaced by the server's answers, and the widgets must not notice more of it
// than in LiveView.
import { test, expect, type Page } from "../fixtures/moja";

// The requests htmx sends, as "path body".
function requests(page: Page): string[] {
  const sent: string[] = [];
  page.on("request", (r) => {
    if (r.headers()["hx-request"])
      sent.push(
        `${new URL(r.url()).pathname}${new URL(r.url()).search} ${decodeURIComponent(r.postData() ?? "")}`.trim(),
      );
  });
  return sent;
}

const errors = new WeakMap<Page, string[]>();
test.beforeEach(({ page }) => {
  const seen: string[] = [];
  errors.set(page, seen);
  page.on("pageerror", (e) => seen.push(String(e)));
  page.on("console", (m) => {
    // A check that a save overtakes is stopped on purpose (hx-sync), which htmx
    // writes to the console as well.
    if (/^htmx:(sendAbort|afterRequest)\b/.test(m.text())) return;
    if (m.type() === "error" || m.type() === "warning") seen.push(m.text());
  });
});
test.afterEach(({ page }) => expect(errors.get(page)).toEqual([]));

test.describe("dialog", () => {
  test("the server opens and closes it, and hears nothing back", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "server_open");
    const sent = requests(page);
    const content = page.locator("#dialog-server-content");
    await page.locator("#dialog-server-open").click();
    await expect(content).toBeVisible();
    await expect(page.locator("#dialog-server-state")).toHaveText(
      "The server sees the dialog open.",
    );
    await page.locator("#dialog-server-close").click();
    await expect(content).toBeHidden();
    await expect(page.locator("#dialog-server-state")).toHaveText(
      "The server sees the dialog closed.",
    );
    await page.waitForTimeout(300);
    expect(sent.map((s) => s.split(" ")[0])).toEqual([
      "/examples/htmx/server_open?do=open",
      "/examples/htmx/server_open?do=close",
    ]);
    await expect(page.locator("#dialog-server-closes")).toHaveText(
      "Closed by the person: 0",
    );
  });

  test("what the person does reaches the server, and a select inside does not", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "server_open");
    const sent = requests(page);
    const content = page.locator("#dialog-server-content");
    await page.locator("#dialog-server-trigger-button").click();
    await expect(page.locator("#dialog-server-state")).toHaveText(
      "The server sees the dialog open.",
    );
    expect(sent).toHaveLength(1);
    expect(sent[0]).toContain("id=dialog-server");
    expect(sent[0]).toContain("open=true");

    await page.locator("#inner-trigger").click();
    await page.getByRole("option", { name: "Mango" }).click();
    await expect(page.locator("#inner-content")).toBeHidden();
    await page.waitForTimeout(300);
    expect(sent).toHaveLength(1);
    await expect(content).toBeVisible();

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(page.locator("#dialog-server-closes")).toHaveText(
      "Closed by the person: 1",
    );
    expect(sent[1]).toContain("open=false");
  });

  test("a button opens and closes it in the browser alone", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "server_open");
    const sent = requests(page);
    const content = page.locator("#dialog-server-content");
    await page.locator("#dialog-server-open-client").click();
    await expect(content).toBeVisible();
    await page.locator("#dialog-server-close-client").click();
    await expect(content).toBeHidden();
    await page.waitForTimeout(300);
    expect(sent).toEqual([]);
  });

  test("a form inside is checked and saved while it stays open", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "invite");
    const content = page.locator("#dialog-form-content");
    const name = page.locator("#dialog-form-name");
    const email = page.locator("#dialog-form-email");
    await page.locator("#dialog-form-trigger-button").click();
    await expect(name).toBeFocused();

    await name.pressSequentially("a");
    await page.keyboard.press("Tab");
    await expect(page.locator("#dialog-form-name-error")).toHaveText(
      "Name must be at least 2 characters.",
    );
    await expect(name).toHaveAttribute("aria-invalid", "true");
    // The form was replaced. Focus is where the person had moved it.
    await expect(email).toBeFocused();
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "dialog");

    // The focus trap holds with the new fields.
    for (let i = 0; i < 6; i++) {
      await page.keyboard.press("Tab");
      expect(
        await content.evaluate((c) => c.contains(document.activeElement)),
      ).toBe(true);
    }

    await name.fill("amani");
    await email.fill("a@example.com");
    await page.getByRole("button", { name: "Send invite" }).click();
    await expect(content).toBeHidden();
    await expect(page.locator("#dialog-form-saved")).toHaveText(
      "Invited amani.",
    );
    await expect(page.locator("#dialog-form-trigger-button")).toBeFocused();

    // The next one starts empty.
    await page.locator("#dialog-form-trigger-button").click();
    await expect(name).toHaveValue("");
    await expect(page.locator("#dialog-form-name-error")).toHaveCount(0);
  });

  test("what is typed while a slow check is on its way is kept and saved", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "invite");
    const sent = requests(page);
    await page.route("**/validate", async (route) => {
      await new Promise((done) => setTimeout(done, 400));
      await route.continue();
    });
    await page.locator("#dialog-form-trigger-button").click();
    await page.locator("#dialog-form-name").fill("a");
    const email = page.locator("#dialog-form-email");
    await email.pressSequentially("a@example.com");
    await expect(page.locator("#dialog-form-name-error")).toBeVisible();
    await expect(email).toHaveValue("a@example.com");
    await expect(email).toBeFocused();

    // Saved while the check of the name is on its way.
    await page.locator("#dialog-form-name").fill("amani");
    await page.getByRole("button", { name: "Send invite" }).click();
    await expect(page.locator("#dialog-form-saved")).toHaveText(
      "Invited amani.",
    );
    expect(sent.find((s) => s.startsWith("/examples/htmx/invite "))).toContain(
      "profile[email]=a@example.com",
    );
    // The late answer changes nothing in the new, empty form.
    await page.waitForTimeout(600);
    await expect(page.locator("#dialog-form-name")).toHaveValue("");
  });

  test("a page replaced under an open dialog is not left locked", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "history");
    await page.locator("#dialog-basic-trigger-button").click();
    await expect(page.locator("#dialog-basic-content")).toBeVisible();
    await page.evaluate(() =>
      (window as any).htmx.trigger("#to-other", "click"),
    );
    await expect(page.locator("#other")).toBeVisible();
    await expect(page.getByRole("dialog")).toHaveCount(0);
    expect(
      await page.evaluate(() => {
        const inert = document.querySelectorAll("[inert], [aria-hidden=true]");
        return [
          inert.length,
          getComputedStyle(document.body).overflow,
          getComputedStyle(document.documentElement).overflow,
        ];
      }),
    ).toEqual([0, "visible", "visible"]);
  });
});

test.describe("select", () => {
  test("a choice is kept, with the focus, when the answer replaces the form", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "fruit");
    const sent = requests(page);
    const trigger = page.locator("#form-fruit-trigger");
    await page.locator("#form-name").fill("Amani");
    await trigger.focus();
    await expect.poll(() => sent.length).toBe(1);
    for (const [key, fruit] of [
      ["o", "Orange"],
      ["b", "Banana"],
    ]) {
      await page.keyboard.press("Enter");
      await expect(page.getByRole("listbox")).toBeVisible();
      await page.keyboard.type(key);
      await page.keyboard.press("Enter");
      await expect(page.locator("#form-chosen")).toHaveText(
        fruit.toLowerCase(),
      );
      await expect(trigger).toContainText(fruit);
      await expect(trigger).toBeFocused();
    }
    await expect(page.locator("#form-name")).toHaveValue("Amani");
    // One request for each change, and none because of an answer.
    await page.waitForTimeout(300);
    expect(sent).toEqual([
      "/examples/htmx/fruit name=Amani",
      "/examples/htmx/fruit name=Amani&fruit=orange",
      "/examples/htmx/fruit name=Amani&fruit=banana",
    ]);
  });

  test("OnChange sends the id and the value, and the server sets it silently", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "pick");
    const sent = requests(page);
    const trigger = page.locator("#server-fruit-trigger");
    const picked = page.locator("#picked");
    await trigger.click();
    await page.getByRole("option", { name: "Pineapple" }).click();
    await expect(picked).toHaveText("server-fruit=pineapple");
    expect(sent).toHaveLength(1);

    await page.locator("#server-set-mango").click();
    await expect(trigger).toContainText("Mango");
    await page.locator("#server-clear").click();
    await expect(trigger).toContainText("Select a fruit");
    await page.waitForTimeout(300);
    expect(sent).toHaveLength(3);
    await expect(picked).toHaveText("server-fruit=pineapple");
  });
});

test.describe("history", () => {
  test("Back brings widgets that work and show what they hold", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("htmx", "history");
    const trigger = page.locator("#basic-fruit-trigger");
    await trigger.click();
    await page.getByRole("option", { name: "Banana" }).click();
    await expect(trigger).toContainText("Banana");

    await page.locator("#to-other").click();
    await expect(page.locator("#other")).toBeVisible();
    await page.goBack();
    await expect(trigger).toBeVisible();

    // What it shows and what a form would send agree: the page is the server's,
    // which was never told of the choice.
    await expect(trigger).toContainText("Select a fruit");
    expect(
      await page.locator("ui-select#basic-fruit").evaluate((e: any) => e.value),
    ).toBeNull();
    await trigger.click();
    await page.getByRole("option", { name: "Mango" }).click();
    await expect(trigger).toContainText("Mango");

    await page.locator("#dialog-basic-trigger-button").click();
    await expect(page.locator("#dialog-basic-content")).toBeVisible();
    await expect(page.locator("#dialog-basic-name")).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(page.locator("#dialog-basic-content")).toBeHidden();
  });
});

test.describe("the demo page", () => {
  test("an order with mistakes, then a good one", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/");
    const save = page.locator("#order button[type=submit]");
    await save.click();
    await expect(page.locator("#order [role=alert]")).toHaveCount(3);
    await expect(page.locator("#order-status-trigger")).toHaveAttribute(
      "aria-describedby",
      "order-status-error",
    );
    await page.locator("#order-customer").fill("Zuri");
    await page.locator("#order-email").fill("zuri@example.com");
    await page.locator("#order-status-trigger").click();
    await page.getByRole("option", { name: "Pending" }).click();
    await save.click();
    await expect(page.locator("#orders > li")).toHaveCount(3);
    await expect(page.locator("#orders > li").first()).toContainText("Zuri");
    await expect(page.locator("#order-customer")).toHaveValue("");
    await expect(page.locator("#order-status-trigger")).toContainText(
      "Select an option",
    );
  });

  test("a form sent the moment it was replaced still goes through htmx", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/");
    const sent = requests(page);
    await page.evaluate(() => {
      (window as any).stillHere = true;
      document.addEventListener(
        "htmx:afterSwap",
        () =>
          setTimeout(() =>
            document.querySelector<HTMLFormElement>("#order")!.requestSubmit(),
          ),
        { once: true },
      );
    });
    await page.locator("#order button[type=submit]").click();
    await expect.poll(() => sent.length).toBe(2);
    await expect(page.locator("#order [role=alert]")).toHaveCount(3);
    expect(await page.evaluate(() => (window as any).stillHere)).toBe(true);
  });

  for (const theme of ["light", "dark"] as const)
    test(`axe, ${theme}`, async ({ page, gotoPage, axeCheck }) => {
      await gotoPage("/", { theme });
      await page.locator("#order button[type=submit]").click();
      await expect(page.locator("#order [role=alert]")).toHaveCount(3);
      await axeCheck(page);
    });
});
