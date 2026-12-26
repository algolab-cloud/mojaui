// Proves the fixtures in fixtures/moja.ts. The navigation, reconnect and axe
// tests run on the docs home page; the geometry tests run on small pages set
// with page.setContent, so they need nothing from the docs app.
import { test, expect, inContainer, staticBase } from "../fixtures/moja";

const CONNECTED = "[data-phx-main].phx-connected";

test.describe("navigation and the socket", () => {
  test("gotoPage waits for the LiveView to connect", async ({
    page,
    gotoPage,
  }) => {
    await gotoPage("/");
    await expect(page.locator(CONNECTED)).toBeVisible();
  });

  test("reconnect drops the socket and connects again", async ({
    page,
    gotoPage,
    reconnect,
  }) => {
    await gotoPage("/");

    // Record every connected/disconnected change of the main LiveView, to
    // prove the socket really went down in between.
    await page.evaluate(() => {
      const main = document.querySelector("[data-phx-main]")!;
      const seen: string[] = [];
      (window as any).__seen = seen;
      new MutationObserver(() => {
        seen.push(main.classList.contains("phx-connected") ? "up" : "down");
      }).observe(main, { attributes: true, attributeFilter: ["class"] });
    });

    await reconnect(page);

    await expect(page.locator(CONNECTED)).toBeVisible();
    const seen: string[] = await page.evaluate(() => (window as any).__seen);
    expect(seen).toContain("down");
    expect(seen.at(-1)).toBe("up");
    expect(
      await page.evaluate(() => (window as any).liveSocket.isConnected()),
    ).toBe(true);
  });

  // On a busy machine the WebSocket may open or answer too late, and Phoenix
  // then carries on over long polling. The ticks still arrive, so they count.
  test("server ticks and pushes count over long polling too", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    pushCount,
  }) => {
    test.skip(staticBase !== undefined, "no socket leaves that page");
    await page.addInitScript(() =>
      sessionStorage.setItem("phx:fallback:LongPoll", "true"),
    );
    await gotoExample("rating", "server_value");
    expect(
      await page.evaluate(
        () => (window as any).liveSocket.socket.transport.name,
      ),
    ).toMatch(/LongPoll/);
    await serverTickWhileOpen(page);
    const before = await pushCount(page);
    await page.locator("#example-set").click();
    await expect(page.locator("#example-score-4")).toBeChecked();
    expect(await pushCount(page)).toBe(before + 1);
  });

  test("pushCount reads window.__mojaPushes", async ({
    page,
    gotoPage,
    pushCount,
  }) => {
    await gotoPage("/");
    await page.evaluate(() => ((window as any).__mojaPushes = 3));
    expect(await pushCount(page)).toBe(3);
    await page.evaluate(() => delete (window as any).__mojaPushes);
    await expect(pushCount(page)).rejects.toThrow(/__mojaPushes is not set/);
  });
});

test.describe("axe", () => {
  test("the home page passes axe in both themes", async ({
    page,
    gotoPage,
    axeCheck,
    forEachTheme,
  }) => {
    const themes: string[] = [];
    await forEachTheme(async (theme) => {
      themes.push(theme);
      await gotoPage("/", { theme });
      await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
      if (theme === "dark")
        await expect(page.locator("html")).toHaveClass(/\bdark\b/);
      else await expect(page.locator("html")).not.toHaveClass(/\bdark\b/);
      await axeCheck(page);
    });
    expect(themes).toEqual(["light", "dark"]);
  });

  test("axeCheck fails on a serious finding", async ({ page, axeCheck }) => {
    // An image with no text alternative and a button with no name: both
    // critical in axe.
    await page.setContent(
      `<html lang="en"><head><title>t</title></head><body><main><img src="data:image/gif;base64,R0lGODlhAQABAAAAACw="><button></button></main></body></html>`,
    );
    await expect(axeCheck(page)).rejects.toThrow(/button-name|image-alt/);
  });
});

// A trigger at (20, 20), 200 × 36, and a popup whose box is set per test.
async function geometryPage(
  page,
  popupStyle: string,
  opts: { dir?: "ltr" | "rtl" } = {},
) {
  await page.setContent(`
    <html lang="en" dir="${opts.dir ?? "ltr"}"><body style="margin:0">
      <button id="trigger" style="position:absolute; inset-inline-start:20px; top:20px; width:200px; height:36px; box-sizing:border-box; margin:0; padding:0; border:1px solid">Open</button>
      <div id="popup" style="position:absolute; box-sizing:border-box; height:120px; ${popupStyle}">List</div>
      <input id="field" style="position:absolute; left:20px; top:200px; width:200px; height:36px; box-sizing:border-box; margin:0; padding:0; border:1px solid">
      <button id="same" style="position:absolute; left:260px; top:200px; width:200px; height:36px; box-sizing:border-box; margin:0; padding:0; border:1px solid">Same</button>
      <button id="taller" style="position:absolute; left:260px; top:260px; width:200px; height:40px; box-sizing:border-box; margin:0; padding:0; border:1px solid">Taller</button>
      <button id="wider" style="position:absolute; left:20px; top:320px; width:203px; height:36px; box-sizing:border-box; margin:0; padding:0; border:1px solid">Wider</button>
    </body></html>`);
  return { popup: page.locator("#popup"), trigger: page.locator("#trigger") };
}

const fast = { timeout: 300 };

test.describe("expectAligned", () => {
  test("passes for a popup under the trigger, start edges and widths equal", async ({
    page,
    expectAligned,
  }) => {
    const { popup, trigger } = await geometryPage(
      page,
      "left:20px; top:60px; width:200px",
    );
    await expectAligned(popup, trigger, {
      side: "bottom",
      offset: 4,
      matchWidth: true,
      tolerance: 1,
    });
  });

  test("allows ±1 px and no more", async ({ page, expectAligned }) => {
    const { popup, trigger } = await geometryPage(
      page,
      "left:21px; top:61px; width:201px",
    );
    await expectAligned(popup, trigger, { offset: 4, matchWidth: true });

    const off = await geometryPage(page, "left:22px; top:60px; width:200px");
    await expect(
      expectAligned(off.popup, off.trigger, { offset: 4, ...fast }),
    ).rejects.toThrow(/popup start edge: 22\.00, expected 20\.00/);
  });

  test("fails on the wrong offset", async ({ page, expectAligned }) => {
    const { popup, trigger } = await geometryPage(
      page,
      "left:20px; top:64px; width:200px",
    );
    await expect(
      expectAligned(popup, trigger, { offset: 4, ...fast }),
    ).rejects.toThrow(/popup top: 64\.00, expected 60\.00/);
    await expectAligned(popup, trigger, { offset: 8 });
  });

  test("checks the width only with matchWidth", async ({
    page,
    expectAligned,
  }) => {
    const { popup, trigger } = await geometryPage(
      page,
      "left:20px; top:60px; width:260px",
    );
    await expectAligned(popup, trigger, { offset: 4 });
    await expect(
      expectAligned(popup, trigger, { offset: 4, matchWidth: true, ...fast }),
    ).rejects.toThrow(/popup width: 260\.00, expected 200\.00/);
  });

  test("side top: the popup's bottom sits offset above the trigger", async ({
    page,
    expectAligned,
  }) => {
    // trigger top 20 → popup bottom 16 → top -104 with height 120
    const { popup, trigger } = await geometryPage(
      page,
      "left:20px; top:-104px; width:200px",
    );
    await expectAligned(popup, trigger, { side: "top", offset: 4 });
    await expect(
      expectAligned(popup, trigger, { side: "bottom", ...fast }),
    ).rejects.toThrow(/popup top/);
  });

  test("in rtl the start edge is the right edge", async ({
    page,
    expectAligned,
  }) => {
    // The trigger sits 20 px from the right; a narrower popup shares its right edge.
    const { popup, trigger } = await geometryPage(
      page,
      "inset-inline-start:20px; top:60px; width:150px",
      {
        dir: "rtl",
      },
    );
    await expectAligned(popup, trigger, { offset: 4 });
    await expect(
      expectAligned(popup, trigger, { offset: 4, align: "end", ...fast }),
    ).rejects.toThrow(/popup end edge/);
  });

  test("waits for a popup that is still moving into place", async ({
    page,
    expectAligned,
  }) => {
    const { popup, trigger } = await geometryPage(
      page,
      "left:20px; top:90px; width:200px",
    );
    await page.evaluate(() =>
      setTimeout(
        () =>
          ((document.getElementById("popup") as HTMLElement).style.top =
            "60px"),
        300,
      ),
    );
    await expectAligned(popup, trigger, { offset: 4, matchWidth: true });
  });
});

test.describe("expectSameBox", () => {
  test("passes for equal boxes, fails on height or width", async ({
    page,
    expectSameBox,
  }) => {
    await geometryPage(page, "left:20px; top:60px; width:200px");
    const field = page.locator("#field");
    await expectSameBox(field, page.locator("#same"));
    await expect(
      expectSameBox(field, page.locator("#taller"), fast),
    ).rejects.toThrow(/height 36 vs 40/);
    await expect(
      expectSameBox(field, page.locator("#wider"), fast),
    ).rejects.toThrow(/width 200 vs 203/);
    await expectSameBox(field, page.locator("#wider"), { tolerance: 3 });
  });
});

test.describe("visual", () => {
  // Runs only in the visual projects (grep @visual), and only in the
  // container: on a Mac the fixture skips it before this body runs.
  test("home page @visual", async ({ page, gotoPage, theme }) => {
    expect(inContainer).toBe(true);
    await gotoPage("/");
    await expect(page.locator("html")).toHaveAttribute("data-theme", theme);
    await expect(page).toHaveScreenshot("home.png", { fullPage: true });
  });
});
