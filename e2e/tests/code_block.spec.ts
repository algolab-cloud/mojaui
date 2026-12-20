// Code block (class B): axe in both themes, copy with an announcement for a
// screen reader (the status region), a failed copy, escaping, the keyboard.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["basic", "line_numbers", "highlighted"] as const;

// Replaces the clipboard so every engine can be asserted on, with no
// permission prompt. `fail` makes both ways of copying refuse.
const stubClipboard = (page, fail = false) =>
  page.addInitScript((fail) => {
    (window as any).__copied = [];
    Object.defineProperty(navigator, "clipboard", {
      configurable: true,
      value: {
        writeText: (text: string) =>
          fail
            ? Promise.reject(new Error("denied"))
            : ((window as any).__copied.push(text), Promise.resolve()),
      },
    });
    if (fail) document.execCommand = () => false;
  }, fail);

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("code_block", example, { theme });
        await expect(
          page.locator('[data-slot="code-block"]').first()
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("copy", () => {
  test("copies the code and announces it to a screen reader", async ({
    page,
    gotoExample,
  }) => {
    await stubClipboard(page);
    await gotoExample("code_block", "basic");
    const block = page.locator('[data-slot="code-block"]').first();
    await block.getByRole("button", { name: "Copy code" }).click();

    await expect(block.locator('[data-slot="code-block-status"]')).toHaveText(
      "Code copied"
    );
    await expect(
      block.locator('[data-slot="code-block-status"]')
    ).toHaveAttribute("role", "status");
    expect(await page.evaluate(() => (window as any).__copied)).toEqual([
      'defmodule Greeter do\n  def hello(name), do: "Hello, #{name}!"\nend',
    ]);
    await expect(block).toHaveAttribute("data-copied", "true");
    await expect(block).not.toHaveAttribute("data-copied", "true", {
      timeout: 5000,
    });
  });

  test("copies the code without the line numbers", async ({
    page,
    gotoExample,
  }) => {
    await stubClipboard(page);
    await gotoExample("code_block", "line_numbers");
    await page.getByRole("button", { name: "Copy code" }).click();
    await expect
      .poll(() => page.evaluate(() => (window as any).__copied[0]))
      .toMatch(/^<script>alert\("not run"\)<\/script>\n<p class="note">\n/);
  });

  test("says so when the copy fails", async ({ page, gotoExample }) => {
    await stubClipboard(page, true);
    await gotoExample("code_block", "basic");
    const block = page.locator('[data-slot="code-block"]').first();
    await block.getByRole("button", { name: "Copy code" }).click();
    await expect(block.locator('[data-slot="code-block-status"]')).toHaveText(
      "Could not copy"
    );
    await expect(block).not.toHaveAttribute("data-copied", "true");
  });

  test("the announcement reads in Kiswahili", async ({ page, gotoExample }) => {
    await stubClipboard(page);
    await gotoExample("code_block", "basic", { locale: "sw" });
    const block = page.locator('[data-slot="code-block"]').first();
    await block.getByRole("button", { name: "Nakili msimbo" }).click();
    await expect(block.locator('[data-slot="code-block-status"]')).toHaveText(
      "Msimbo umenakiliwa"
    );
  });

  test("the keyboard reaches the button and then the code", async ({
    page,
    gotoExample,
  }) => {
    await stubClipboard(page);
    await gotoExample("code_block", "basic");
    const block = page.locator('[data-slot="code-block"]').first();
    await block.getByRole("button", { name: "Copy code" }).focus();
    await page.keyboard.press("Enter");
    await expect(block.locator('[data-slot="code-block-status"]')).toHaveText(
      "Code copied"
    );
    await page.keyboard.press("Tab");
    await expect(block.locator("pre")).toBeFocused();
  });
});

test.describe("without the async clipboard", () => {
  test("the copy keeps the focus on the button", async ({
    page,
    gotoExample,
  }) => {
    await page.addInitScript(() => {
      Object.defineProperty(navigator, "clipboard", {
        configurable: true,
        value: undefined,
      });
      document.execCommand = () => {
        (window as any).__copied = (
          document.activeElement as HTMLTextAreaElement
        ).value;
        return true;
      };
    });
    await gotoExample("code_block", "basic");
    const block = page.locator('[data-slot="code-block"]').last();
    const button = block.getByRole("button", { name: "Copy code" });
    await button.focus();
    await page.keyboard.press("Enter");
    await expect(block.locator('[data-slot="code-block-status"]')).toHaveText(
      "Code copied"
    );
    expect(await page.evaluate(() => (window as any).__copied)).toBe(
      "mix moja_ui.add button"
    );
    await expect(button).toBeFocused();
  });
});

test("the check mark survives a server patch", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("code_block", "basic");
  const block = page.locator('[data-slot="code-block"]').first();
  await block.evaluate((el: HTMLElement) => (el.dataset.copied = "true"));
  await reconnect(page);
  await expect(block).toHaveAttribute("data-copied", "true");
});

test("selecting the code by hand keeps its blank lines", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("code_block", "line_numbers");
  const text = await page
    .locator('[data-slot="code-block-code"]')
    .evaluate((el) => {
      getSelection()!.selectAllChildren(el);
      return getSelection()!.toString();
    });
  expect(text).toContain("</p>\n\n<!--");
  expect(text).toContain('<p class="note">\n  Tom');
});

test.describe("the code is escaped", () => {
  test("markup in the code is text, not elements", async ({
    page,
    gotoExample,
  }) => {
    await page.addInitScript(() => {
      (window as any).alert = () => ((window as any).__alerted = true);
    });
    await gotoExample("code_block", "line_numbers");
    const code = page.locator('[data-slot="code-block-code"]');
    await expect(code).toContainText('<script>alert("not run")</script>');
    await expect(code.locator("script")).toHaveCount(0);
    await expect(code.locator("p")).toHaveCount(0);
    expect(await page.evaluate(() => (window as any).__alerted)).toBeFalsy();
  });

  test("a long line scrolls sideways in the block", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("code_block", "line_numbers");
    const pre = page.locator('[data-slot="code-block-pre"]');
    const m = await pre.evaluate((el: HTMLElement) => ({
      sw: el.scrollWidth,
      cw: el.clientWidth,
    }));
    expect(m.sw).toBeGreaterThan(m.cw);
  });

  test("the highlighter's classes reach the page", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("code_block", "highlighted");
    await expect(
      page.locator('[data-slot="code-block-code"] span.font-semibold').first()
    ).toHaveText("def");
  });
});
