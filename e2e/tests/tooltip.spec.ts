// Tooltip (M1-12): behaviour in three engines. APG "Tooltip" and WCAG 1.4.13:
// shown on hover and on keyboard focus, hoverable, dismissible with Escape,
// persistent. Geometry is shadcn/ui new-york v4's, measured against the real
// registry item (docs/decisions/M1-12-tooltip-arrow.md): the bubble sits 10 px
// from the trigger (sideOffset 0 plus the 10 px arrow) and the arrow's centre is
// 2 px inside the bubble's edge.
import type { Locator, Page } from "@playwright/test";
import { test, expect, corners } from "../fixtures/moja";

// Safari does not Tab to buttons unless "Press Tab to highlight each item" is
// on, so on WebKit (macOS) the same move is Option+Tab. Elsewhere it is Tab.
const tabKey = (browserName: string) =>
  browserName === "webkit" && process.platform === "darwin" ? "Alt+Tab" : "Tab";

const EXAMPLES = ["basic", "sides", "icon_button", "looks"] as const;
const GAP = 10;

const trigger = (page: Page, name: string | RegExp) =>
  page.getByRole("button", { name });
const bubble = (page: Page) => page.locator("ui-tooltip-content");

async function box(l: Locator) {
  const b = await l.boundingBox();
  if (!b) throw new Error("no box");
  return b;
}

test.describe("shown on hover and on keyboard focus", () => {
  test("hover shows the bubble, leaving hides it", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tooltip", "basic");
    const button = trigger(page, "Hover here");
    await expect(bubble(page)).toBeHidden();

    await button.hover();
    await expect(bubble(page)).toBeVisible();
    await expect(bubble(page)).toHaveText("Add to library");
    await expect(bubble(page)).toHaveAttribute("role", "tooltip");

    await page.mouse.move(5, 400);
    await expect(bubble(page)).toBeHidden();
  });

  test("Tab to the trigger shows it, with aria-describedby naming the content", async ({
    browserName,
    page,
    gotoExample,
  }) => {
    await gotoExample("tooltip", "basic");
    const button = trigger(page, "Hover here");

    // The content is in the page from the start and already described.
    const id = await bubble(page).getAttribute("id");
    expect(id).toBeTruthy();
    await expect(button).toHaveAttribute("aria-describedby", id!);

    await page.keyboard.press(tabKey(browserName));
    await expect(button).toBeFocused();
    await expect(bubble(page)).toBeVisible();
  });

  test("Escape hides it and focus stays on the trigger", async ({
    browserName,
    page,
    gotoExample,
  }) => {
    await gotoExample("tooltip", "basic");
    const button = trigger(page, "Hover here");

    await page.keyboard.press(tabKey(browserName));
    await expect(bubble(page)).toBeVisible();

    await page.keyboard.press("Escape");
    await expect(bubble(page)).toBeHidden();
    await expect(button).toBeFocused();

    // It can be shown again by moving the pointer onto the trigger.
    await page.mouse.move(5, 400);
    await button.hover();
    await expect(bubble(page)).toBeVisible();
  });

  test("hovering the bubble keeps it shown (WCAG 1.4.13, hoverable)", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tooltip", "basic");
    await trigger(page, "Hover here").hover();
    await expect(bubble(page)).toBeVisible();

    const b = await box(bubble(page));
    // Move onto the bubble in steps, so the pointer crosses the 10 px gap.
    await page.mouse.move(b.x + b.width / 2, b.y + b.height / 2, { steps: 12 });
    await page.waitForTimeout(400);
    await expect(bubble(page)).toBeVisible();

    await page.mouse.move(5, 400, { steps: 4 });
    await expect(bubble(page)).toBeHidden();
  });
});

test.describe("an icon-only button", () => {
  test("the tooltip names it once, and shows on hover and focus", async ({
    browserName,
    page,
    gotoExample,
  }) => {
    await gotoExample("tooltip", "icon_button");
    const add = trigger(page, "Add item");
    await expect(add).toHaveCount(1);
    // type="label": the content is the name, so the button's own aria-label
    // and the tooltip say the same words and a screen reader hears them once.
    const label = page.locator("ui-tooltip-content", { hasText: "Add item" });
    const id = await label.getAttribute("id");
    await expect(add).toHaveAttribute("aria-labelledby", id!);
    await expect(add).not.toHaveAttribute("aria-describedby", /./);

    await add.hover();
    await expect(label).toBeVisible();
    await page.mouse.move(5, 400);
    await expect(label).toBeHidden();

    await page.keyboard.press(tabKey(browserName));
    await page.keyboard.press(tabKey(browserName));
    await expect(trigger(page, "Copy link")).toBeFocused();
    await expect(
      page.locator("ui-tooltip-content", { hasText: "Copy link" }),
    ).toBeVisible();
  });
});

test.describe("shapes (shadcn/ui new-york v4)", () => {
  test("the bubble and the arrow have shadcn's colours and radii", async ({
    page,
    gotoExample,
    theme,
  }) => {
    await gotoExample("tooltip", "basic", { theme });
    await trigger(page, "Hover here").hover();
    await expect(bubble(page)).toBeVisible();

    const style = await page.evaluate(() => {
      const c = document.querySelector("ui-tooltip-content")!;
      const a = document.querySelector("ui-tooltip-arrow")!;
      const probe = document.createElement("div");
      document.body.append(probe);
      const colour = (v: string) => {
        probe.style.backgroundColor = `var(${v})`;
        return getComputedStyle(probe).backgroundColor;
      };
      const out = {
        bg: getComputedStyle(c).backgroundColor,
        fg: getComputedStyle(c).color,
        token: colour("--foreground"),
        tokenText: colour("--background"),
        radius: getComputedStyle(c).borderTopLeftRadius,
        padding: getComputedStyle(c).padding,
        fontSize: getComputedStyle(c).fontSize,
        arrowRadius: getComputedStyle(a).borderTopLeftRadius,
        arrowBg: getComputedStyle(a).backgroundColor,
        arrowW: getComputedStyle(a).width,
        arrowH: getComputedStyle(a).height,
      };
      probe.remove();
      return out;
    });
    expect(style.bg).toBe(style.token);
    expect(style.fg).toBe(style.tokenText);
    expect(style.radius).toBe(corners.md); // rounded-md
    expect(style.padding).toBe("6px 12px"); // py-1.5 px-3
    expect(style.fontSize).toBe("12px"); // text-xs
    expect(style.arrowRadius).toBe(corners.xs); // rounded-xs, in place of rounded-[2px]
    expect(style.arrowBg).toBe(style.token);
    expect([style.arrowW, style.arrowH]).toEqual(["10px", "10px"]); // size-2.5
  });

  test("on top, the bubble is centred 10 px above the trigger, arrow 2 px inside its edge", async ({
    page,
    gotoExample,
    expectAligned,
  }) => {
    await gotoExample("tooltip", "basic");
    const button = trigger(page, "Hover here");
    await button.hover();
    await expect(bubble(page)).toBeVisible();

    await expectAligned(bubble(page), button, {
      side: "top",
      offset: GAP,
      align: "center",
      tolerance: 1,
    });

    // The arrow is a 10 px square turned 45 degrees: its centre is 2 px above
    // the bubble's bottom edge and in the middle of the trigger.
    const b = await box(bubble(page));
    const a = await box(page.locator("ui-tooltip-arrow"));
    const t = await box(button);
    expect(Math.abs(a.y + a.height / 2 - (b.y + b.height - 2))).toBeLessThan(1);
    expect(Math.abs(a.x + a.width / 2 - (t.x + t.width / 2))).toBeLessThan(1.5);
  });

  test("each side puts the bubble 10 px away, centred, with the arrow facing the trigger", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("tooltip", "sides");
    for (const side of ["top", "right", "bottom", "left"] as const) {
      const label = page.getByRole("button", {
        name: side[0].toUpperCase() + side.slice(1),
        exact: true,
      });
      await page.mouse.move(2, 2);
      await expect(bubble(page).first()).toBeHidden();
      await label.hover();
      const shown = page.locator("ui-tooltip-content[data-open]");
      await expect(shown).toHaveCount(1);
      await expect(shown).toHaveAttribute("data-side", side);
      await expect(page.locator("ui-tooltip-arrow[data-open]")).toHaveAttribute(
        "data-side",
        side,
      );

      await expect
        .poll(
          async () => {
            const b = await box(shown);
            const t = await box(label);
            const a = await box(page.locator("ui-tooltip-arrow[data-open]"));
            const bc = { x: b.x + b.width / 2, y: b.y + b.height / 2 };
            const tc = { x: t.x + t.width / 2, y: t.y + t.height / 2 };
            const gap =
              side === "top"
                ? t.y - (b.y + b.height)
                : side === "bottom"
                  ? b.y - (t.y + t.height)
                  : side === "left"
                    ? t.x - (b.x + b.width)
                    : b.x - (t.x + t.width);
            const across =
              side === "top" || side === "bottom"
                ? Math.abs(bc.x - tc.x)
                : Math.abs(bc.y - tc.y);
            // Arrow centre, measured from the bubble's edge that faces the trigger.
            const edge =
              side === "top"
                ? b.y + b.height - (a.y + a.height / 2)
                : side === "bottom"
                  ? a.y + a.height / 2 - b.y
                  : side === "left"
                    ? b.x + b.width - (a.x + a.width / 2)
                    : a.x + a.width / 2 - b.x;
            return {
              gap: Math.round(gap),
              centred: across < 1.5,
              arrowInside: Math.round(edge),
            };
          },
          { message: `side ${side}`, timeout: 5_000 },
        )
        .toEqual({ gap: GAP, centred: true, arrowInside: 2 });
    }
  });
});

test.describe("the server and the socket", () => {
  test("stays shown across server patches, and a hint sends nothing to the server", async ({
    page,
    gotoExample,
    serverTickWhileOpen,
    pushCount,
  }) => {
    await gotoExample("tooltip", "basic");
    const before = await pushCount(page);
    await trigger(page, "Hover here").hover();
    await expect(bubble(page)).toBeVisible();

    await serverTickWhileOpen(page, { ticks: 2 });
    await expect(bubble(page)).toBeVisible();
    await expect(trigger(page, "Hover here")).toHaveAttribute(
      "aria-describedby",
      /.+/,
    );
    expect(await pushCount(page)).toBe(before);
  });

  test("still works after a reconnect", async ({
    browserName,
    page,
    gotoExample,
    reconnect,
  }) => {
    await gotoExample("tooltip", "basic");
    await reconnect(page);
    const button = trigger(page, "Hover here");
    await expect(button).toHaveAttribute("aria-describedby", /.+/);
    await button.hover();
    await expect(bubble(page)).toBeVisible();
    await page.mouse.move(5, 400);
    await expect(bubble(page)).toBeHidden();
    await page.keyboard.press(tabKey(browserName));
    await expect(bubble(page)).toBeVisible();
  });
});

test.describe("Kiswahili", () => {
  test("the hint reads in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("tooltip", "basic", { locale: "sw" });
    const button = trigger(page, "Elea hapa juu");
    await button.hover();
    await expect(bubble(page)).toHaveText("Ongeza kwenye maktaba");
  });
});

test.describe("accessibility", () => {
  for (const example of EXAMPLES) {
    test(`axe: ${example}, hidden and shown, both themes`, async ({
      browserName,
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("tooltip", example, { theme });
        // Hidden.
        await expect(bubble(page).first()).toBeHidden();
        await axeCheck(page);

        // Shown: focus the first trigger from the keyboard.
        await page.keyboard.press(tabKey(browserName));
        await expect(page.locator("ui-tooltip-content[data-open]")).toHaveCount(
          1,
        );
        const shown = page.locator("ui-tooltip-content[data-open]");
        await expect(shown).toBeVisible();
        // Axe reads the colours as they are on screen: wait for the 150 ms fade-in.
        await expect(shown).toHaveCSS("opacity", "1");
        await expect(shown).not.toHaveAttribute("data-starting-style", /.*/);
        await axeCheck(page);
      });
    });
  }
});

test("a tooltip with no arrow sits closer, in the colours of a menu", async ({
  browserName,
  page,
  gotoExample,
}) => {
  await gotoExample("tooltip", "looks");
  const button = trigger(page, "Long");
  // the keyboard opens it, and it is the third one
  for (let n = 0; n < 3; n++) await page.keyboard.press(tabKey(browserName));
  await expect(button).toBeFocused();
  const tip = page.getByText("Orders you place today keep the old price.");
  await expect(tip).toBeVisible();
  await expect
    .poll(async () => {
      const [t, b] = [await box(tip), await box(button)];
      return Math.round(b.y - (t.y + t.height));
    })
    .toBe(4);
});
