// Files in the Go edition: they arrive in pieces, one request each, and the
// page is drawn by the answers, as over the socket of LiveView.
import { test, expect, type Page } from "../fixtures/moja";

const text = (name: string, size: number, mimeType = "text/plain") => ({
  name,
  mimeType,
  buffer: Buffer.alloc(size, "a"),
});
const PNG = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
  "base64",
);

const receipts = (page: Page) => page.locator("#upload-receipts");
const list = (page: Page) => page.locator("#upload-list li > span");
const saved = (page: Page) => page.locator("#upload-saved");
const save = (page: Page) => page.getByRole("button", { name: "Save" }).click();
const pieces = (page: Page) => {
  const sent: string[] = [];
  page.on("request", (r) => {
    if (r.url().endsWith("/upload") && r.method() === "POST") sent.push(r.url());
  });
  return sent;
};

test.beforeEach(({ gotoExample }) => gotoExample("htmx", "upload"));

test("files go in pieces when the form is sent, and all of them arrive", async ({ page }) => {
  const sent = pieces(page);
  await page.locator("#upload-subject").fill("Lunch");
  await receipts(page).setInputFiles([text("a.txt", 250), text("b.txt", 100)]);
  await expect(list(page)).toHaveText(["a.txt 0%", "b.txt 0%"]);
  expect(sent).toHaveLength(0);
  await save(page);
  await expect(saved(page)).toHaveText("Lunch a.txt=250 b.txt=100");
  expect(sent).toHaveLength(4);
  await expect(list(page)).toHaveCount(0);
  await expect(page.locator("#upload-subject")).toBeEditable();
  await expect(page.getByRole("button", { name: "Save" })).toBeEnabled();

  // The same field again.
  await receipts(page).setInputFiles(text("c.txt", 10));
  await save(page);
  await expect(saved(page)).toHaveText("Lunch c.txt=10");
});

test("files chosen one after the other add up, and one can be taken away", async ({ page }) => {
  await receipts(page).setInputFiles(text("a.txt", 10));
  await expect(list(page)).toHaveCount(1);
  await receipts(page).setInputFiles(text("b.txt", 20));
  await expect(list(page)).toHaveCount(2);
  await receipts(page).setInputFiles(text("c.txt", 30));
  await expect(page.locator("#upload-error")).toHaveText("too many");
  await page.getByRole("button", { name: "Remove a.txt" }).click();
  await expect(page.locator("#upload-error")).toHaveText("");
  await save(page);
  await expect(saved(page)).toHaveText("b.txt=20 c.txt=30");
});

test("with a mistake in a file nothing is sent", async ({ page }) => {
  await receipts(page).setInputFiles([text("big.txt", 1001), text("a.exe", 5)]);
  await expect(list(page)).toHaveText(["big.txt 0% too large", "a.exe 0% not accepted"]);
  const posts: string[] = [];
  page.on("request", (r) => r.method() === "POST" && posts.push(r.url()));
  await save(page);
  await page.waitForTimeout(300);
  expect(posts).toEqual([]);
});

test("a field that sends at once shows the picture while it does", async ({ page }) => {
  await page
    .locator("#upload-photo")
    .setInputFiles({ name: "dot.png", mimeType: "image/png", buffer: PNG });
  await expect(page.locator("ul#upload-photos span")).toHaveText("dot.png 100%");
  await expect
    .poll(() => page.locator("ul#upload-photos img").evaluate((img: HTMLImageElement) => img.naturalWidth))
    .toBe(1);
  await expect(page.locator("ul#upload-photos img")).toHaveAttribute("src", /^blob:/);
});

test("a dropped file counts as chosen", async ({ page }) => {
  const area = page.locator("#upload-drop");
  const data = await page.evaluateHandle(() => {
    const transfer = new DataTransfer();
    transfer.items.add(new File(["hello"], "drop.txt", { type: "text/plain" }));
    return transfer;
  });
  await area.dispatchEvent("dragenter", { dataTransfer: data });
  await expect(area).toHaveClass(/phx-drop-target-active/);
  await area.dispatchEvent("drop", { dataTransfer: data });
  await expect(area).not.toHaveClass(/phx-drop-target-active/);
  await expect(list(page)).toHaveText(["drop.txt 0%"]);
  await save(page);
  await expect(saved(page)).toHaveText("drop.txt=5");
});

test("a piece that is lost is sent again", async ({ page }) => {
  let lost = 0;
  await page.route("**/upload", (route) =>
    route.request().method() === "POST" && lost++ === 1 ? route.abort() : route.continue(),
  );
  await receipts(page).setInputFiles(text("a.txt", 300));
  await expect(list(page)).toHaveCount(1);
  await save(page);
  await expect(saved(page)).toHaveText("a.txt=300");
  expect(lost).toBe(4);
});
