// Image cropper (class B): the picture behind the frame by pointer, two fingers, wheel, keys and
// tools; what is uploaded is what the frame showed and what the numbers say.
import { test, expect, type Page } from "../fixtures/moja";
import path from "node:path";

const PHOTO = path.join(__dirname, "../../docs/priv/static/images/photo.webp");
const EXAMPLES = ["avatar", "free", "dialog", "numbers", "looks", "show"];
const root = (page: Page) => page.locator("[data-slot=image-cropper]").first();
const stage = (page: Page) => page.locator("[data-stage]").first();
const pixels = (page: Page) => page.locator("[data-pixels]").first();
const numbers = (page: Page) =>
  page
    .locator("[data-value]")
    .evaluate((el) => JSON.parse((el as HTMLInputElement).value));
const range = (page: Page, name: string) =>
  page.locator(`[data-range=${name}]`).first();
const middle = async (page: Page) => {
  const b = (await stage(page).boundingBox())!;
  return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
};
const drag = async (
  page: Page,
  from: { x: number; y: number },
  dx: number,
  dy: number,
) => {
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(from.x + dx, from.y + dy, { steps: 4 });
  await page.mouse.up();
};
const handle = async (page: Page, edge: string) => {
  const b = (await page
    .locator(`[data-handle=${edge}]`)
    .first()
    .boundingBox())!;
  return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
};
const choose = async (page: Page, file: Parameters<Page["setInputFiles"]>[1]) =>
  page.locator("[data-file]").setInputFiles(file);

for (const example of EXAMPLES) {
  test(`no serious or critical finding: ${example}`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.slow();
    await forEachTheme(async (theme) => {
      await gotoExample("image_cropper", example, { theme });
      if (example === "dialog") {
        await page.getByRole("button", { name: "Edit photo" }).click();
        await expect(pixels(page)).toHaveText("420 × 420 px");
      }
      await axeCheck(page);
    });
  });
}

test("the picture moves behind the frame, and stops at its edge", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "avatar");
  await expect(pixels(page)).not.toBeEmpty();
  await expect(pixels(page)).toHaveText("1067 × 1067 px");
  const picture = page.locator("[data-picture]").first();
  const frame = page.locator("[data-frame]").first();
  const before = (await picture.boundingBox())!;
  await drag(page, await middle(page), 30, 0);
  const after = (await picture.boundingBox())!;
  expect(after.x - before.x).toBeCloseTo(30, 0);
  await drag(page, await middle(page), 400, 60);
  const edge = (await picture.boundingBox())!;
  const box = (await frame.boundingBox())!;
  expect(Math.abs(edge.x - box.x)).toBeLessThan(1.5);
  // It is as high as the picture, so there is no way up or down.
  expect(Math.abs(edge.y - before.y)).toBeLessThan(1);
});

test("the zoom stays between the whole picture and the greatest", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "avatar");
  await expect(pixels(page)).not.toBeEmpty();
  await range(page, "zoom").fill("100");
  await expect(pixels(page)).toHaveText("133 × 133 px");
  await expect(range(page, "zoom")).toHaveAttribute("aria-valuetext", "800%");
  await stage(page).focus();
  await page.keyboard.press("+");
  await expect(pixels(page)).toHaveText("133 × 133 px");
  await page.keyboard.press("-");
  await expect(pixels(page)).toHaveText("147 × 147 px");
  await page.keyboard.press("0");
  await expect(pixels(page)).toHaveText("1067 × 1067 px");
});

test("the sliders wait for the picture", async ({ page, gotoExample }) => {
  let send = () => {};
  const held = new Promise<void>((done) => (send = done));
  await page.route("**/photo.webp", async (route) => {
    await held;
    await route.continue();
  });
  const faults: string[] = [];
  page.on("pageerror", (error) => faults.push(error.message));
  // The page's "load" waits for the picture too.
  await page.addInitScript(() => {
    (window as any).early = setInterval(() => {
      const zoom =
        document.querySelector<HTMLInputElement>("[data-range=zoom]");
      if (!zoom || !document.querySelector("[data-phx-main].phx-connected"))
        return;
      clearInterval((window as any).early);
      zoom.value = "100";
      zoom.dispatchEvent(new Event("input", { bubbles: true }));
      document.documentElement.dataset.early = zoom.value;
    }, 20);
  });
  const opened = gotoExample("image_cropper", "avatar");
  await page.waitForTimeout(1500);
  send();
  await opened;
  await expect(pixels(page)).toHaveText("1067 × 1067 px");
  await expect(page.locator("html")).toHaveAttribute("data-early", "0");
  await expect(range(page, "zoom")).toHaveValue("0");
  await range(page, "zoom").fill("100");
  await expect(pixels(page)).toHaveText("133 × 133 px");
  expect(faults).toEqual([]);
});

test("the wheel zooms at the pointer, but only when the picture has the focus", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "avatar");
  await expect(pixels(page)).not.toBeEmpty();
  const at = await middle(page);
  await page.mouse.move(at.x + 40, at.y);
  await page.mouse.wheel(0, -200);
  await expect(pixels(page)).toHaveText("1067 × 1067 px");
  await stage(page).focus();
  await page.mouse.wheel(0, -200);
  await expect(pixels(page)).not.toHaveText("1067 × 1067 px");
});

test("straightening makes room, and gives it back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "avatar");
  await expect(pixels(page)).not.toBeEmpty();
  await range(page, "straighten").fill("20");
  // cos 20° + sin 20° of the frame fit into the height.
  await expect(pixels(page)).toHaveText("832 × 832 px");
  await expect(page.locator("[data-degrees]")).toHaveText("20°");
  await range(page, "straighten").fill("0");
  await expect(pixels(page)).toHaveText("1067 × 1067 px");
});

test("a side and a corner of the frame are dragged", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "numbers");
  await expect(pixels(page)).not.toBeEmpty();
  await page.getByRole("button", { name: "Free" }).click();
  const before = await numbers(page);
  const frame = (await page.locator("[data-frame]").boundingBox())!;
  const scale = before.width / frame.width;
  await drag(page, await handle(page, "e"), -100, 0);
  await expect
    .poll(async () =>
      Math.abs((await numbers(page)).width - (before.width - 100 * scale)),
    )
    .toBeLessThan(4);
  const now = await numbers(page);
  expect(now.x).toBe(before.x);
  expect(now.height).toBe(before.height);
  await page.waitForTimeout(350);
  await drag(page, await handle(page, "s"), 0, 80);
  const low = async () => {
    const { y, height } = await numbers(page);
    return y + height;
  };
  await expect.poll(low).toBe(1067);
  await page.waitForTimeout(350);
  // A corner takes both sides with it, and no pixel past the picture.
  await drag(page, await handle(page, "ne"), -60, 12);
  await expect
    .poll(async () => (await numbers(page)).width)
    .toBeLessThan(now.width);
  expect((await numbers(page)).y).toBeGreaterThan(now.y);
  expect(await low()).toBe(1067);
  await page.waitForTimeout(350);
  // Off the picture it does not go.
  // Not out of the window: there Firefox loses a made pointer.
  await drag(page, await handle(page, "n"), 0, -45);
  await expect.poll(async () => (await numbers(page)).y).toBe(0);
  expect((await numbers(page)).height).toBe(1067);
});

test("the numbers never reach a pixel past the picture", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "numbers");
  await expect(pixels(page)).not.toBeEmpty();
  await page.getByRole("button", { name: "Free" }).click();
  // Its top is at 83.5 and it is 983.5 high: both would round up.
  await drag(page, await handle(page, "sw"), -60, 60);
  await expect.poll(async () => (await numbers(page)).height).toBe(984);
  expect((await numbers(page)).y).toBe(83);
});

test("with a shape the frame keeps it", async ({ page, gotoExample }) => {
  await gotoExample("image_cropper", "numbers");
  await expect(pixels(page)).not.toBeEmpty();
  const ratio = async () => {
    const { width, height } = await numbers(page);
    return width / height;
  };
  await drag(page, await handle(page, "se"), -80, -10);
  await expect.poll(async () => (await numbers(page)).width).toBeLessThan(1500);
  expect(await ratio()).toBeCloseTo(16 / 9, 1);
  await page.getByRole("button", { name: "1:1" }).click();
  await expect.poll(ratio).toBeCloseTo(1, 2);
  await expect(page.getByRole("button", { name: "1:1" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
});

test("the keys move the picture and change the frame", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "numbers");
  await expect(pixels(page)).not.toBeEmpty();
  await page.getByRole("button", { name: "Free" }).click();
  await stage(page).focus();
  await page.keyboard.press("Shift+ArrowLeft");
  await expect.poll(async () => (await numbers(page)).width).toBe(1520);
  const before = await numbers(page);
  // The picture goes to the right: more of its left side shows.
  await page.keyboard.press("ArrowRight");
  await expect.poll(async () => (await numbers(page)).x).toBeLessThan(before.x);
  await expect(page.locator("[id$=-status]").first()).toContainText(
    "pixels, zoom",
  );
});

test("the numbers go to the server, which shows the same part", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "numbers");
  await expect(pixels(page)).not.toBeEmpty();
  await page.locator("[data-tool=turn]").click();
  await page.locator("[data-tool=flip]").click();
  await range(page, "straighten").fill("6");
  expect(await numbers(page)).toMatchObject({ rotate: 96, flip: true });
  const svg = page.locator("svg[data-slot=cropped-image]");
  await expect
    .poll(async () => {
      const { x, y, width, height } = await numbers(page);
      return (
        (await svg.getAttribute("viewBox")) === `${x} ${y} ${width} ${height}`
      );
    })
    .toBe(true);
  await expect(svg.locator("image")).toHaveAttribute(
    "transform",
    /rotate\(96\.0\) scale\(-1 1\)$/,
  );
});

test("what goes up is what the frame showed", async ({ page, gotoExample }) => {
  await gotoExample("image_cropper", "free");
  await expect(root(page)).toHaveAttribute("data-state", "empty");
  await choose(page, PHOTO);
  await expect(root(page)).toHaveAttribute("data-state", "edit");
  await page.locator("[data-tool=flip]").click();
  await range(page, "straighten").fill("-12");
  await page.getByRole("button", { name: "4:5" }).click();
  await range(page, "zoom").fill("30");
  await drag(page, await middle(page), 40, -25);
  await page.getByRole("button", { name: "Use this part" }).click();
  await expect(root(page)).toHaveAttribute("data-state", "done");
  await expect(page.getByRole("button", { name: "Edit" })).toBeFocused();
  // Drawn again from the numbers, in the order that the docs give.
  const difference = await page.evaluate(async () => {
    const n = JSON.parse(
      document.querySelector<HTMLInputElement>("[data-value]")!.value,
    );
    const whole = document.querySelector<HTMLImageElement>("[data-picture]")!;
    const part = document.querySelector<HTMLImageElement>("[data-result]")!;
    await part.decode();
    const canvas = () => {
      const c = document.createElement("canvas");
      [c.width, c.height] = [80, 100];
      return c.getContext("2d")!;
    };
    const a = canvas();
    a.drawImage(part, 0, 0, 80, 100);
    const b = canvas();
    const turn = (n.rotate * Math.PI) / 180;
    const [cos, sin] = [Math.abs(Math.cos(turn)), Math.abs(Math.sin(turn))];
    b.scale(80 / n.width, 100 / n.height);
    b.translate(-n.x, -n.y);
    b.translate(
      (cos * n.source_width + sin * n.source_height) / 2,
      (sin * n.source_width + cos * n.source_height) / 2,
    );
    b.rotate(turn);
    if (n.flip) b.scale(-1, 1);
    b.drawImage(whole, -n.source_width / 2, -n.source_height / 2);
    const [p, q] = [a, b].map((c) => c.getImageData(0, 0, 80, 100).data);
    let sum = 0;
    for (let i = 0; i < p.length; i++) sum += Math.abs(p[i] - q[i]);
    return {
      mean: sum / p.length,
      wide: part.naturalWidth === n.width,
      ratio: part.naturalWidth / part.naturalHeight,
    };
  });
  expect(difference.mean).toBeLessThan(5);
  expect(difference.wide).toBe(true);
  expect(difference.ratio).toBeCloseTo(0.8, 1);
  // LiveView has one file, the part.
  await expect(page.locator("[data-phx-active-refs]")).toHaveAttribute(
    "data-phx-active-refs",
    /^\d+$/,
  );
});

test("the part is edited again, and another picture takes its place", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "avatar");
  await expect(pixels(page)).not.toBeEmpty();
  await range(page, "zoom").fill("50");
  await page.getByRole("button", { name: "Use this part" }).click();
  const result = page.locator("[data-result]");
  await expect
    .poll(() => result.evaluate((el: HTMLImageElement) => el.naturalWidth))
    .toBe(377);
  const first = await result.getAttribute("src");
  await page.getByRole("button", { name: "Edit" }).click();
  await expect(pixels(page)).toHaveText("377 × 377 px");
  await expect(stage(page)).toBeFocused();
  await page.locator("[data-tool=reset]").click();
  await page.getByRole("button", { name: "Use this part" }).click();
  await expect(result).not.toHaveAttribute("src", first!);
  // Not wider than `width`.
  await expect
    .poll(() => result.evaluate((el: HTMLImageElement) => el.naturalWidth))
    .toBe(512);
  await choose(page, PHOTO);
  await expect(root(page)).toHaveAttribute("data-state", "edit");
  await page.getByRole("button", { name: "Cancel" }).click();
  await expect(root(page)).toHaveAttribute("data-state", "done");
  await expect(page.locator("[role=alert]:visible")).toHaveCount(0);
});

test("what is no picture, or too small, is refused with a reason", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "free");
  const problem = page.locator("[id$=-problem]");
  await choose(page, {
    name: "notes.png",
    mimeType: "image/png",
    buffer: Buffer.from("no picture"),
  });
  await expect(problem).toHaveText(
    "This picture cannot be opened. Choose another one.",
  );
  await expect(root(page)).toHaveAttribute("data-state", "empty");
  const small = await page.evaluate(() => {
    const c = document.createElement("canvas");
    [c.width, c.height] = [120, 300];
    c.getContext("2d")!.fillRect(0, 0, 120, 300);
    return c.toDataURL("image/png").split(",")[1];
  });
  await choose(page, {
    name: "small.png",
    mimeType: "image/png",
    buffer: Buffer.from(small, "base64"),
  });
  await expect(problem).toHaveText(
    "This picture is too small. It must be at least 200 by 200 pixels.",
  );
  await choose(page, PHOTO);
  await expect(root(page)).toHaveAttribute("data-state", "edit");
  await expect(problem).toBeEmpty();
});

test("a picture is dropped on it", async ({ page, gotoExample }) => {
  await gotoExample("image_cropper", "free");
  await page.evaluate(async () => {
    const c = document.createElement("canvas");
    [c.width, c.height] = [600, 400];
    c.getContext("2d")!.fillRect(0, 0, 600, 400);
    const png: Blob = await new Promise((r) => c.toBlob((b) => r(b!)));
    const data = new DataTransfer();
    data.items.add(new File([png], "a.png", { type: "image/png" }));
    const el = document.querySelector("[data-slot=image-cropper]")!;
    for (const type of ["dragover", "drop"]) {
      const event = new DragEvent(type, { bubbles: true, cancelable: true });
      Object.defineProperty(event, "dataTransfer", { value: data });
      el.dispatchEvent(event);
    }
  });
  await expect(pixels(page)).toHaveText("600 × 400 px");
  await expect(root(page)).not.toHaveAttribute("data-over");
});

test("two fingers zoom", async ({ page, gotoExample }) => {
  await gotoExample("image_cropper", "avatar");
  await expect(pixels(page)).not.toBeEmpty();
  const { x, y } = await middle(page);
  await page.evaluate(
    ([x, y]) => {
      const el = document.querySelector<HTMLElement>("[data-stage]")!;
      // A made pointer cannot be captured.
      el.setPointerCapture = () => {};
      const send = (type: string, id: number, at: number) =>
        el.dispatchEvent(
          new PointerEvent(type, {
            bubbles: true,
            pointerId: id,
            pointerType: "touch",
            clientX: at,
            clientY: y,
          }),
        );
      send("pointerdown", 11, x - 40);
      send("pointerdown", 12, x + 40);
      send("pointermove", 11, x - 80);
      send("pointermove", 12, x + 80);
      send("pointerup", 11, x - 80);
      send("pointerup", 12, x + 80);
    },
    [x, y],
  );
  // Twice as far apart, twice as near.
  await expect(pixels(page)).toHaveText(/^53\d × 53\d px$/);
  await expect(root(page)).not.toHaveAttribute("data-busy");
});

test("in a dialog it has its size, begins with the part, and saves another", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("image_cropper", "dialog");
  const shown = page.locator("svg[data-slot=cropped-image]");
  await expect(shown).toHaveAttribute("viewBox", "640 240 420 420");
  await page.getByRole("button", { name: "Edit photo" }).click();
  await expect(pixels(page)).toHaveText("420 × 420 px");
  const frame = (await page.locator("[data-frame]").boundingBox())!;
  expect(frame.height).toBeGreaterThan(200);
  await range(page, "zoom").fill("0");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(shown).toHaveAttribute("viewBox", /^\d+ 0 1067 1067$/);
});

test("on a phone in Kiswahili nothing is wider than the page", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 360, height: 760 });
  await gotoExample("image_cropper", "avatar", { locale: "sw" });
  await expect(pixels(page)).not.toBeEmpty();
  const wide = await page.evaluate(
    () => document.documentElement.scrollWidth - innerWidth,
  );
  expect(wide).toBeLessThanOrEqual(0);
  await expect(
    page.getByRole("button", { name: "Tumia sehemu hii" }),
  ).toBeInViewport();
});
