// Message Scroller (class B): the chat scroller with its colocated hook —
// it follows the end while the user is at the bottom, keeps the anchored
// item in view when older messages land, and shows the jump button when
// the reader has scrolled away. axe on every example in both themes, the
// Kiswahili aria-label, and scrolling by hand and by button click.
import { test, expect } from "../fixtures/moja";

const EXAMPLES = ["chat", "streaming", "turns"] as const;

const atBottom = async (page) =>
  page
    .locator('[data-slot="message-scroller-viewport"]')
    .evaluate(
      (el: HTMLElement) =>
        el.scrollHeight - el.clientHeight - el.scrollTop <= 40,
    );

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("message_scroller", example, { theme });
        await expect(
          page.locator('[data-slot="message-scroller"]').first(),
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("shape", () => {
  test("the root wires the colocated hook and the viewport scrolls", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat");
    const root = page.locator('[data-slot="message-scroller"]').first();
    await expect(root).toHaveAttribute(
      "phx-hook",
      // The module's name in front is the host's once installed.
      /\.MessageScroller\.MessageScroller$/,
    );

    const viewport = page
      .locator('[data-slot="message-scroller-viewport"]')
      .first();
    const metrics = await viewport.evaluate((el: HTMLElement) => ({
      scrollHeight: el.scrollHeight,
      clientHeight: el.clientHeight,
      overflowY: getComputedStyle(el).overflowY,
    }));
    expect(metrics.scrollHeight).toBeGreaterThan(metrics.clientHeight);
    expect(metrics.overflowY).toBe("auto");
  });
});

test.describe("auto-scroll", () => {
  test("the chat opens at the end of the conversation", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat");
    await expect.poll(() => atBottom(page), { timeout: 5000 }).toBe(true);
  });

  // WebKit shrinks and regrows the rows it had skipped in the first frames,
  // which leaves the view short of the end. Done here by hand, at the first
  // scroll event after the hook's jump, so it happens in every engine.
  test("a move in the first frames does not leave the end", async ({
    page,
    gotoExample,
  }) => {
    await page.addInitScript(() => {
      document.addEventListener(
        "scroll",
        (event) => {
          const el = event.target as HTMLElement;
          if (
            el.dataset?.slot !== "message-scroller-viewport" ||
            (window as any).__moved
          )
            return;
          (window as any).__moved = true;
          el.scrollTop = 0;
        },
        true,
      );
    });
    await gotoExample("message_scroller", "chat");
    await expect
      .poll(() => page.evaluate(() => (window as any).__moved))
      .toBe(true);
    await expect(
      page.locator('[data-slot="message-scroller-viewport"]').first(),
    ).toBeVisible();
    await expect.poll(() => atBottom(page), { timeout: 5000 }).toBe(true);
    await expect(
      page.locator("[data-scroller-button]").first(),
    ).toHaveAttribute("data-active", "false");
  });

  test("scrolling away wakes the jump button and it returns to the end", async ({
    page,
    gotoExample,
  }) => {
    // Reduced motion makes the hook jump instead of smooth-scrolling — the
    // same code path minus WebKit's very slow animation.
    await page.emulateMedia({ reducedMotion: "reduce" });
    await gotoExample("message_scroller", "chat");
    const button = page.locator("[data-scroller-button]").first();
    await expect(button).toHaveAttribute("data-active", "false");
    await expect(
      page.locator('[data-slot="message-scroller-viewport"]').first(),
    ).toBeVisible();

    const viewport = page
      .locator('[data-slot="message-scroller-viewport"]')
      .first();
    await viewport.evaluate((el: HTMLElement) => (el.scrollTop = 0));
    await expect(button).toHaveAttribute("data-active", "true");
    await expect(button).toBeVisible();

    await button.click();
    // WebKit animates a long smooth scroll slowly.
    await expect.poll(() => atBottom(page), { timeout: 20_000 }).toBe(true);
    await expect(button).toHaveAttribute("data-active", "false");
  });
});

// The hook's three rules (its moduledoc), on a real LiveView stream.
test.describe("rules, with a stream", () => {
  const view = (page) =>
    page.locator('[data-slot="message-scroller-viewport"]').first();

  const scrollTo = async (page, top: number) => {
    // A person scrolls only a list that is on the screen.
    await expect(view(page)).toBeVisible();
    await view(page).evaluate((el: HTMLElement, y) => {
      el.scrollTop = y;
    }, top);
    // The hook learns the position from the scroll event.
    await expect(
      page.locator("[data-scroller-button]").first(),
    ).toHaveAttribute("data-active", "true");
  };

  // The first item that starts inside the viewport, and where it sits in it.
  const firstVisible = (page) =>
    view(page).evaluate((el: HTMLElement) => {
      const top = el.getBoundingClientRect().top;
      const item = [
        ...el.querySelectorAll('[data-slot="message-scroller-item"]'),
      ].find((i) => i.getBoundingClientRect().top >= top)!;
      return { id: item.id, y: item.getBoundingClientRect().top - top };
    });

  const yOf = (page, id: string) =>
    view(page).evaluate(
      (el: HTMLElement, i) =>
        document.getElementById(i)!.getBoundingClientRect().top -
        el.getBoundingClientRect().top,
      id,
    );

  const settle = (page) =>
    page.evaluate(
      () =>
        new Promise((r) =>
          requestAnimationFrame(() => requestAnimationFrame(() => r(null))),
        ),
    );

  test("at the bottom, a new message is followed and the list stays visible", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat");
    await expect.poll(() => atBottom(page)).toBe(true);

    for (const button of ["#chat-send", "#chat-reply"]) {
      const last = await page
        .locator("#chat-messages > *")
        .last()
        .getAttribute("id");
      await page.locator(button).click();
      await expect
        .poll(() =>
          page.locator("#chat-messages > *").last().getAttribute("id"),
        )
        .not.toBe(last);
      await expect.poll(() => atBottom(page)).toBe(true);
      await expect(view(page)).toBeVisible();
      await expect(page.locator("#chat-messages > *").last()).toBeInViewport();
    }
  });

  for (const top of [0, 200]) {
    test(`away from the bottom (${top}px), a new message does not move the view`, async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("message_scroller", "chat");
      await expect.poll(() => atBottom(page)).toBe(true);
      await scrollTo(page, top);
      await settle(page);
      const before = await firstVisible(page);

      await page.locator("#chat-send").click();
      await expect(page.locator("#chat-messages")).toContainText("Thinking…");
      await settle(page);

      expect(
        Math.abs((await yOf(page, before.id)) - before.y),
      ).toBeLessThanOrEqual(1);
      await expect(view(page)).toBeVisible();
      await expect(
        page.locator("[data-scroller-button]").first(),
      ).toHaveAttribute("data-active", "true");
    });

    test(`older messages on top keep the place (${top}px from the top)`, async ({
      page,
      gotoExample,
    }) => {
      await gotoExample("message_scroller", "chat");
      await expect.poll(() => atBottom(page)).toBe(true);
      await scrollTo(page, top);
      await settle(page);

      for (const n of [1, 2]) {
        const before = await firstVisible(page);
        await page.locator("#chat-older").click();
        await expect(page.locator("#chat-messages")).toContainText(
          `An older answer ${n}`,
        );
        await settle(page);
        expect(
          Math.abs((await yOf(page, before.id)) - before.y),
        ).toBeLessThanOrEqual(1);
      }
      await expect(view(page)).toBeVisible();
    });
  }

  test("a reply that grows is followed at the bottom and left alone above it", async ({
    page,
    gotoExample,
  }) => {
    const reply = page.locator("#stream-messages > *").last();
    await gotoExample("message_scroller", "streaming");
    await expect(reply).toContainText("First, the notes go out");
    await expect.poll(() => atBottom(page)).toBe(true);
    await expect(view(page)).toBeVisible();

    await scrollTo(page, 0);
    const before = await firstVisible(page);
    await expect(reply).toContainText("If the check is clean");
    await settle(page);
    expect(
      Math.abs((await yOf(page, before.id)) - before.y),
    ).toBeLessThanOrEqual(1);
  });
});

// `anchor_turns`. The example starts with no list at all.
test.describe("turns", () => {
  const open = async (page, gotoExample) => {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await gotoExample("message_scroller", "turns", { locale: "en" });
    const view = page
      .locator('[data-slot="message-scroller-viewport"]')
      .first();
    return {
      errors,
      view,
      ask: page.getByRole("button", { name: "Ask a question" }),
      more: page.getByRole("button", { name: "More of the answer" }),
      jump: page.locator("[data-scroller-button]").first(),
      // Where a question is, from the top of the view.
      y: (n: number) =>
        view.evaluate((el: HTMLElement, text) => {
          const item = [...el.querySelectorAll("[data-scroll-anchor]")].find(
            (i) => i.textContent!.trim().endsWith(text),
          );
          return item
            ? item.getBoundingClientRect().top - el.getBoundingClientRect().top
            : NaN;
        }, `Question ${n}`),
    };
  };

  test("a list that comes later than the page is no error, and is shown", async ({
    page,
    gotoExample,
  }) => {
    const { errors, view, ask, y } = await open(page, gotoExample);
    await expect(view).toBeVisible();
    await expect(page.getByText("No questions yet")).toBeVisible();
    await ask.click();
    await expect(page.getByText("Question 1")).toBeVisible();
    expect(await y(1)).toBeLessThan(40);
    expect(errors).toEqual([]);
  });

  test("a new question goes to the top and stays while its answer grows", async ({
    page,
    gotoExample,
  }) => {
    const { errors, ask, more, jump, y } = await open(page, gotoExample);
    for (const n of [1, 2, 3]) {
      await ask.click();
      if (n > 1)
        await expect
          .poll(async () => Math.abs((await y(n)) - 48))
          .toBeLessThanOrEqual(2);
      await expect(jump).toHaveAttribute("data-active", "false");
    }
    const answer = page.locator("[id$=-answer-3] p");
    for (const lines of [2, 3]) {
      await more.click();
      await expect(answer).toHaveCount(lines);
      expect(Math.abs((await y(3)) - 48)).toBeLessThanOrEqual(2);
    }
    // More than fits: now the end is followed.
    for (let lines = 4; lines <= 12; lines++) {
      await more.click();
      await expect(answer).toHaveCount(lines);
    }
    await expect.poll(() => atBottom(page)).toBe(true);
    await expect(answer.last()).toBeInViewport();
    expect(await y(3)).toBeLessThan(0);
    expect(errors).toEqual([]);
  });

  test("a question is shown to who had scrolled away; the answer then moves nothing", async ({
    page,
    gotoExample,
  }) => {
    const { view, ask, more, jump, y } = await open(page, gotoExample);
    for (let n = 1; n <= 4; n++) await ask.click();
    await expect
      .poll(async () => Math.abs((await y(4)) - 48))
      .toBeLessThanOrEqual(2);
    await view.evaluate((el: HTMLElement) => (el.scrollTop = 0));
    await expect(jump).toHaveAttribute("data-active", "true");
    const before = await y(1);
    await more.click();
    await expect(page.locator("[id$=-answer-4] p")).toHaveCount(2);
    expect(await y(1)).toBe(before);
    await ask.click();
    await expect
      .poll(async () => Math.abs((await y(5)) - 48))
      .toBeLessThanOrEqual(2);
    await expect(jump).toHaveAttribute("data-active", "false");
  });
});

test.describe("locale", () => {
  test("the jump button's label is Kiswahili under locale=sw", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("message_scroller", "chat", { locale: "sw" });
    await expect(
      page.locator("[data-scroller-button]").first(),
    ).toHaveAttribute("aria-label", "Sogeza mwishoni");
  });
});
