/**
 * mojaui's Playwright fixtures: the harness every browser test uses.
 *
 *     import { test, expect } from "../fixtures/moja";
 *
 *     test("opens from the keyboard", async ({ page, gotoExample, axeCheck, forEachTheme }) => {
 *       await forEachTheme(async (theme) => {
 *         await gotoExample("select", "basic", { theme });
 *         await axeCheck(page);
 *       });
 *     });
 *
 * Every helper is a fixture of `test` and is also exported as a plain
 * function, for use outside a test body (a helper module, `beforeEach`).
 *
 * Navigation
 *   - `gotoExample(component, example, { theme, locale })` opens
 *     `/examples/<component>/<example>?theme=…&locale=…` and waits until the
 *     LiveView is connected (`[data-phx-main].phx-connected`). `theme`
 *     defaults to the project's theme (light, or dark in a `visual-dark-*`
 *     project); `locale` defaults to `en`.
 *   - `gotoPage(path, { theme, locale })` does the same for any docs path
 *     (`/`, `/components/select`).
 *   The theme is applied three ways, so it holds on every page: the
 *   `theme` query parameter (read by the example routes), the browser's
 *   colour scheme, and `.dark` plus `data-theme` on `<html>`.
 *
 * Accessibility
 *   - `axeCheck(page)` runs axe-core with the WCAG 2.0, 2.1 and 2.2 A and AA
 *     rules and fails on any serious or critical finding, listing each one with
 *     its target. Run it on every example in both themes (CONVENTIONS.md 5.4).
 *   - `forEachTheme(fn)` calls `fn("light")`, then `fn("dark")`, each in its
 *     own `test.step`.
 *
 * Server state
 *   - `reconnect(page)` drops the LiveView socket (`liveSocket.disconnect()`),
 *     waits until the page shows it is disconnected, connects again and waits
 *     for `.phx-connected`. Use it to prove that a value or an open state
 *     survives a reconnect.
 *   - `pushCount(page)` reads `window.__mojaPushes`, the count of events the
 *     page has pushed to the server, which the docs app's example layout keeps.
 *     Read it before and after a server-set value: no change means no echo. It
 *     throws on a page that does not keep the count.
 *   - `serverTickWhileOpen(page, { ticks = 2 })` waits until the server has
 *     sent two more LiveView diffs (the example's one-second tick, `tick?/0`)
 *     than when it was called. Assert the widget is still open after it: that
 *     is "open across a server patch". It counts `diff` messages on the
 *     LiveView socket, WebSocket or long polling, so it needs no help from the page.
 *
 * Geometry (shape checks against shadcn/ui)
 *   - `expectAligned(popup, trigger, { side, offset, matchWidth, align, tolerance })`
 *     checks where a popup sits against its trigger, within `tolerance` px
 *     (default 1):
 *       * `side: "bottom"` (default): popup top = trigger bottom + `offset`;
 *         `side: "top"`: popup bottom = trigger top − `offset`;
 *       * `align: "start"` (default): the popup's start edge = the trigger's
 *         start edge (the left edge, or the right edge when the trigger is in
 *         `dir="rtl"`); `"end"` and `"center"` are also accepted;
 *       * `matchWidth: true`: popup width = trigger width.
 *     `offset` defaults to 4 (shadcn's `sideOffset={4}`). It retries until the
 *     popup has settled (open animations), up to `timeout` (default 5000 ms).
 *     Example: `await expectAligned(listbox, trigger, { side: "bottom", offset: 4, matchWidth: true })`.
 *   - `expectSameBox(a, b, { tolerance })` checks that two elements have the
 *     same width and height, within `tolerance` px (default 1). Use it to put a
 *     select trigger beside an input, or a button beside an input, and prove
 *     they line up as shadcn's do.
 *   Both measure the element's border box with `boundingBox()`, as rendered,
 *   transforms included.
 *
 * Visual projects (`visual-light-1440`, `visual-dark-1440`, `visual-light-390`,
 * `visual-dark-390`) run only tests tagged `@visual`, only in Chromium, and only
 * inside the Playwright container (`scripts/e2e-docker.sh`), because a
 * screenshot made on a Mac never matches one made on Linux (plan 8.6).
 * Elsewhere they are skipped.
 */
import {
  test as base,
  expect,
  type Locator,
  type Page,
  type TestInfo,
} from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

/**
 * The corners of `rounded-xs` to `rounded-xl` with the theme as it ships
 * (`--radius: 0.875rem`), as a browser computes them. Only this place knows the numbers.
 */
export const corners = {
  xs: "5px",
  sm: "8px",
  md: "11.2px",
  lg: "14px",
  xl: "19.6px",
};

export type Theme = "light" | "dark";
export type Locale = "en" | "sw";

export interface GotoOptions {
  theme?: Theme;
  locale?: Locale;
}

export interface AlignOptions {
  side?: "bottom" | "top";
  offset?: number;
  matchWidth?: boolean;
  align?: "start" | "end" | "center";
  tolerance?: number;
  timeout?: number;
}

export interface SameBoxOptions {
  tolerance?: number;
  timeout?: number;
}

/** Set inside the Playwright container by `scripts/e2e-docker.sh`. */
export const inContainer = process.env.MOJA_E2E_CONTAINER === "1";

/**
 * The path beneath which the exported site stands (`/mojaui`), set by
 * `scripts/pages-check.sh`: the same tests then run on the static files. A
 * test says where it goes in the app's words, and `staticPath` in the files'.
 */
export const staticBase = process.env.E2E_STATIC_BASE;

export function staticPath(path: string): string {
  const url = new URL(path, "http://placeholder");
  if (staticBase === undefined || url.host !== "placeholder" || url.pathname.startsWith(`${staticBase}/`)) return path;
  const locale = url.searchParams.get("locale") === "sw" ? "/sw" : "";
  url.searchParams.delete("locale");
  const file = /\.\w+$/.test(url.pathname) || url.pathname.endsWith("/") ? "" : "/";
  return staticBase + locale + url.pathname + file + url.search + url.hash;
}

/** The app's address of a page, wherever the site stands. */
export function appPath(address: string | URL): string {
  const url = new URL(address);
  if (staticBase === undefined) return url.pathname + url.search;
  let path = url.pathname.slice(staticBase.length);
  if (/^\/sw(\/|$)/.test(path)) {
    path = path.slice(3) || "/";
    url.searchParams.set("locale", "sw");
  }
  if (path.length > 1) path = path.replace(/\/$/, "");
  // A theme has an address of its own there too, but no file: the page goes by `preset`.
  const preset = url.searchParams.get("preset");
  if (path === "/themes" && preset) {
    path += `/${preset}`;
    url.searchParams.delete("preset");
  }
  return path + url.search;
}

/** `await expect(page).toHaveURL(at(/\/components\/icon$/))`, in the app's words. */
export const at = (wanted: RegExp) => (url: URL) => wanted.test(appPath(url));

const CONNECTED = "[data-phx-main].phx-connected";

/**
 * The Go edition (`playwright.go.config.ts`) has no LiveView to wait for: its page
 * is ready once the widgets on it are defined and the hooks have mounted. Its
 * server speaks only when it is asked, so an example with a tick asks for one
 * each second. There is no socket, so a test of a lost one is skipped.
 */
export const htmx = !!process.env.E2E_HTMX;
const AXE_TAGS = [
  "wcag2a",
  "wcag2aa",
  "wcag21a",
  "wcag21aa",
  "wcag22a",
  "wcag22aa",
];
const BLOCKING = new Set(["serious", "critical"]);

// ---------------------------------------------------------------------------
// Navigation

/** The theme a project asks for: `metadata.theme`, else light. */
export function projectTheme(testInfo: TestInfo): Theme {
  return testInfo.project.metadata?.theme === "dark" ? "dark" : "light";
}

export async function applyTheme(page: Page, theme: Theme): Promise<void> {
  await page.emulateMedia({ colorScheme: theme });
  await page.evaluate((t) => {
    const html = document.documentElement;
    html.classList.toggle("dark", t === "dark");
    html.setAttribute("data-theme", t);
  }, theme);
}

// Longer than the usual 5 s: on a busy machine Firefox in the container may open
// the socket late. No component is judged by this wait, and a page that never
// connects still fails.
export async function waitConnected(page: Page): Promise<void> {
  if (htmx) {
    await page.waitForFunction(
      () =>
        (window as any).__mojaUI?.isReady() &&
        (window as any).mojaHTMX?.ready() &&
        !document.querySelector("[data-moja-el]:not(:defined)"),
    );
    return;
  }
  await expect(page.locator(CONNECTED)).toBeAttached({ timeout: 15_000 });
}

export async function gotoPage(
  page: Page,
  path: string,
  opts: GotoOptions = {},
): Promise<void> {
  const theme = opts.theme ?? "light";
  const url = new URL(path, "http://placeholder");
  url.searchParams.set("theme", theme);
  if (opts.locale) url.searchParams.set("locale", opts.locale);

  await page.emulateMedia({ colorScheme: theme });
  await page.goto(url.pathname + url.search);
  await waitConnected(page);
  await applyTheme(page, theme);
}

export async function gotoExample(
  page: Page,
  component: string,
  example: string,
  opts: GotoOptions = {},
): Promise<void> {
  await gotoPage(page, `/examples/${component}/${example}`, {
    locale: "en",
    ...opts,
  });
}

// ---------------------------------------------------------------------------
// Accessibility

/**
 * Waits until nothing fades or moves any more. A colour half way through a
 * transition has a contrast nobody reads: on a busy machine a button still fades
 * in when the page connects, and a menu's fade starts a moment after it shows.
 * What runs for ever (a spinner) is not waited for.
 */
async function settled(page: Page): Promise<void> {
  await page.evaluate(async () => {
    const until = performance.now() + 3000;
    for (let still = 0; still < 3 && performance.now() < until;) {
      await new Promise((done) => requestAnimationFrame(done));
      const moving = document
        .getAnimations()
        .some(
          (a) =>
            a.playState === "running" &&
            Number.isFinite(a.effect?.getComputedTiming().endTime),
        );
      still = moving ? 0 : still + 1;
    }
  });
}

export async function axeCheck(page: Page, { without = [] as string[] } = {}) {
  await settled(page);
  const results = await new AxeBuilder({ page })
    .withTags(AXE_TAGS)
    .disableRules(without)
    .analyze();
  const blocking = results.violations.filter((v) =>
    BLOCKING.has(v.impact ?? ""),
  );
  const report = blocking
    .map((v) => {
      const targets = v.nodes
        .map((n) => `    ${n.target.join(" ")}`)
        .join("\n");
      return `  [${v.impact}] ${v.id}: ${v.help}\n${targets}`;
    })
    .join("\n");
  expect(
    blocking.map((v) => `${v.impact}: ${v.id}`),
    `axe found serious or critical issues:\n${report}`,
  ).toEqual([]);
  return results;
}

export async function forEachTheme(
  fn: (theme: Theme) => Promise<void>,
): Promise<void> {
  for (const theme of ["light", "dark"] as const) {
    await base.step(`theme: ${theme}`, () => fn(theme));
  }
}

// ---------------------------------------------------------------------------
// Server state

export async function reconnect(page: Page): Promise<void> {
  base.skip(htmx, "the Go edition has no socket to lose");
  await page.evaluate(() => (window as any).liveSocket.disconnect());
  await expect(page.locator(CONNECTED)).toHaveCount(0);
  await page.evaluate(() => (window as any).liveSocket.connect());
  await waitConnected(page);
}

export async function pushCount(page: Page): Promise<number> {
  const count = await page.evaluate(() => (window as any).__mojaPushes);
  if (typeof count !== "number") {
    throw new Error(
      "pushCount: window.__mojaPushes is not set on this page. The docs app's example layout keeps it; open the page with gotoExample.",
    );
  }
  return count;
}

/**
 * Calls `fn` with every message the page's Phoenix sockets receive, over a
 * WebSocket or over long polling: on a busy machine a WebSocket that opens or
 * answers too late (`longPollFallbackMs`) makes Phoenix carry on over long
 * polling, and a listener on WebSocket frames alone then hears nothing more.
 */
export function onServerMessage(page: Page, fn: (raw: string) => void): void {
  if (staticBase !== undefined) return void onPageMessage(page, fn);
  page.on("websocket", (ws) => {
    ws.on("framereceived", ({ payload }) => {
      if (typeof payload === "string") fn(payload);
    });
  });
  page.on("response", async (response) => {
    if (!new URL(response.url()).pathname.endsWith("/longpoll")) return;
    try {
      const { messages = [] } = await response.json();
      for (const raw of messages) if (typeof raw === "string") fn(raw);
    } catch {
      // the page went away before the poll was read
    }
  });
}

// The exported site has its server in the page: Phoenix's own socket tells what it hears.
const heard = new WeakMap<Page, ((raw: string) => void)[]>();
async function onPageMessage(page: Page, fn: (raw: string) => void): Promise<void> {
  if (heard.has(page)) return void heard.get(page)!.push(fn);
  const all = [fn];
  heard.set(page, all);
  await page.exposeFunction("__mojaHeard", (raw: string) => all.forEach((f) => f(raw)));
  await page.addInitScript(() => {
    const w = window as any;
    let socket: any;
    Object.defineProperty(w, "liveSocket", {
      configurable: true,
      get: () => socket,
      set(value) {
        socket = value;
        // As it comes: LiveView's client writes into a message when it has it.
        const decode = socket.socket.decode;
        socket.socket.decode = (raw: any, done: (m: any) => void) =>
          decode(raw, (m) => {
            w.__mojaHeard(JSON.stringify([m.join_ref, m.ref, m.topic, m.event, m.payload]));
            done(m);
          });
      },
    });
  });
}

// LiveView `diff` messages received per page, counted from the socket itself.
const diffFrames = new WeakMap<Page, { count: number }>();

async function trackSocket(page: Page): Promise<void> {
  if (diffFrames.has(page)) return;
  const counter = { count: 0 };
  diffFrames.set(page, counter);
  if (htmx) {
    page.on("requestfinished", (request) => {
      if (new URL(request.url()).pathname.endsWith("/tick")) counter.count += 1;
    });
    return;
  }
  const listen = staticBase === undefined ? onServerMessage : onPageMessage;
  await listen(page, (raw) => {
    try {
      // Phoenix serializer v2: [join_ref, ref, topic, event, payload]
      const msg = JSON.parse(raw);
      if (Array.isArray(msg) && msg[3] === "diff") counter.count += 1;
    } catch {
      // not a Phoenix message
    }
  });
}

/** LiveView diffs the page has received since the test began. */
export function diffCount(page: Page): number {
  const counter = diffFrames.get(page);
  if (!counter)
    throw new Error(
      "diffCount: the socket is not tracked; use the `page` of moja's `test`.",
    );
  return counter.count;
}

export async function serverTickWhileOpen(
  page: Page,
  { ticks = 2, timeout = 10_000 }: { ticks?: number; timeout?: number } = {},
): Promise<void> {
  const start = diffCount(page);
  await expect
    .poll(() => diffCount(page) - start, {
      message: `waiting for ${ticks} server ticks (LiveView diffs)`,
      timeout,
    })
    .toBeGreaterThanOrEqual(ticks);
}

// ---------------------------------------------------------------------------
// Geometry

type Box = { x: number; y: number; width: number; height: number };

async function box(locator: Locator, name: string): Promise<Box> {
  const b = await locator.boundingBox();
  if (!b) throw new Error(`${name} is not visible, so it has no box`);
  return b;
}

// Retries `attempt` until it passes or `timeout` ms have gone by, and always
// completes at least one attempt, so a failure reports the last measurement
// (not a bare timeout) even on a slow engine.
async function settle(
  attempt: () => Promise<void>,
  timeout: number,
): Promise<void> {
  const deadline = Date.now() + timeout;
  const pauses = [50, 100, 250];
  for (let i = 0; ; i++) {
    try {
      return await attempt();
    } catch (error) {
      if (Date.now() >= deadline) throw error;
      await new Promise((r) =>
        setTimeout(r, pauses[Math.min(i, pauses.length - 1)]),
      );
    }
  }
}

const fmt = (b: Box) =>
  `x=${b.x.toFixed(2)} y=${b.y.toFixed(2)} w=${b.width.toFixed(2)} h=${b.height.toFixed(2)}`;

export async function expectAligned(
  popup: Locator,
  trigger: Locator,
  opts: AlignOptions = {},
): Promise<void> {
  const {
    side = "bottom",
    offset = 4,
    matchWidth = false,
    align = "start",
    tolerance = 1,
    timeout = 5_000,
  } = opts;

  await settle(async () => {
    const p = await box(popup, "popup");
    const t = await box(trigger, "trigger");
    const rtl = await trigger.evaluate(
      (el) => getComputedStyle(el).direction === "rtl",
    );
    const problems: string[] = [];
    const check = (what: string, actual: number, wanted: number) => {
      if (Math.abs(actual - wanted) > tolerance) {
        problems.push(
          `${what}: ${actual.toFixed(2)}, expected ${wanted.toFixed(2)} ±${tolerance}`,
        );
      }
    };

    if (side === "bottom") check("popup top", p.y, t.y + t.height + offset);
    else check("popup bottom", p.y + p.height, t.y - offset);

    const left = (b: Box) => b.x;
    const right = (b: Box) => b.x + b.width;
    const startEdge = rtl ? right : left;
    const endEdge = rtl ? left : right;
    if (align === "start")
      check("popup start edge", startEdge(p), startEdge(t));
    else if (align === "end") check("popup end edge", endEdge(p), endEdge(t));
    else check("popup centre", p.x + p.width / 2, t.x + t.width / 2);

    if (matchWidth) check("popup width", p.width, t.width);

    expect(
      problems,
      `popup is not aligned (side=${side}, offset=${offset}, align=${align}${rtl ? ", rtl" : ""})\n` +
        `  trigger ${fmt(t)}\n  popup   ${fmt(p)}\n  ${problems.join("\n  ")}`,
    ).toEqual([]);
  }, timeout);
}

export async function expectSameBox(
  a: Locator,
  b: Locator,
  opts: SameBoxOptions = {},
): Promise<void> {
  const { tolerance = 1, timeout = 5_000 } = opts;
  await settle(async () => {
    const ba = await box(a, "first element");
    const bb = await box(b, "second element");
    const problems: string[] = [];
    if (Math.abs(ba.width - bb.width) > tolerance)
      problems.push(`width ${ba.width} vs ${bb.width}`);
    if (Math.abs(ba.height - bb.height) > tolerance)
      problems.push(`height ${ba.height} vs ${bb.height}`);
    expect(
      problems,
      `boxes differ (±${tolerance}px)\n  a ${fmt(ba)}\n  b ${fmt(bb)}\n  ${problems.join("\n  ")}`,
    ).toEqual([]);
  }, timeout);
}

// ---------------------------------------------------------------------------
// The test object

type MojaFixtures = {
  theme: Theme;
  gotoPage: (path: string, opts?: GotoOptions) => Promise<void>;
  gotoExample: (
    component: string,
    example: string,
    opts?: GotoOptions,
  ) => Promise<void>;
  axeCheck: typeof axeCheck;
  forEachTheme: typeof forEachTheme;
  reconnect: typeof reconnect;
  pushCount: typeof pushCount;
  serverTickWhileOpen: typeof serverTickWhileOpen;
  expectAligned: typeof expectAligned;
  expectSameBox: typeof expectSameBox;
  _visualGuard: void;
  _socketTracker: void;
};

export const test = base.extend<MojaFixtures>({
  page: async ({ page }, use) => {
    if (staticBase !== undefined) {
      const goto = page.goto.bind(page);
      page.goto = (path, options) => goto(staticPath(path), options);
    }
    await use(page);
  },

  // The project's theme: dark in visual-dark-* projects, light elsewhere.
  theme: async ({}, use, testInfo) => use(projectTheme(testInfo)),

  gotoPage: async ({ page, theme }, use) =>
    use((path, opts = {}) => gotoPage(page, path, { theme, ...opts })),

  gotoExample: async ({ page, theme }, use) =>
    use((component, example, opts = {}) =>
      gotoExample(page, component, example, { theme, ...opts }),
    ),

  axeCheck: async ({}, use) => use(axeCheck),
  forEachTheme: async ({}, use) => use(forEachTheme),
  reconnect: async ({}, use) => use(reconnect),
  pushCount: async ({}, use) => use(pushCount),
  serverTickWhileOpen: async ({}, use) => use(serverTickWhileOpen),
  expectAligned: async ({}, use) => use(expectAligned),
  expectSameBox: async ({}, use) => use(expectSameBox),

  // Visual projects run only in the Playwright container (plan 8.6).
  _visualGuard: [
    async ({}, use, testInfo) => {
      testInfo.skip(
        testInfo.project.name.startsWith("visual-") && !inContainer,
        "visual projects run only in the Playwright container: bash scripts/e2e-docker.sh",
      );
      await use();
    },
    { auto: true },
  ],

  // Count LiveView diffs from the first navigation on.
  _socketTracker: [
    async ({ page }, use) => {
      await trackSocket(page);
      await use();
    },
    { auto: true },
  ],
});

export { expect };

/** Waits until an element stands still: something that was let go glides to its place. */
export const still = (el: Locator) =>
  el.evaluate(async (el) => {
    let last = "";
    for (let same = 0, i = 0; same < 3 && i < 120; i++) {
      const { x, y } = el.getBoundingClientRect();
      same = `${x} ${y}` === last ? same + 1 : 0;
      last = `${x} ${y}`;
      await new Promise(requestAnimationFrame);
    }
  });
