// Signature pad (class B): strokes by pointer, undo, clear, the typed name, the value on
// the server, a stroke through a patch, a refused stroke, a PNG and a reconnect.
import { test, expect, type Page } from "../fixtures/moja";

const surface = (page: Page, id: string) => page.locator(`#${id}-surface`);
const ink = (page: Page, id: string) => page.locator(`#${id}`);
const strokes = async (page: Page, id: string) =>
  (await ink(page, id).inputValue()).split(" ").filter(Boolean).length;

async function stroke(page: Page, id: string, y = 0.4, up = true) {
  const box = (await surface(page, id).boundingBox())!;
  const at = (x: number, dy: number) =>
    [box.x + box.width * x, box.y + box.height * (y + dy)] as const;
  await page.mouse.move(...at(0.2, 0));
  await page.mouse.down();
  for (let i = 1; i <= 8; i++)
    await page.mouse.move(...at(0.2 + i * 0.05, i % 2 ? 0.12 : -0.05));
  if (up) await page.mouse.up();
}

for (const example of ["basic", "form", "looks", "png", "saved", "rtl"]) {
  test(`${example}: no serious or critical finding`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    await forEachTheme(async (theme) => {
      await gotoExample("signature_pad", example, { theme });
      await axeCheck(page);
    });
  });
}

test("a stroke reaches the server; undo and clear take it back", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("signature_pad", "basic");
  const kept = page.locator("#example-kept svg path");
  await expect(surface(page, "agreement")).toHaveAttribute(
    "aria-label",
    "Not signed yet",
  );
  await stroke(page, "agreement", 0.3);
  await expect(page.locator("#agreement-status")).toHaveText("Signed");
  await expect(surface(page, "agreement")).toHaveAttribute(
    "aria-label",
    "Signed",
  );
  await expect(kept).toHaveAttribute(
    "d",
    await ink(page, "agreement").inputValue(),
  );
  await stroke(page, "agreement", 0.6);
  expect(await strokes(page, "agreement")).toBe(2);

  await page.locator("#agreement-undo").click();
  expect(await strokes(page, "agreement")).toBe(1);
  await expect(page.locator("#agreement-status")).toHaveText(
    "Last stroke removed",
  );
  await expect(surface(page, "agreement").locator("path")).toHaveCount(1);
  // By key too, and the button keeps the focus with nothing left to do.
  await page.keyboard.press("Control+z");
  expect(await strokes(page, "agreement")).toBe(0);
  await expect(page.locator("#agreement-undo")).toBeFocused();
  await expect(page.locator("#agreement-undo")).toHaveAttribute(
    "aria-disabled",
    "true",
  );
  await expect(page.locator("#example-kept svg")).toHaveAttribute(
    "aria-label",
    "Signature: Not signed yet",
  );

  await stroke(page, "agreement", 0.3);
  await stroke(page, "agreement", 0.6);
  await page.locator("#agreement-clear").click();
  expect(await strokes(page, "agreement")).toBe(0);
  await expect(page.locator("#agreement-status")).toHaveText(
    "Signature cleared",
  );
  await expect(surface(page, "agreement").locator("path")).toHaveCount(0);
});

test("a press makes a dot; a fast line is thinner than a slow one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("signature_pad", "basic");
  await surface(page, "agreement").click();
  expect(await strokes(page, "agreement")).toBe(1);
  // Told through events of our own, so the times are exact.
  const heights = await surface(page, "agreement").evaluate((el) => {
    const box = el.getBoundingClientRect();
    el.setPointerCapture = () => {};
    const line = (ms: number, y: number) => {
      let t = 1000;
      const send = (type: string, x: number) => {
        const e = new PointerEvent(type, {
          bubbles: true,
          pointerId: 7,
          button: 0,
          clientX: box.left + x,
          clientY: box.top + y,
        });
        Object.defineProperty(e, "timeStamp", { value: (t += ms) });
        el.dispatchEvent(e);
      };
      send("pointerdown", 40);
      for (let x = 50; x < 300; x += 10) send("pointermove", x);
      send("pointerup", 300);
      return [...el.querySelectorAll("path")].at(-1)!.getBBox().height;
    };
    return { slow: line(80, 30), fast: line(4, 90) };
  });
  expect(heights.slow).toBeGreaterThan(heights.fast * 1.15);
});

test("in a form: a name typed with keys is enough, and an empty pad is refused", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("signature_pad", "form");
  const pad = page
    .getByRole("group", { name: "Signature of the tenant" })
    .last();
  await page.getByRole("button", { name: "Sign the lease" }).click();
  await expect(page.getByRole("alert")).toHaveText("can't be blank");
  await expect(pad).toHaveAttribute("aria-invalid", "true");

  await page.locator("#contract_signature-mode").focus();
  await page.keyboard.press("Enter");
  const typed = page.getByRole("textbox", {
    name: "Your name as your signature",
  });
  await expect(typed).toBeFocused();
  await page.keyboard.type("Amina Juma");
  await page.keyboard.press("Enter");
  await expect(page.locator("#example-signed")).toBeVisible();
  await expect(typed).toHaveValue("Amina Juma");
});

test("drawing and typing keep apart: only the one in use is sent", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("signature_pad", "form");
  await stroke(page, "contract_signature");
  const drawn = await ink(page, "contract_signature").inputValue();
  expect(drawn).not.toBe("");
  const mode = page.locator("#contract_signature-mode");
  await mode.click();
  await expect(ink(page, "contract_signature")).toHaveValue("");
  await page.keyboard.type("Amina");
  await mode.click();
  await expect(ink(page, "contract_signature")).toHaveValue(drawn);
  await expect(page.locator("#contract_signature-typed")).toHaveValue("");
  await page.getByRole("button", { name: "Sign the lease" }).click();
  await expect(page.locator("#example-signed")).toBeVisible();
  await expect(ink(page, "contract_signature")).toHaveValue(drawn);
});

test("a stroke goes on through a patch, and the ink lives through a reconnect", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("signature_pad", "saved");
  expect(await strokes(page, "saved")).toBe(4);
  await stroke(page, "saved", 0.5, false);
  await expect(page.locator("#saved-pad")).toHaveAttribute("data-drawing", "");
  // The server draws the page again under the pen.
  await page
    .getByRole("button", { name: "Load the saved one" })
    .evaluate((el: HTMLElement) => el.click());
  await page.waitForTimeout(300);
  await expect(page.locator("#saved-pad")).toHaveAttribute("data-drawing", "");
  await page.mouse.up();
  await expect.poll(() => strokes(page, "saved")).toBe(5);
  await reconnect(page);
  expect(await strokes(page, "saved")).toBe(5);
  await expect(surface(page, "saved").locator("path")).toHaveCount(5);
});

test("the server's value: loaded with no echo, refused at the seventh stroke, locked", async ({
  page,
  gotoExample,
  pushCount,
}) => {
  await gotoExample("signature_pad", "saved");
  await page.locator("#saved-clear").click();
  await expect(page.locator("#saved-pad")).toHaveAttribute(
    "data-moja-value",
    "",
  );
  await page.waitForTimeout(300);
  const before = await pushCount(page);
  await page.getByRole("button", { name: "Load the saved one" }).click();
  await expect.poll(() => strokes(page, "saved")).toBe(4);
  await page.waitForTimeout(300);
  expect(await pushCount(page)).toBe(before + 1);

  await stroke(page, "saved", 0.3);
  await stroke(page, "saved", 0.5);
  await expect.poll(() => strokes(page, "saved")).toBe(6);
  await stroke(page, "saved", 0.6);
  await page.waitForTimeout(400);
  expect(await strokes(page, "saved")).toBe(6);
  await expect(surface(page, "saved").locator("path")).toHaveCount(6);

  await page.getByRole("button", { name: "Lock", exact: true }).click();
  await expect(page.locator("#saved-undo")).toHaveCount(0);
  await stroke(page, "saved", 0.3);
  expect(await strokes(page, "saved")).toBe(6);
});

test("a PNG has the ink in it", async ({ page, gotoExample }) => {
  await gotoExample("signature_pad", "png");
  await stroke(page, "receipt");
  await expect(page.locator("#example-size")).toContainText(/PNG of \d/);
  const painted = await ink(page, "receipt").evaluate(
    async (el: HTMLInputElement) => {
      const image = new Image();
      image.src = el.value;
      await image.decode();
      const canvas = document.createElement("canvas");
      canvas.width = image.width;
      canvas.height = image.height;
      const pen = canvas.getContext("2d")!;
      pen.drawImage(image, 0, 0);
      const { data } = pen.getImageData(0, 0, canvas.width, canvas.height);
      let count = 0;
      for (let i = 3; i < data.length; i += 4) if (data[i] > 200) count++;
      return { width: image.width, height: image.height, count };
    },
  );
  expect(painted).toMatchObject({ width: 1200, height: 400 });
  expect(painted.count).toBeGreaterThan(1000);
  await page.locator("#receipt-undo").click();
  await expect(page.locator("#example-size")).toHaveText("No picture yet.");
});
