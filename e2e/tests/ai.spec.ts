// The pieces for AI chat, and the example page with the pretend assistant.
import { test, expect, onServerMessage, staticBase } from "../fixtures/moja";

test.describe("the chat page @docs", () => {
  test("passes axe while it answers and after, and fits a phone", async ({
    page,
    gotoPage,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      const width = theme === "dark" ? 390 : 1440;
      await page.setViewportSize({ width, height: 900 });
      await gotoPage("/examples/chat", { theme, locale: "en" });
      await axeCheck(page);
      await page.getByRole("button", { name: "Remind the customers" }).click();
      await expect(
        page.getByRole("group", { name: "Send 14 reminders by e-mail?" }),
      ).toBeVisible();
      await axeCheck(page);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
      ).toBeLessThanOrEqual(width);
    });
  });

  // The text keeps its own lines, so the template's line breaks must stay out of it.
  test("a question has no empty line around it, and goes to the top", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/examples/chat", { locale: "en" });
    const field = page.getByRole("textbox", { name: "Message" });
    const send = page.getByRole("button", { name: "Send", exact: true });
    for (const n of [1, 2]) {
      await expect(send).toBeVisible({ timeout: 15_000 });
      await field.fill(`first ${n}\nsecond ${n}`);
      await field.press("Enter");
      await expect(page.locator("#page-chat [data-slot=message]")).toHaveCount(
        n * 2,
      );
    }
    const bubble = page
      .locator("#page-chat [data-slot=bubble-content]")
      .filter({ hasText: "first 2" });
    const lines = await bubble.evaluate((el) => {
      const style = getComputedStyle(el);
      return (
        (el.clientHeight -
          parseFloat(style.paddingTop) -
          parseFloat(style.paddingBottom)) /
        parseFloat(style.lineHeight)
      );
    });
    expect(lines).toBeCloseTo(2, 1);
    const top = () =>
      bubble.evaluate((el) => {
        const view = el.closest("[data-slot=message-scroller-viewport]")!;
        return (
          el.getBoundingClientRect().top - view.getBoundingClientRect().top
        );
      });
    await expect.poll(top).toBeLessThan(60);
  });

  test("a word sends the last paragraph, not the conversation", async ({
    page,
    gotoPage,
  }) => {
    const sent: string[] = [];
    onServerMessage(page, (raw) => sent.push(raw));
    await gotoPage("/examples/chat", { locale: "en" });
    const field = page.getByRole("textbox", { name: "Message" });
    const stop = page.getByRole("button", { name: "Stop", exact: true });
    // A long conversation first.
    for (const n of [1, 2]) {
      await field.fill(`Question ${n}`);
      await field.press("Enter");
      await expect(page.locator("#page-chat [data-slot=message]")).toHaveCount(
        n * 2,
      );
      await expect(stop).toBeHidden({ timeout: 15_000 });
    }
    await field.fill("Question 3");
    await field.press("Enter");
    await expect(page.locator("#page-chat [data-slot=message]")).toHaveCount(6);
    const last = page.locator("#page-chat [data-slot=message]").last();
    // In the second paragraph the first is no longer sent.
    await expect(last).toContainText("But everything around me", {
      timeout: 10_000,
    });
    sent.length = 0;
    await page.waitForTimeout(700);
    expect(sent.length).toBeGreaterThan(5);
    expect(sent.some((raw) => raw.includes("But everything around me"))).toBe(
      true,
    );
    expect(sent.some((raw) => raw.includes("I only pretend"))).toBe(false);
    expect(Math.max(...sent.map((raw) => raw.length))).toBeLessThan(1500);
    await expect(stop).toBeHidden({ timeout: 15_000 });
    if (staticBase !== undefined) {
      await expect(last).toContainText(
        "This copy runs in your browser, so a reload starts a new conversation",
      );
      await expect(last).not.toContainText(
        "reload the page or turn off your connection",
      );
    } else {
      await expect(last).toContainText(
        "reload the page or turn off your connection",
      );
    }
  });

  test("the answer goes on through a lost connection and a reload", async ({
    page,
    gotoPage,
    reconnect,
  }) => {
    await gotoPage("/examples/chat", { locale: "en" });
    await page.getByRole("button", { name: "How do I keep coffee" }).click();
    await expect(page.locator("#page-chat")).toContainText("Spread them");
    await expect(page).toHaveURL(/chat=/);
    await page
      .getByRole("textbox", { name: "Message" })
      .fill("my next question");
    await page.evaluate(() => (window as any).liveSocket.disconnect());
    await page.waitForTimeout(700);
    await reconnect(page);
    await expect(page.getByRole("textbox", { name: "Message" })).toHaveValue(
      "my next question",
    );
    // The conversation is in the page there, and a page that is loaded again is a new one.
    if (staticBase === undefined) await page.reload();
    await expect(page.locator("#page-chat")).toContainText(
      "so that air can pass.",
      { timeout: 15_000 },
    );
    await expect(page.locator("#page-chat [data-slot=message]")).toHaveCount(2);
  });

  test("told calmly: the log is quiet, one line speaks", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/examples/chat", { locale: "en" });
    const status = page.locator("#page-chat > [role=status]");
    await expect(status).toBeEmpty();
    // Every change of the line, as a screen reader is told of it.
    await status.evaluate((el) => {
      (window as any).told = [];
      new MutationObserver(() =>
        (window as any).told.push(el.textContent!.trim()),
      ).observe(el, {
        childList: true,
        characterData: true,
        subtree: true,
      });
    });
    await page.getByRole("button", { name: "Why are the Tuesday" }).click();
    await expect(status).toHaveText("The assistant is answering.");
    await expect(page.getByRole("log")).toHaveAttribute("aria-live", "off");
    await expect(page.locator("#page-chat")).toContainText("The second van", {
      timeout: 10_000,
    });
    const stop = page.getByRole("button", { name: "Stop", exact: true });
    await stop.focus();
    await page.keyboard.press("Enter");
    await expect(status).toHaveText("The answer was stopped.");
    await expect(
      page.getByRole("button", { name: "Send", exact: true }),
    ).toBeFocused();
    expect(await page.evaluate(() => (window as any).told)).toEqual([
      "The assistant is answering.",
      "The answer was stopped.",
    ]);
  });

  test("allowed with the keyboard, the focus is not lost", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/examples/chat", { locale: "en" });
    await page.getByRole("button", { name: "Remind the customers" }).click();
    const allow = page.getByRole("button", { name: "Allow", exact: true });
    await allow.focus();
    await page.keyboard.press("Enter");
    await expect(allow).toBeHidden();
    await expect(page.locator("#page-chat")).toContainText(
      "Sent 14 reminders, in this story",
    );
    await expect(page.getByRole("textbox", { name: "Message" })).toBeFocused();
  });
});

test.describe("patterns", () => {
  test("a citation stays in its line and leads to its source", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("inline_citation", "demo", { locale: "en" });
    const cite = page.getByRole("link", { name: /^Source 1/ });
    const [link, text] = [
      await cite.boundingBox(),
      await page.getByText("Spread the beans").boundingBox(),
    ];
    expect(link!.y + link!.height).toBeLessThanOrEqual(
      text!.y + text!.height + 2,
    );
    await cite.focus();
    await page.keyboard.press("Enter");
    await expect(page).toHaveURL(/#.*source-1$/);
  });

  test("an answer to a question takes its place and the focus", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("confirmation", "demo", { locale: "en" });
    await page.getByRole("button", { name: "Refuse" }).press("Enter");
    const answer = page.locator("[id$=-answer]");
    await expect(answer).toContainText("Refused: nothing was sent");
    await expect(answer).toBeFocused();
  });

  test("a checkpoint goes back and can be undone", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("checkpoint", "demo", { locale: "en" });
    await expect(page.getByRole("status")).toBeEmpty();
    await page.getByRole("button", { name: "Restore" }).press("Enter");
    await expect(page.getByText("Now raise every price")).toBeHidden();
    const undo = page.getByRole("button", { name: "Undo" });
    await expect(undo).toBeFocused();
    await undo.click();
    await expect(page.getByText("Now raise every price")).toBeVisible();
  });

  test("a thought is open while it comes, then folds, unless the person opens it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("reasoning", "demo", { locale: "en" });
    const thought = page.locator("details");
    await page.getByRole("button", { name: "Play again" }).click();
    await expect(page.getByText("Thinking…")).toBeVisible();
    await expect(thought).toHaveAttribute("open", "");
    await expect(page.getByText("Thought for 4 seconds")).toBeVisible({
      timeout: 15_000,
    });
    await expect(thought).not.toHaveAttribute("open", "");
    await thought.locator("summary").click();
    await expect(thought).toHaveAttribute("open", "");
  });

  test("a step the person opened stays open while others come", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("chain_of_thought", "demo", { locale: "en" });
    await page.getByRole("button", { name: "Play again" }).click();
    await page.getByText("Looking into it").click();
    await expect(page.locator("details")).toHaveAttribute("open", "");
    await expect(page.getByText("Looked into it in 3 steps")).toBeVisible({
      timeout: 10_000,
    });
    await expect(page.locator("details")).toHaveAttribute("open", "");
  });

  test("model and effort are chosen from the menus and sent along", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("model_selector", "demo", { locale: "en" });
    await page.getByRole("button", { name: /Model/ }).press("Enter");
    await page.getByRole("menuitemradio", { name: /Deep/ }).click();
    await page.locator("textarea").fill("Hello");
    await page.locator("textarea").press("Enter");
    await expect(page.getByRole("status")).toContainText(
      "Sent to Deep, effort: Medium.",
    );
  });
});
