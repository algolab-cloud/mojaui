// The server answers a press and keeps its own value, so LiveView brings no change
// (js/src/runtime.js, "An answer that changes nothing"): the widget goes back, once
// nothing newer is pending. An app that keeps no value keeps the person's choice.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const button = (page: Page, group: string, value: string) =>
  page.locator(`[data-moja-id="${group}"] [value="${value}"] button`);
const value = (page: Page, group: string) =>
  page.evaluate(
    (g) => (document.querySelector(`[data-moja-id="${g}"] [data-moja-el]`) as any).value,
    group,
  );
const answers = (page: Page, count: number) =>
  expect(page.locator("#toggle-group-refused-answers")).toHaveText(String(count));
// The same page as an app that has not said `data-moja-controlled`. Every patch
// writes the attribute again, so it is hidden from who asks for it, not removed.
const unsaid = (page: Page) =>
  page.evaluate(() =>
    document.querySelectorAll("[data-moja-controlled]").forEach((el) => {
      el.hasAttribute = (name) =>
        name !== "data-moja-controlled" && Element.prototype.hasAttribute.call(el, name);
    }),
  );

test.beforeEach(async ({ page, gotoExample }) => {
  await gotoExample("toggle_group", "refused");
  await expect.poll(() => value(page, "toggle-group-day")).toEqual(["friday"]);
});

test("one value: the very first press is refused and goes back", async ({ page }) => {
  await button(page, "toggle-group-day", "sunday").click();
  await answers(page, 1);
  await expect.poll(() => value(page, "toggle-group-day")).toEqual(["friday"]);
  await expect(button(page, "toggle-group-day", "friday")).toHaveAttribute("aria-pressed", "true");
  await expect(button(page, "toggle-group-day", "sunday")).toHaveAttribute("aria-pressed", "false");
  await button(page, "toggle-group-day", "saturday").click();
  await expect(page.locator("#toggle-group-day-value")).toHaveText("saturday");
  expect(await value(page, "toggle-group-day")).toEqual(["saturday"]);
});

test("several values: the third is refused and goes back", async ({ page }) => {
  await button(page, "toggle-group-extras", "card").click();
  await answers(page, 1);
  await button(page, "toggle-group-extras", "ribbon").click();
  await answers(page, 2);
  await expect.poll(() => value(page, "toggle-group-extras")).toEqual(["wrapping", "card"]);
  await expect(page.locator("#toggle-group-extras-value")).toHaveText("wrapping, card");
});

test("a refusal does not touch a newer press that still waits", async ({ page }) => {
  // Looked at in the page, at the moment the refusal of "sunday" is in.
  const seen = await page.evaluate(async () => {
    (window as any).liveSocket.enableLatencySim(300);
    const box = document.querySelector('[data-moja-id="toggle-group-day"]')!;
    const press = (v: string) =>
      box.querySelector<HTMLElement>(`[value="${v}"] button`)!.click();
    const count = document.querySelector("#toggle-group-refused-answers")!;
    press("sunday");
    press("saturday");
    return new Promise((done) => {
      const watch = new MutationObserver(() => {
        if (count.textContent!.trim() !== "1") return;
        watch.disconnect();
        setTimeout(() => done((box.querySelector("[data-moja-el]") as any).value));
      });
      watch.observe(count, { childList: true, characterData: true, subtree: true });
    });
  });
  expect(seen).toEqual(["saturday"]);
  await answers(page, 2);
  await expect(page.locator("#toggle-group-day-value")).toHaveText("saturday");
  expect(await value(page, "toggle-group-day")).toEqual(["saturday"]);
});

test("without the mark: refused after the server has kept a press", async ({ page }) => {
  await unsaid(page);
  await button(page, "toggle-group-day", "saturday").click();
  await expect(page.locator("#toggle-group-day-value")).toHaveText("saturday");
  await button(page, "toggle-group-day", "sunday").click();
  await answers(page, 2);
  await expect.poll(() => value(page, "toggle-group-day")).toEqual(["saturday"]);
});

test("without the mark: an app that keeps no value keeps the choice", async ({
  page,
  serverTickWhileOpen,
}) => {
  await unsaid(page);
  await button(page, "toggle-group-day", "sunday").click();
  await answers(page, 1);
  await serverTickWhileOpen(page, { ticks: 2 });
  expect(await value(page, "toggle-group-day")).toEqual(["sunday"]);
});
