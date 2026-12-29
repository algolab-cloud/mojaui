// Gantt (class B): the rows as a tree grid, the time line that scrolls under its head,
// lines between tasks, changes by pointer, touch and keys, a refusal, patches in the
// middle of a move, right-to-left, a narrow page and axe.
import { test, expect, type Page } from "../fixtures/moja";

const row = (page: Page, chart: string, id: string) =>
  page.locator(`#gantt-${chart}-row-${id}`);
const bar = (page: Page, chart: string, id: string) =>
  page.locator(`#gantt-${chart}-bar-${id}`);
const scroller = (page: Page, chart: string) =>
  page.locator(`#gantt-${chart}-scroll`);

async function box(page: Page, chart: string, id: string) {
  const b = await bar(page, chart, id).boundingBox();
  if (!b) throw new Error(`no bar ${id}`);
  return b;
}

/** Presses at a point of a bar and moves by `dx`, without letting go. */
async function pull(page: Page, x: number, y: number, dx: number) {
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + dx / 2, y, { steps: 3 });
  await page.mouse.move(x + dx, y, { steps: 3 });
}

const paths = (page: Page) =>
  page
    .locator("[data-gantt-link] path")
    .evaluateAll((all) => all.map((p) => p.getAttribute("d")));

for (const example of [
  "project",
  "construction",
  "capacity",
  "editable",
  "compact",
  "states",
  "rtl",
])
  test(`no serious axe finding, in both themes: ${example}`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.slow();
    await forEachTheme(async (theme) => {
      await gotoExample("gantt", example, { theme });
      await axeCheck(page);
    });
  });

test("arrows walk the tasks, close and open them, and lines follow", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "project");
  await expect(row(page, "project", "plan")).toHaveAttribute("tabindex", "0");
  await row(page, "project", "plan").focus();
  await page.keyboard.press("ArrowRight");
  await expect(row(page, "project", "ask")).toBeFocused();
  await page.keyboard.press("End");
  await expect(row(page, "project", "open")).toBeFocused();
  await page.keyboard.press("ArrowLeft");
  await expect(row(page, "project", "opening")).toBeFocused();

  const link = page.locator('[data-gantt-link][data-to="shelves"]');
  const before = await link.locator("path").first().getAttribute("d");
  await page.keyboard.press("Home");
  await page.keyboard.press("ArrowLeft");
  await expect(row(page, "project", "plan")).toHaveAttribute(
    "aria-expanded",
    "false",
  );
  await expect(row(page, "project", "ask")).toBeHidden();
  await expect(
    page.locator('[data-gantt-link][data-to="budget"]'),
  ).toBeHidden();
  expect(await link.locator("path").first().getAttribute("d")).not.toBe(before);
  // a line ends in the middle of its bar, also after rows went away
  const head = await link.locator("path").last().boundingBox();
  const shelves = await box(page, "project", "shelves");
  expect(
    Math.abs(head!.y + head!.height / 2 - shelves.y - shelves.height / 2),
  ).toBeLessThan(2);

  await page.keyboard.press("ArrowDown");
  await expect(row(page, "project", "rooms")).toBeFocused();
  // a patch from the server (a choice) leaves it closed
  await page.keyboard.press("Enter");
  await expect(row(page, "project", "rooms")).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(row(page, "project", "ask")).toBeHidden();
});

test("the browser draws the same lines as the server", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "project");
  const drawn = await paths(page);
  const html = await (
    await page.request.get("/examples/gantt/project?locale=en")
  ).text();
  const sent = [...html.matchAll(/ d="(M[^"]+)"/g)]
    .map((m) => m[1])
    .filter((d) => drawn.length && /^M[\d.]+,/.test(d));
  expect(drawn.length).toBeGreaterThan(10);
  const round = (all: (string | null)[]) =>
    all.map((d) => d!.replace(/[\d.]+/g, (n) => String(Math.round(+n))));
  for (const d of round(drawn)) expect(round(sent)).toContain(d);
});

test("the head and the names stay while the time line scrolls", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "construction");
  const box = scroller(page, "construction");
  const name = row(page, "construction", "clear").locator("[data-gantt-names]");
  const before = await name.boundingBox();
  const first = await bar(page, "construction", "clear").boundingBox();
  await box.evaluate((el) => el.scrollTo(200, 40));
  const after = await name.boundingBox();
  expect(after!.x).toBeCloseTo(before!.x, 0);
  expect(after!.y).toBeCloseTo(before!.y - 40, 0);
  expect(
    (await bar(page, "construction", "clear").boundingBox())!.x,
  ).toBeCloseTo(first!.x - 200, 0);
  const head = await box.locator("[role=columnheader]").first().boundingBox();
  const top = await box.boundingBox();
  expect(head!.y).toBeLessThan(top!.y + 56);
  expect(head!.y).toBeGreaterThanOrEqual(top!.y);
});

const choose = async (page: Page, scale: string) => {
  await page.getByRole("button", { name: /^Scale:/ }).click();
  await page.getByRole("menuitemradio", { name: scale, exact: true }).click();
};

async function byDay(page: Page) {
  await choose(page, "Day");
  await expect(page.locator("#gantt-project")).toHaveAttribute(
    "data-day",
    "40",
  );
}

test("no month name and no label beside a bar is cut at an edge", async ({
  page,
  gotoExample,
}) => {
  const cut = () =>
    page.locator("[data-gantt-scroll]").evaluate((box) => {
      const view = box.getBoundingClientRect();
      const names = box.querySelector("[data-gantt-names]")!;
      const start = names.getBoundingClientRect().right;
      return [...box.querySelectorAll("[data-gantt-part], [data-gantt-beside]")]
        .filter((label) => {
          const { left, right } = label.getBoundingClientRect();
          if (getComputedStyle(label).visibility === "hidden") return false;
          if (label.matches("[data-gantt-part]"))
            return left < start - 1 && right > start + 1;
          const bar = label
            .closest("[data-gantt-bar]")!
            .getBoundingClientRect();
          // a bar that is itself cut may lose its label too
          return (
            bar.right < view.right - 8 &&
            left < view.right &&
            right > view.right + 1
          );
        })
        .map((label) => label.textContent!.trim());
    });
  const seen = { cut: 0, flip: 0 };
  for (const example of ["project", "construction"]) {
    await gotoExample("gantt", example);
    // by the day there is enough to scroll for a month to leave
    if (example === "project") await byDay(page);
    await expect.poll(cut).toEqual([]);
    for (const x of [0, 30, 90, 150, 260, 400, 5000]) {
      await scroller(page, example).evaluate((el, x) => (el.scrollLeft = x), x);
      await expect.poll(cut).toEqual([]);
      seen.cut += await page.locator("[data-gantt-part][data-cut]").count();
      seen.flip += await page
        .locator("[data-gantt-beside][data-flip]:visible")
        .count();
    }
  }
  // both happened on the way, so the check above looked at something
  expect(seen.cut).toBeGreaterThan(0);
  expect(seen.flip).toBeGreaterThan(0);
  // at the start of its month the name is back
  await gotoExample("gantt", "project");
  await byDay(page);
  await scroller(page, "project").evaluate((el) => (el.scrollLeft = 0));
  await expect(page.locator("[data-gantt-part]").first()).toBeVisible();
});

test("another scale keeps the same days in view, and Today goes to today", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "project");
  const now = page.locator("#gantt-project [data-gantt-now]");
  await expect(now).toBeInViewport();
  await choose(page, "Day");
  await expect(page.locator("#gantt-project")).toHaveAttribute(
    "data-day",
    "40",
  );
  await expect(now).toBeInViewport();
  await scroller(page, "project").evaluate((el) =>
    el.scrollTo(el.scrollWidth, 0),
  );
  await expect(now).not.toBeInViewport();
  await page.getByRole("button", { name: "Today" }).click();
  await expect(now).toBeInViewport();
});

test("the bar goes one screen of time on and back, and says which months show", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "editable");
  const title = page.locator("#gantt-editable-title");
  const next = page.getByRole("button", { name: "Next" });
  const previous = page.getByRole("button", { name: "Previous" });
  const at = () =>
    scroller(page, "editable").evaluate((el) => Math.round(el.scrollLeft));
  await expect(title).toHaveText("October 2026");
  await expect(previous).toHaveAttribute("aria-disabled", "true");
  const width = await scroller(page, "editable").evaluate(
    (el) =>
      el.clientWidth -
      (el.querySelector("[data-gantt-names]") as HTMLElement).offsetWidth,
  );
  const last = await scroller(page, "editable").evaluate(
    (el) => el.scrollWidth - el.clientWidth,
  );
  const step = Math.min(Math.floor(width / 40) * 40, last);
  await next.click();
  await expect.poll(at).toBe(step);
  await expect(title).toHaveText(/October to November 2026|November 2026/);
  await expect(page.locator("#gantt-editable-shown")).toHaveText(
    await title.innerText(),
  );
  await expect(previous).not.toHaveAttribute("aria-disabled", "true");
  await expect(next).toHaveAttribute("aria-disabled", "true");
  await page.getByRole("button", { name: "Today" }).click();
  await expect(
    page.locator("#gantt-editable [data-gantt-now]"),
  ).toBeInViewport();
});

test("two quick presses go two screens on", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 800, height: 760 });
  await gotoExample("gantt", "project");
  await byDay(page);
  const box = scroller(page, "project");
  await box.evaluate((el) => (el.scrollLeft = 0));
  const [width, last] = await box.evaluate((el) => [
    el.clientWidth -
      (el.querySelector("[data-gantt-names]") as HTMLElement).offsetWidth,
    el.scrollWidth - el.clientWidth,
  ]);
  const step = Math.floor(width / 40) * 40;
  expect(last).toBeGreaterThan(step * 1.5);
  await page.locator("#gantt-project-next").evaluate((el: HTMLElement) => {
    el.click();
    el.click();
  });
  await expect
    .poll(() => box.evaluate((el) => Math.round(el.scrollLeft)))
    .toBe(Math.min(step * 2, last));
});

test("the scale has the focus after its menu, also where a press gives none", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "project");
  await page.evaluate(() =>
    document.addEventListener("mousedown", (e) => e.preventDefault()),
  );
  const button = page.getByRole("button", { name: /^Scale:/ });
  await button.click();
  await expect(page.getByRole("menu")).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(page.getByRole("menu")).toBeHidden();
  await expect(button).toBeFocused();
});

test("a key chooses a scale, not while a bar is held; the menu goes by the arrows", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "project");
  const chart = page.locator("#gantt-project");
  await expect(chart).toHaveAttribute("data-day", "16");
  await page.keyboard.press("d");
  await expect(chart).toHaveAttribute("data-day", "16");
  await row(page, "project", "plan").focus();
  await page.keyboard.press("d");
  await expect(chart).toHaveAttribute("data-day", "40");
  await expect(row(page, "project", "plan")).toBeFocused();
  await page.keyboard.press("q");
  await expect(chart).toHaveAttribute("data-day", "2");

  const button = page.getByRole("button", { name: "Scale: Quarter" });
  await button.focus();
  await page.keyboard.press("Enter");
  const menu = page.getByRole("menu");
  await expect(
    page.getByRole("menuitemradio", { name: "Quarter" }),
  ).toBeFocused();
  // The menu slides in; its place counts once it has arrived.
  await menu.evaluate((el) =>
    Promise.all(el.getAnimations().map((move) => move.finished)),
  );
  const [a, b] = [(await button.boundingBox())!, (await menu.boundingBox())!];
  expect([b.x - a.x, b.y - a.y - a.height].map(Math.round)).toEqual([0, 4]);
  await page.keyboard.press("ArrowDown");
  await expect(page.getByRole("menuitemradio", { name: "Day" })).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(chart).toHaveAttribute("data-day", "16");
  await expect(menu).toBeHidden();
  await expect(page.getByRole("button", { name: "Scale: Week" })).toBeFocused();
});

test("the arrows of the bar say their name, and Escape hides it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "editable");
  const hint = page.locator("#gantt-editable-hint");
  await page.getByRole("button", { name: "Next" }).hover();
  await expect(hint).toBeVisible();
  await expect(hint).toHaveText("Next");
  await page.keyboard.press("Escape");
  await expect(hint).toBeHidden();
});

test("a bar is moved, stretched and filled with the pointer", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("gantt", "editable");
  const shop = bar(page, "editable", "shop");
  const was = await box(page, "editable", "shop");
  const middle = was.y + was.height / 2;
  const count = await pushCount(page);

  await pull(page, was.x + was.width / 2, middle, 83);
  await expect(page.locator("#gantt-editable-dates")).toHaveText(
    "Oct 14, 2026 to Oct 18, 2026",
  );
  await page.mouse.up();
  await expect(shop).toHaveAttribute("data-start", "2026-10-14");
  await expect(shop).toHaveAttribute("data-end", "2026-10-18");
  await expect(page.locator("#gantt-editable-status")).toHaveText(
    /^Buy the food saved\./,
  );
  expect((await pushCount(page)) - count).toBe(1);
  await expect
    .poll(async () =>
      Math.round((await box(page, "editable", "shop")).x - was.x),
    )
    .toBe(80);

  await pull(page, was.x + 80 + was.width - 2, middle, -80);
  await page.mouse.up();
  await expect(shop).toHaveAttribute("data-end", "2026-10-16");
  await pull(page, was.x + 82, middle, -120);
  await page.mouse.up();
  await expect(shop).toHaveAttribute("data-start", "2026-10-11");

  await expect
    .poll(async () => Math.round((await box(page, "editable", "shop")).width))
    .toBe(240);
  await shop.hover();
  const grip = await shop.locator("[data-grip=progress]").boundingBox();
  await pull(page, grip!.x + grip!.width / 2, grip!.y + grip!.height - 2, 60);
  await page.mouse.up();
  await expect(shop).toHaveAttribute("data-progress", "75");
  await expect(page.locator("#gantt-editable-dates")).toBeHidden();
});

test("a refused change goes back, and says so", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "editable");
  const was = await box(page, "editable", "cook");
  const view = (await scroller(page, "editable").boundingBox())!;
  const middle = was.x + was.width / 2;
  await pull(
    page,
    middle,
    was.y + was.height / 2,
    view.x + view.width - 10 - middle,
  );
  // held near the edge, the time line scrolls under it
  await expect(page.locator("#gantt-editable-dates")).toContainText("Nov");
  await page.mouse.up();
  await expect(page.locator("#gantt-editable-note")).toContainText(
    "It went back",
  );
  await expect(page.locator("#gantt-editable-status")).toHaveText(
    "Cook was not changed.",
  );
  const cook = bar(page, "editable", "cook");
  await expect(cook).toHaveAttribute("data-start", "2026-10-19");
  await expect
    .poll(() =>
      cook.evaluate(
        (el) => parseFloat(getComputedStyle(el).insetInlineStart) / 40,
      ),
    )
    .toBe(17);
});

test("Escape puts a dragged bar back and sends nothing", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("gantt", "editable");
  const was = await box(page, "editable", "shop");
  const count = await pushCount(page);
  await pull(page, was.x + 100, was.y + 12, 80);
  await page.keyboard.press("Escape");
  await expect(page.locator("#gantt-editable-status")).toHaveText(
    "Buy the food is back as it was.",
  );
  await page.mouse.up();
  await expect
    .poll(async () => Math.round((await box(page, "editable", "shop")).x))
    .toBe(Math.round(was.x));
  expect((await pushCount(page)) - count).toBe(0);
});

test("a held bar stays in the hand while the server changes the page", async ({
  page,
  gotoExample,
  serverTickWhileOpen,
}) => {
  await gotoExample("gantt", "editable");
  const was = await box(page, "editable", "shop");
  await pull(page, was.x + 100, was.y + 12, 80);
  await page
    .locator("#gantt-editable-add")
    .evaluate((el: HTMLElement) => el.click());
  await expect(row(page, "editable", "extra")).toBeVisible();
  await serverTickWhileOpen(page, { ticks: 2 });
  expect(Math.round((await box(page, "editable", "shop")).x - was.x)).toBe(80);
  await expect(page.locator("#gantt-editable-dates")).toBeVisible();
  await page.mouse.move(was.x + 100 + 120, was.y + 12);
  await page.mouse.up();
  await expect(bar(page, "editable", "shop")).toHaveAttribute(
    "data-start",
    "2026-10-15",
  );
});

test("keys pick a bar up, change it and put it down", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "editable");
  const shop = bar(page, "editable", "shop");
  const status = page.locator("#gantt-editable-status");
  await row(page, "editable", "menu").focus();
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Tab");
  await expect(shop).toBeFocused();
  await page.keyboard.press("Space");
  await expect(status).toHaveText(
    "Buy the food picked up. Oct 12, 2026 to Oct 16, 2026.",
  );
  await page.keyboard.press("ArrowRight");
  await expect(status).toHaveText("Oct 13, 2026 to Oct 17, 2026");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(status).toHaveText("Oct 13, 2026 to Oct 18, 2026");
  await page.keyboard.press("Alt+ArrowLeft");
  await expect(status).toHaveText("Oct 12, 2026 to Oct 18, 2026");
  await page.keyboard.press("ArrowUp");
  await expect(status).toHaveText("55% done");
  await page.keyboard.press("Space");
  await expect(shop).toHaveAttribute("data-end", "2026-10-18");
  await expect(shop).toHaveAttribute("data-progress", "55");
  await expect(shop).toBeFocused();

  await page.keyboard.press("Enter");
  await page.keyboard.press("ArrowLeft");
  await page.keyboard.press("Escape");
  await expect(status).toHaveText("Buy the food is back as it was.");
  await expect(shop).toHaveAttribute("data-start", "2026-10-12");
  // what is locked has no button
  await expect(bar(page, "editable", "hall")).not.toHaveAttribute(
    "role",
    "button",
  );
});

test("a line turns into a warning while a bar is moved too early", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "editable");
  const link = page.locator('[data-gantt-link][data-to="shop"]');
  await expect(link).not.toHaveAttribute("data-conflict");
  const was = await box(page, "editable", "shop");
  await pull(page, was.x + 100, was.y + 12, -160);
  await expect(link).toHaveAttribute("data-conflict");
  await page.mouse.up();
  await expect(
    row(page, "editable", "shop").locator("[data-gantt-names]"),
  ).toContainText("Buy the food");
  await expect(
    row(page, "editable", "shop").locator("[title*='Starts before']"),
  ).toBeVisible();
});

test("a tooltip on hover, and Escape hides it", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "project");
  const tip = page.locator("#gantt-project-bar-paint-tip");
  await expect(tip).toBeHidden();
  await bar(page, "project", "paint").hover();
  await expect(tip).toBeVisible();
  await expect(tip).toContainText("40% done, after Go-ahead");
  await page.keyboard.press("Escape");
  await expect(tip).toBeHidden();
});

test("right to left: time and keys run the other way", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("gantt", "rtl");
  const dig = await box(page, "rtl", "dig");
  const plant = await box(page, "rtl", "plant");
  expect(plant.x).toBeLessThan(dig.x);
  await pull(page, dig.x + dig.width / 2, dig.y + 12, -32);
  await page.mouse.up();
  await expect(bar(page, "rtl", "dig")).toHaveAttribute(
    "data-start",
    "2026-10-07",
  );
  await bar(page, "rtl", "dig").focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Space");
  await expect(bar(page, "rtl", "dig")).toHaveAttribute(
    "data-start",
    "2026-10-06",
  );
  const head = await page
    .locator('[data-gantt-link][data-to="plant"] path')
    .last()
    .boundingBox();
  const now = await box(page, "rtl", "plant");
  expect(Math.abs(head!.x - now.x - now.width)).toBeLessThan(3);
});

test.describe("on a phone", () => {
  test.use({ viewport: { width: 390, height: 800 } });

  test("a list with the dates in words", async ({
    page,
    gotoExample,
    axeCheck,
  }) => {
    await gotoExample("gantt", "project");
    const ask = row(page, "project", "ask");
    await expect(bar(page, "project", "ask")).toBeHidden();
    await expect(ask).toContainText("Sep 28 – Oct 6, 100% done");
    await expect(
      row(page, "project", "shelves")
        .locator("[data-gantt-names]")
        .getByText(/^Starts before/),
    ).toBeVisible();
    expect(
      await scroller(page, "project").evaluate(
        (el) => el.scrollWidth - el.clientWidth,
      ),
    ).toBeLessThanOrEqual(0);
    await axeCheck(page);
  });

  test("or the time line, with room for it", async ({ page, gotoExample }) => {
    await gotoExample("gantt", "editable");
    await expect(bar(page, "editable", "menu")).toBeVisible();
    const names = await row(page, "editable", "menu")
      .locator("[data-gantt-names]")
      .boundingBox();
    expect(names!.width).toBeLessThan(130);
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(390);
  });
});

test.describe("by touch", () => {
  test("a short press takes hold; a swipe does not", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("gantt", "editable");
    const was = await box(page, "editable", "shop");
    const [x, y] = [was.x + 100, was.y + 12];
    const send = (type: string, dx: number) =>
      bar(page, "editable", "shop").evaluate(
        (el, [type, x, y]) =>
          el.dispatchEvent(
            new PointerEvent(type as string, {
              bubbles: true,
              isPrimary: true,
              pointerId: 7,
              pointerType: "touch",
              button: 0,
              clientX: x as number,
              clientY: y as number,
            }),
          ),
        [type, x + dx, y] as const,
      );
    // All at once, so that a busy machine does not make it a long press.
    await bar(page, "editable", "shop").evaluate(
      (el, [x, y]) => {
        for (const [type, dx] of [
          ["pointerdown", 0],
          ["pointermove", 40],
          ["pointermove", 80],
          ["pointerup", 80],
        ] as const)
          el.dispatchEvent(
            new PointerEvent(type, {
              bubbles: true,
              isPrimary: true,
              pointerId: 7,
              pointerType: "touch",
              button: 0,
              clientX: x + dx,
              clientY: y,
            }),
          );
      },
      [x, y] as const,
    );
    await expect(page.locator("#gantt-editable")).not.toHaveAttribute(
      "data-moving",
    );
    await expect(bar(page, "editable", "shop")).toHaveAttribute(
      "data-start",
      "2026-10-12",
    );

    await send("pointerdown", 0);
    await expect(page.locator("#gantt-editable")).toHaveAttribute(
      "data-moving",
    );
    await send("pointermove", 40);
    await send("pointerup", 40);
    await expect(bar(page, "editable", "shop")).toHaveAttribute(
      "data-start",
      "2026-10-13",
    );
  });

  test("a bar ends where it is let go, also with no move before it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("gantt", "editable");
    await bar(page, "editable", "shop")
      .locator("[data-grip=end]")
      .evaluate((el) => {
        const { x, y } = el.getBoundingClientRect();
        const send = (type: string, dx: number) =>
          el.dispatchEvent(
            new PointerEvent(type, {
              bubbles: true,
              isPrimary: true,
              pointerId: 7,
              pointerType: "touch",
              clientX: x + dx,
              clientY: y,
            }),
          );
        send("pointerdown", 0);
        send("pointermove", 40);
        send("pointerup", 120);
      });
    await expect(bar(page, "editable", "shop")).toHaveAttribute(
      "data-end",
      "2026-10-19",
    );
  });
});
