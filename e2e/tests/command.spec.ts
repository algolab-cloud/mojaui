// Command (class C, strategy attrs): APG Combobox keys on the inline list —
// filter while typing, groups, a separator, the live empty message, running a
// command by click, Enter or its own shortcut — and the palette dialog, opened
// by mod+k even while another field has focus, focus returned on close, the
// server tracking open and patching the items inside. Axe in both themes.
import { test, expect, type Page } from "../fixtures/moja";

const MOD = "ControlOrMeta";

// A key hint as UI SDK formats it for the platform: ⌘ on Apple, Ctrl elsewhere.
const keyHint = (k: string) => new RegExp(`(⌘|Ctrl\\+)${k}`);

// The input upgrading to role combobox is UI SDK's ready signal.
async function ready(page: Page, input: string) {
  await expect(page.locator(input)).toHaveAttribute("role", "combobox");
}

// Wait until the open dialog has finished its opening transition (axe measures
// contrast with the in-flight opacity otherwise).
async function settled(page: Page) {
  await expect
    .poll(() =>
      page.evaluate(() => {
        const c = document.querySelector('[role="dialog"]');
        if (!c || c.hasAttribute("data-starting-style")) return false;
        const style = getComputedStyle(c);
        return (
          style.opacity === "1" &&
          (style.scale === "none" || style.scale === "1")
        );
      }),
    )
    .toBe(true);
}

test.describe("the inline list", () => {
  test("filters while typing; groups, a separator and the live empty message", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("command", "inline");
    const input = page.locator("#inline-command-input");
    await ready(page, "#inline-command-input");

    // Groups carry role=group named by their heading.
    const group = page.locator("#inline-command-group-suggestions");
    await expect(group).toHaveAttribute("role", "group");
    await expect(group).toHaveAttribute(
      "aria-labelledby",
      "inline-command-group-inline-command-group-suggestions",
    );
    await expect(
      page.locator("#inline-command-group-inline-command-group-suggestions"),
    ).toHaveText("Suggestions");
    await expect(page.locator("#inline-command-separator")).toBeAttached();

    await input.fill("set");
    await expect(page.locator("#inline-command-option-settings")).toBeVisible();
    await expect(page.locator("#inline-command-option-calendar")).toBeHidden();
    await expect(page.locator("#inline-command-option-profile")).toBeHidden();
    // The match is marked in the item's text.
    await expect(
      page.locator("#inline-command-option-settings-text mark"),
    ).toHaveText(/set/i);

    // Nothing matches: the empty message is a live status.
    await input.fill("zzzqqq");
    const empty = page.locator("#inline-command-empty");
    await expect(empty).toHaveAttribute("role", "status");
    await expect(empty).toHaveAttribute("data-empty", "");
    await expect(empty).toBeVisible();
    await expect(empty).toContainText("No results");

    // Escape clears the query; the list comes back.
    await page.keyboard.press("Escape");
    await expect(input).toHaveValue("");
    await expect(page.locator("#inline-command-option-calendar")).toBeVisible();
  });

  test("runs a command by click, Enter on the highlight and its own shortcut", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("command", "inline");
    const last = page.locator("#inline-last");
    const runs = page.locator("#inline-runs");
    await ready(page, "#inline-command-input");

    // Click.
    let before = await pushCount(page);
    await page.locator("#inline-command-option-calendar").click();
    await expect(last).toHaveText("calendar");
    await expect(runs).toHaveText("1");
    expect((await pushCount(page)) - before).toBe(1);

    // Enter on the highlighted item.
    await page.locator("#inline-command-input").fill("calc");
    await page.keyboard.press("ArrowDown");
    await expect(
      page.locator("#inline-command-option-calculator"),
    ).toHaveAttribute("data-highlighted");
    before = await pushCount(page);
    await page.keyboard.press("Enter");
    await expect(last).toHaveText("calculator");
    expect((await pushCount(page)) - before).toBe(1);

    // The item's own shortcut — typing its bare letter only filters, the
    // modified key runs the command even with the cursor in the field.
    await page.keyboard.press("p");
    await expect(runs).toHaveText("2");
    before = await pushCount(page);
    await page.keyboard.press(`${MOD}+p`);
    await expect(last).toHaveText("profile");
    expect((await pushCount(page)) - before).toBe(1);
  });

  test("key hints show the platform's keys; a bound shortcut is also announced", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("command", "inline");
    await ready(page, "#inline-command-input");

    // profile's mod+p is bound: shown and read as aria-keyshortcuts.
    await expect(
      page.locator("#inline-command-option-profile-shortcut"),
    ).toHaveText(keyHint("P"));
    await expect(
      page.locator("#inline-command-option-profile"),
    ).toHaveAttribute("aria-keyshortcuts", /(Meta|Control)\+P/);

    // billing's mod+b is a hint: shown, bound to nothing.
    await expect(
      page.locator("#inline-command-option-billing-hint"),
    ).toHaveText(keyHint("B"));
    await expect(
      page.locator("#inline-command-option-billing"),
    ).not.toHaveAttribute("aria-keyshortcuts", /./);
  });

  test("axe-clean in both themes", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("command", "inline", { theme });
      await ready(page, "#inline-command-input");
      await axeCheck(page);
    });
  });
});

test.describe("the palette dialog", () => {
  test("mod+k opens it while typing elsewhere; focus returns on close", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("command", "dialog");
    const field = page.locator("#palette-other-field");
    const content = page.locator("#palette-content");
    const input = page.locator("#palette-command-input");

    // Typing in another field never opens it.
    await field.focus();
    await page.keyboard.type("hello");
    await expect(content).toBeHidden();

    // The same field, with the modifier held, does.
    await page.keyboard.press(`${MOD}+k`);
    await expect(content).toBeVisible();
    await expect(content).toHaveAttribute("role", "dialog");
    await expect(content).toHaveAttribute("aria-modal", "true");
    await expect(
      page.getByRole("dialog", { name: "Command palette" }),
    ).toBeVisible();
    await expect(input).toBeFocused();

    // Escape closes and focus is back where it was.
    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(field).toBeFocused();
  });

  test("Escape clears the query first, then closes", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("command", "dialog");
    const content = page.locator("#palette-content");
    const input = page.locator("#palette-command-input");

    await page.locator("#palette-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(input).toBeFocused();

    await input.fill("cal");
    await page.keyboard.press("Escape");
    await expect(input).toHaveValue("");
    await expect(content).toBeVisible();

    await page.keyboard.press("Escape");
    await expect(content).toBeHidden();
    await expect(page.locator("#palette-trigger-button")).toBeFocused();
  });

  test("running a command pushes run and the server closes the dialog", async ({
    page,
    gotoExample,
    pushCount,
  }) => {
    await gotoExample("command", "dialog");
    const field = page.locator("#palette-other-field");
    const content = page.locator("#palette-content");

    await field.focus();
    await page.keyboard.press(`${MOD}+k`);
    await expect(content).toBeVisible();
    await expect(page.locator("#palette-state")).toHaveText(
      "The server sees the dialog open.",
    );

    const before = await pushCount(page);
    await page.locator("#palette-command-option-billing").click();
    await expect(page.locator("#palette-last")).toHaveText("billing");
    // One push for the command — the close is the server's open=false patch.
    expect((await pushCount(page)) - before).toBe(1);
    await expect(content).toBeHidden();
    await expect(page.locator("#palette-state")).toHaveText(
      "The server sees the dialog closed.",
    );
    await expect(field).toBeFocused();
  });

  test("stays open across server patches; the tick item keeps updating inside", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
  }) => {
    await gotoExample("command", "dialog");
    const content = page.locator("#palette-content");
    const tick = page.locator("#palette-command-option-tick");

    await page.locator("#palette-trigger-button").click();
    await expect(content).toBeVisible();

    const first = await tick.textContent();
    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(content).toBeVisible();
    await expect(tick).not.toHaveText(first ?? "");
    await expect(tick).toContainText(/Server updates: [1-9]/);

    // Items still run after the patches.
    await page.locator("#palette-command-option-calendar").click();
    await expect(page.locator("#palette-last")).toHaveText("calendar");
  });

  test("a reconnect remounts it; it opens and runs again", async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("command", "dialog");
    const content = page.locator("#palette-content");

    await page.locator("#palette-trigger-button").click();
    await expect(content).toBeVisible();
    await expect(page.locator("#palette-state")).toHaveText(
      "The server sees the dialog open.",
    );

    // The LiveView mounts again: the server's mount says closed.
    await reconnect(page);
    await expect(content).toBeHidden();
    await expect(page.locator("#palette-state")).toHaveText(
      "The server sees the dialog closed.",
    );

    await page.keyboard.press(`${MOD}+k`);
    await expect(content).toBeVisible();
    await expect(page.locator("#palette-command-input")).toHaveAttribute(
      "role",
      "combobox",
    );

    await page.locator("#palette-command-option-settings").click();
    await expect(page.locator("#palette-last")).toHaveText("settings");
  });

  test("the trigger shows the platform's key", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("command", "dialog");
    await expect(page.locator("#palette-trigger-shortcut")).toHaveText(
      keyHint("K"),
    );
    await expect(page.locator("#palette-trigger-button")).toHaveAttribute(
      "aria-keyshortcuts",
      /(Meta|Control)\+K/,
    );
  });

  test("axe-clean in both themes, dialog open and closed", async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("command", "dialog", { theme });
      await axeCheck(page);
      await page.locator("#palette-trigger-button").click();
      await expect(page.locator("#palette-content")).toBeVisible();
      await settled(page);
      await axeCheck(page);
    });
  });
});
