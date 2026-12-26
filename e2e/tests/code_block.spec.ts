// Code block (class B): axe in both themes, copy with an announcement for a
// screen reader (the status region), a failed copy, escaping, the keyboard.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = [
  "demo",
  "basic",
  "line_numbers",
  "highlighted",
  "highlighted_lines",
  "diff",
  "actions",
  "height",
  "show_more",
  "streaming",
  "destructive",
  "tabs",
] as const;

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
          page.locator('[data-slot="code-block"]').first(),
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
      "Code copied",
    );
    await expect(
      block.locator('[data-slot="code-block-status"]'),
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
      "Could not copy",
    );
    await expect(block).not.toHaveAttribute("data-copied", "true");
  });

  test("the announcement reads in Kiswahili", async ({ page, gotoExample }) => {
    await stubClipboard(page);
    await gotoExample("code_block", "basic", { locale: "sw" });
    const block = page.locator('[data-slot="code-block"]').first();
    await block.getByRole("button", { name: "Nakili msimbo" }).click();
    await expect(block.locator('[data-slot="code-block-status"]')).toHaveText(
      "Msimbo umenakiliwa",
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
      "Code copied",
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
      "Code copied",
    );
    expect(await page.evaluate(() => (window as any).__copied)).toBe(
      "mix moja_ui.add button",
    );
    await expect(button).toBeFocused();
  });
});

test.describe("long, changed and growing code", () => {
  test("Show more opens it, and it stays open through ticks and a reconnect", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    reconnect,
  }) => {
    await gotoExample("code_block", "show_more");
    const pre = page.locator("#code-block-more-code");
    const height = () => pre.evaluate((el) => el.clientHeight);
    // Eight lines of 24 px and half a line to show that there is more.
    expect(await height()).toBeLessThan(24 * 9);
    const button = page.getByRole("button", { name: "Show more" });
    await expect(button).toHaveAttribute("aria-expanded", "false");
    await button.focus();
    await page.keyboard.press("Enter");
    const less = page.getByRole("button", { name: "Show less" });
    await expect(less).toHaveAttribute("aria-expanded", "true");
    await expect(less).toBeFocused();
    const open = await height();
    expect(open).toBeGreaterThan(24 * 18);
    await serverTickWhileOpen(page, { ticks: 2 });
    await reconnect(page);
    await expect(less).toHaveAttribute("aria-expanded", "true");
    expect(await height()).toBe(open);
    await less.click();
    await expect(button).toHaveAttribute("aria-expanded", "false");
    expect(await height()).toBeLessThan(24 * 9);
  });

  test("a diff is copied, and selected, without its marks", async ({
    page,
    gotoExample,
  }) => {
    await stubClipboard(page);
    await gotoExample("code_block", "diff");
    await page.getByRole("button", { name: "Copy code" }).click();
    await expect
      .poll(() => page.evaluate(() => (window as any).__copied))
      .toEqual(['defp deps do\n  [\n    {:phoenix, "~> 1.8"},\n  ]\nend']);
    const text = await page
      .locator('[data-slot="code-block-code"]')
      .evaluate((el) => {
        getSelection()!.selectAllChildren(el);
        return getSelection()!.toString();
      });
    expect(text).toContain('\n    {:phoenix, "~> 1.7"},\n    {:phoenix');
  });

  test("a button in the header wraps the lines", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("code_block", "actions");
    const pre = page.locator('[data-slot="code-block-pre"]');
    const over = () => pre.evaluate((el) => el.scrollWidth - el.clientWidth);
    expect(await over()).toBeGreaterThan(20);
    await page.getByRole("button", { name: "Wrap long lines" }).click();
    await expect.poll(over).toBe(0);
  });

  test("text that streams in: only the change is sent, the end stays in view, copy takes what is there", async ({
    page,
    gotoExample,
  }) => {
    const frames: string[] = [];
    page.on("websocket", (ws) =>
      ws.on("framereceived", (f) => frames.push(String(f.payload))),
    );
    await stubClipboard(page);
    await gotoExample("code_block", "streaming");
    const block = page.locator("#code-block-streaming");
    const pre = page.locator("#code-block-streaming-code");
    await expect(block).toHaveAttribute("aria-busy", "true");
    await expect(block).toContainText("def hello(name)");
    await block.getByRole("button", { name: "Copy code" }).click();
    await expect
      .poll(() => page.evaluate(() => (window as any).__copied[0]))
      .toMatch(/^defmodule Greeter do\n  @greetings/);

    await expect(page.locator("#code-block-again")).toBeEnabled({
      timeout: 15000,
    });
    await expect(block).not.toHaveAttribute("aria-busy", /./);
    await expect(block).toContainText("Kwaheri");
    // The message that brought the tenth line did not repeat the second.
    const tenth = frames.find(
      (f) => f.includes('"diff"') && f.includes("def goodbye"),
    );
    expect(tenth).toBeTruthy();
    expect(tenth).not.toContain("@greetings ~w");
    const left = await pre.evaluate(
      (el) => el.scrollHeight - el.scrollTop - el.clientHeight,
    );
    expect(left).toBeLessThan(30);
    expect(await pre.evaluate((el) => el.scrollTop)).toBeGreaterThan(20);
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
      page.locator('[data-slot="code-block-code"] span.font-semibold').first(),
    ).toHaveText("def");
  });
});

test("lines that go on past the edge fade there, until scrolled to their end", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("code_block", "demo");
  const block = page.locator("[data-slot=code-block]").first();
  const pre = block.locator("[data-slot=code-block-pre]");
  const mask = () => pre.evaluate((el) => getComputedStyle(el).maskImage);
  await expect(block).toHaveAttribute("data-more-end", "");
  expect(await mask()).toContain("linear-gradient(to right");
  await pre.evaluate((el) => (el.scrollLeft = el.scrollWidth));
  await expect(block).not.toHaveAttribute("data-more-end");
  expect(await mask()).toBe("none");
  await pre.evaluate((el) => (el.scrollLeft = 0));
  await expect(block).toHaveAttribute("data-more-end", "");
  // With room for every line there is nothing to fade.
  await page.setViewportSize({ width: 1440, height: 844 });
  await block.evaluate((el) => (el.style.width = "1200px"));
  await expect(block).not.toHaveAttribute("data-more-end");
});
