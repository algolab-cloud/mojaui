// Code that grows: what code_block.spec.ts checks of it apart from the messages
// of LiveView.
import { expect, test } from "../fixtures/moja";

test("the end of streaming code stays in view, and copy takes what is there", async ({
  page,
  gotoExample,
}) => {
  await page.addInitScript(() => {
    const copied: string[] = ((window as any).__copied = []);
    Object.defineProperty(navigator, "clipboard", {
      value: { writeText: async (text: string) => void copied.push(text) },
    });
  });
  await gotoExample("code_block", "streaming");
  const block = page.locator("#code-block-streaming");
  const pre = page.locator("#code-block-streaming-code");
  await expect(block).toHaveAttribute("aria-busy", "true");
  await expect(block).toContainText("def hello(name)");
  await block.getByRole("button", { name: "Copy code" }).click();
  await expect
    .poll(() => page.evaluate(() => (window as any).__copied[0]))
    .toMatch(/^defmodule Greeter do\n  @greetings/);

  await expect(page.locator("#code-block-again")).toBeEnabled({ timeout: 15000 });
  await expect(block).not.toHaveAttribute("aria-busy", /./);
  await expect(block).toContainText("Kwaheri");
  const left = () => pre.evaluate((el) => el.scrollHeight - el.scrollTop - el.clientHeight);
  await expect.poll(left).toBeLessThan(30);
  expect(await pre.evaluate((el) => el.scrollTop)).toBeGreaterThan(20);
});
