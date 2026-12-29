// What a person sees while the script is still on its way. The server's HTML
// shows the value or the placeholder in its place, and nothing that is already
// on the page moves when the script arrives.
import type { Page } from "@playwright/test";
import { test, expect, waitConnected } from "../fixtures/moja";

const EXAMPLES = [
  ["select", "basic"],
  ["select", "filter"],
  ["date_range_filter", "basic"],
  ["toolbar", "basic"],
  ["combobox", "static"],
  ["combobox", "form"],
  ["date_picker", "basic"],
  ["calendar", "basic"],
  ["calendar", "min_max"],
  ["date_input", "basic"],
  ["date_input", "calendar"],
  ["time_input", "basic"],
  ["time_input", "twelve_hour"],
  ["phone_input", "basic"],
  ["number_input", "basic"],
  ["tags_input", "basic"],
  ["password_input", "basic"],
  ["rating", "basic"],
  ["timeline", "basic"],
  ["timeline", "avatars"],
  ["command", "inline"],
  ["command", "dialog"],
  ["tabs", "basic"],
  ["tabs", "live_panel"],
  ["tabs", "server_value"],
  ["tabs", "vertical"],
] as const;

// Here nothing comes late either: what shows with the script was there before.
const COMPLETE = ["command", "tabs"];

type Box = { x: number; y: number; width: number; height: number };

// Every visible text, field and button, by its text or id and its turn.
const boxes = (page: Page) =>
  page.evaluate(() => {
    const root = document.querySelector("#example-root")!;
    const found: Record<string, Box> = {};
    const turns: Record<string, number> = {};
    const add = (name: string, rect: DOMRect) => {
      if (rect.width <= 1) return;
      turns[name] = (turns[name] ?? 0) + 1;
      const { x, y, width, height } = rect;
      found[`${name} (${turns[name]})`] = { x, y, width, height };
    };
    const shown = (el: Element) =>
      el.checkVisibility({ opacityProperty: true, visibilityProperty: true });
    const texts = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    while (texts.nextNode()) {
      const text = texts.currentNode.textContent!.trim();
      // The counter of an example that ticks: a number alone, or after these words.
      if (!text || /^(Server updates: )?\d+$/.test(text)) continue;
      if (!shown(texts.currentNode.parentElement!)) continue;
      const range = document.createRange();
      range.selectNodeContents(texts.currentNode);
      add(`text ${text}`, range.getBoundingClientRect());
    }
    for (const el of root.querySelectorAll(
      "input[id], button[id], textarea[id]",
    ))
      if (shown(el)) add(`#${el.id}`, el.getBoundingClientRect());
    return found;
  });

for (const [name, example] of EXAMPLES)
  for (const dir of ["ltr", "rtl"] as const)
    test(`${name}/${example}: nothing moves when the script arrives (${dir})`, async ({
      page,
    }) => {
      let release = () => {};
      const held = new Promise<void>((resolve) => (release = resolve));
      await page.route(/\.js(\?|$)/, async (route) => {
        await held;
        await route.continue();
      });
      await page.goto(`/examples/${name}/${example}?locale=en&theme=light`, {
        waitUntil: "commit",
      });
      await expect(
        page.locator("#example-root [data-slot], #example-root button").first(),
      ).toBeVisible();
      await page.evaluate((d) => (document.documentElement.dir = d), dir);
      // Not `fonts.ready`, which waits for the scripts in WebKit, nor `fonts.status`, which
      // does in Firefox and is "loaded" before any font has begun: each font by name.
      await page.waitForFunction(() =>
        [
          ...document.querySelectorAll<HTMLLinkElement>(
            'link[rel="stylesheet"]',
          ),
        ].every((link) => link.sheet),
      );
      await page.evaluate(async () => {
        const used = new Set<string>();
        for (const el of document.querySelectorAll(
          "#example-root, #example-root *",
        )) {
          const s = getComputedStyle(el);
          used.add(`${s.fontStyle} ${s.fontWeight} 16px ${s.fontFamily}`);
        }
        await Promise.all([...used].map((font) => document.fonts.load(font)));
      });
      const before = await boxes(page);
      expect(Object.keys(before).length).toBeGreaterThan(0);
      expect(await page.evaluate(() => typeof (window as any).liveSocket)).toBe("undefined");

      release();
      await waitConnected(page);
      // Every part of the page is defined, and the hooks have run.
      await expect(page.locator("#example-root :not(:defined)")).toHaveCount(0);
      const moved = async () => {
        const after = await boxes(page);
        return Object.entries(before)
          .filter(([key, a]) => {
            const b = after[key];
            return (
              !b ||
              (["x", "y", "width", "height"] as const).some(
                (k) => Math.abs(a[k] - b[k]) > 1,
              )
            );
          })
          .map(
            ([key, a]) =>
              `${key}: ${JSON.stringify(a)} -> ${JSON.stringify(after[key])}`,
          );
      };
      await page.evaluate(
        () =>
          new Promise((r) =>
            requestAnimationFrame(() => requestAnimationFrame(r)),
          ),
      );
      expect(await moved()).toEqual([]);
      if (COMPLETE.includes(name)) {
        // The keys of a shortcut are written by the script, at the end of a row.
        const late = Object.keys(await boxes(page)).filter(
          (key) => !(key in before) && !/^text .*(⌘|Ctrl)/.test(key),
        );
        expect(late).toEqual([]);
      }
    });
