// A press the server has not answered yet (js/src/runtime.js): the answer to an
// older press never undoes a newer one; a change of the server's own, or an answer
// that does not take the newest press, is shown once nothing is pending; a
// connection lost with a press pending. The answers are held back 300 ms by
// LiveView's own latency simulator, and every press is made in the page, so the
// order of presses and answers is the same on every run.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

// Presses `first` at once, then each of `later` as soon as another answer is in.
async function pressAcrossAnswers(
  page: Page,
  root: string,
  first: string[],
  later: string[],
) {
  await page.evaluate(
    async ({ root, first, later }) => {
      (window as any).liveSocket.enableLatencySim(300);
      const box = document.querySelector(`[data-moja-id="${root}"]`)!;
      const press = (sel: string) =>
        (document.querySelector(sel) as HTMLElement).click();
      const seen = ((window as any).__seen = [] as string[]);
      const value = () =>
        JSON.stringify((box.querySelector("[data-moja-el]") as any).value);
      first.forEach(press);
      seen.push(value());
      for (const sel of later) {
        // Observers run in the order they were made: the runtime's has just
        // applied this answer, and the next answer is not in yet.
        await new Promise<void>((done) => {
          const watch = new MutationObserver(() => {
            watch.disconnect();
            seen.push(value());
            press(sel);
            seen.push(value());
            done();
          });
          watch.observe(box, { attributeFilter: ["data-moja-value"] });
        });
      }
    },
    { root, first, later },
  );
  return page.evaluate(() => (window as any).__seen.map((v: string) => JSON.parse(v)));
}

const settled = (page: Page, root: string) =>
  expect(
    page.locator(`[data-moja-id="${root}"][data-phx-ref-lock]`),
  ).toHaveCount(0);
const value = (page: Page, root: string) =>
  page.evaluate(
    (root) =>
      (document.querySelector(`[data-moja-id="${root}"] [data-moja-el]`) as any)
        .value,
    root,
  );

test("several values: presses faster than the answers all count", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("toggle_group", "multiple");
  const g = "toggle-group-multiple";
  const button = (v: string) => `[data-moja-id="${g}"] [value="${v}"] button`;
  await expect.poll(() => value(page, g)).toEqual(["bold"]);
  const seen = await pressAcrossAnswers(
    page,
    g,
    [button("italic"), button("underline")],
    [button("bold")],
  );
  expect(seen).toEqual([
    ["bold", "italic", "underline"],
    // The answer to "italic" is in, and "underline" is still pressed.
    ["bold", "italic", "underline"],
    ["italic", "underline"],
  ]);
  await expect(page.locator(`#${g}-value`)).toHaveText("italic, underline");
  await settled(page, g);
  expect(await value(page, g)).toEqual(["italic", "underline"]);
});

test("one value: the newest press stays through the answers to older ones", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("toggle_group", "single");
  const g = "toggle-group-single";
  const button = (v: string) => `[data-moja-id="${g}"] [value="${v}"] button`;
  await expect.poll(() => value(page, g)).toEqual(["week"]);
  const seen = await pressAcrossAnswers(
    page,
    g,
    [button("day"), button("month")],
    [button("week")],
  );
  expect(seen).toEqual([["month"], ["month"], ["week"]]);
  await expect(page.locator(`#${g}-changes`)).toHaveText("3");
  await settled(page, g);
  expect(await value(page, g)).toEqual(["week"]);
  await expect(page.locator(`#${g}-value`)).toHaveText("week");
});

test("the server's own change wins once nothing is pending", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("toggle_group", "single");
  const g = "toggle-group-single";
  const button = (v: string) => `[data-moja-id="${g}"] [value="${v}"] button`;
  await expect.poll(() => value(page, g)).toEqual(["week"]);
  // A press, and the server setting another value right after it.
  await pressAcrossAnswers(
    page,
    g,
    [button("day"), `#${g}-set-month`],
    [],
  );
  expect(await value(page, g)).toEqual(["day"]);
  await expect(page.locator(`#${g}-value`)).toHaveText("month");
  await settled(page, g);
  await expect.poll(() => value(page, g)).toEqual(["month"]);
  await page.locator(`#${g}-clear`).click();
  await expect.poll(() => value(page, g)).toEqual([]);
});

test("a connection lost with a press pending: the press stays shown, and the server is followed again", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("toggle_group", "single");
  const g = "toggle-group-single";
  const button = (v: string) => `[data-moja-id="${g}"] [value="${v}"] button`;
  await expect.poll(() => value(page, g)).toEqual(["week"]);
  await pressAcrossAnswers(page, g, [button("day"), button("month")], []);
  await page.evaluate(() => (window as any).liveSocket.disableLatencySim());
  await reconnect(page);
  await settled(page, g);
  expect(await value(page, g)).toEqual(["month"]);
  await page.locator(`#${g}-clear`).click();
  await expect(page.locator(`#${g}-value`)).toHaveText("");
  await page.locator(button("day")).click();
  await expect(page.locator(`#${g}-value`)).toHaveText("day");
  await page.locator(`#${g}-set-month`).click();
  await expect.poll(() => value(page, g)).toEqual(["month"]);
});

test("a date picker's button and form value keep the newest day", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("date_picker", "server_value");
  const g = "date-picker-server";
  await expect.poll(() => value(page, g)).toBe("2026-10-16");
  const seen = await page.evaluate(async (g) => {
    (window as any).liveSocket.enableLatencySim(300);
    const box = document.querySelector(`[data-moja-id="${g}"]`)!;
    const calendar = box.querySelector("ui-calendar") as any;
    const shown = () => [
      calendar.value,
      box.querySelector("[data-moja-date-label]")!.textContent!.trim(),
      (box.querySelector('input[name="due"]') as HTMLInputElement).value,
    ];
    // As a preset button chooses: a real change, told to the server.
    calendar.api.setValue("2026-10-20");
    calendar.api.setValue("2026-10-21");
    const before = shown();
    return new Promise<unknown[]>((done) => {
      new MutationObserver(() => done([before, shown()])).observe(box, {
        attributeFilter: ["data-moja-value"],
      });
    });
  }, g);
  expect((seen[0] as string[])[0]).toBe("2026-10-21");
  expect((seen[0] as string[])[2]).toBe("2026-10-21");
  expect(seen[1]).toEqual(seen[0]);
  await expect(page.locator(`#${g}-value`)).toHaveText("2026-10-21");
  await settled(page, g);
  expect(await value(page, g)).toBe("2026-10-21");
  // The server's own day still reaches the button.
  await page.locator(`#${g}-set`).click();
  await expect(page.locator(`[data-moja-id="${g}"] input[name="due"]`)).toHaveValue("2026-10-31");
});
