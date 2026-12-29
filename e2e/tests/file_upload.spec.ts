// File upload (class B): a real LiveView upload. Choosing, dropping, progress,
// cancel, retry after a lost connection, refusals, submit, keyboard, focus
// after a file is removed, a reconnect, and axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = ["several", "single", "compact", "retry", "form"] as const;

const png = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAHnOcQAAAAABJRU5ErkJggg==",
  "base64"
);
const file = (name: string, size = 100, mimeType = "application/pdf") => ({
  name,
  mimeType,
  buffer: Buffer.alloc(size, "a"),
});
const input = (page: Page) => page.locator('input[type="file"]');
const row = (page: Page, name: string) =>
  page.locator('[data-slot="attachment"]', { hasText: name });

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`file_upload/${example} passes axe, empty and with files`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("file_upload", example, { theme });
        await axeCheck(page);
        await input(page).setInputFiles(file("notes.pdf"));
        await expect(row(page, "notes.pdf")).toBeVisible();
        if (example !== "retry")
          await expect(row(page, "notes.pdf")).not.toHaveAttribute(
            "aria-busy",
            "true"
          );
        await axeCheck(page);
      });
    });
  }
});

test("several files: a picture preview, sizes, and the count said", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "several");
  await input(page).setInputFiles([
    { name: "pixel.png", mimeType: "image/png", buffer: png },
    file("notes.pdf", 1500),
  ]);
  await expect(row(page, "pixel.png")).toHaveAttribute("data-state", "done");
  await expect(row(page, "pixel.png").locator("img")).toHaveAttribute(
    "src",
    /^blob:/
  );
  await expect(row(page, "notes.pdf")).toContainText("1.5 KB");
  await expect(page.getByRole("status")).toContainText("2 files uploaded");
});

test("a picture the browser cannot show gets the file's icon, across patches too", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "several");
  await input(page).setInputFiles([
    { name: "pixel.png", mimeType: "image/png", buffer: png },
    file("damaged.png", 100, "image/png"),
  ]);
  const damaged = row(page, "damaged.png");
  const icon = damaged.locator("[data-upload-no-preview]");
  await expect(icon).toBeVisible();
  await expect(damaged.locator("img")).toBeHidden();
  await expect(row(page, "pixel.png").locator("img")).toBeVisible();
  await expect(
    row(page, "pixel.png").locator("[data-upload-no-preview]"),
  ).toBeHidden();
  // Another file is a server patch of the whole list.
  await input(page).setInputFiles(file("notes.pdf"));
  await expect(row(page, "notes.pdf")).toHaveAttribute("data-state", "done");
  await expect(icon).toBeVisible();
  await expect(damaged.locator("img")).toBeHidden();
});

test("a chosen file stays while other fields change, and is sent", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "form");
  await input(page).setInputFiles(file("receipt.pdf"));
  await expect(row(page, "receipt.pdf")).toBeVisible();
  await page.getByLabel("What it was for").pressSequentially("Fuel");
  await expect(row(page, "receipt.pdf")).toBeVisible();
  await page.getByRole("button", { name: "Send" }).click();
  await expect(page.getByText("Sent with 1 file", { exact: true })).toBeVisible();
});

test("a form without phx-change is reported, for LiveView takes no file there", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "single");
  const errors: string[] = [];
  page.on("console", (m) => m.type() === "error" && errors.push(m.text()));
  await page
    .locator("#example-form")
    .evaluate((form) => form.removeAttribute("phx-change"));
  await input(page).setInputFiles(file("a.pdf"));
  await expect
    .poll(() => errors.join())
    .toContain("file_upload #example-files: its form needs a phx-change");
});

test("refusals: wrong kind, too large and too many", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "several");
  await input(page).setInputFiles([
    file("setup.exe", 10, "application/octet-stream"),
    file("big.pdf", 2_100_000),
  ]);
  await expect(row(page, "setup.exe")).toContainText(
    "This kind of file is not allowed"
  );
  await expect(row(page, "big.pdf")).toContainText("Larger than 2 MB");
  // A refusal cannot be retried.
  await expect(page.locator('[data-upload-action="retry"]')).toHaveCount(0);

  await input(page).setInputFiles([file("c.pdf"), file("d.pdf")]);
  await expect(page.getByRole("alert").filter({ hasText: "Too many" })).toHaveText(
    "Too many files. Choose at most 3."
  );
  await page.getByRole("button", { name: "Remove setup.exe" }).click();
  await expect(page.getByText("Too many files")).toHaveCount(0);
});

test("a file held back over the limit is uploaded once there is room", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "several");
  await input(page).setInputFiles(
    ["a.pdf", "b.pdf", "c.pdf", "d.pdf"].map((name) => file(name))
  );
  await expect(page.getByRole("status")).toContainText("3 files uploaded");
  await expect(row(page, "d.pdf")).not.toHaveAttribute("aria-busy", "true");
  await page.getByRole("button", { name: "Remove a.pdf" }).click();
  await expect(page.getByText("Too many files")).toHaveCount(0);
  await expect(page.getByRole("status")).toContainText("3 files uploaded");
});

test("one file: a second choice replaces the first", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "single");
  await expect(input(page)).not.toHaveAttribute("multiple", /.*/);
  await input(page).setInputFiles(file("first.pdf"));
  await expect(row(page, "first.pdf")).toHaveAttribute("data-state", "done");
  await input(page).setInputFiles(file("second.pdf"));
  await expect(row(page, "second.pdf")).toBeVisible();
  await expect(row(page, "first.pdf")).toHaveCount(0);
});

test("a file dropped on the area is taken", async ({ page, gotoExample }) => {
  await gotoExample("file_upload", "several");
  const data = await page.evaluateHandle(() => {
    const transfer = new DataTransfer();
    transfer.items.add(
      new File(["hello"], "dropped.txt", { type: "text/plain" })
    );
    return transfer;
  });
  const area = page.locator('[data-slot="file-upload-area"]');
  await area.dispatchEvent("dragenter", { dataTransfer: data });
  await area.dispatchEvent("dragover", { dataTransfer: data });
  await expect(area).toHaveClass(/phx-drop-target-active/);
  await area.dispatchEvent("drop", { dataTransfer: data });
  await expect(row(page, "dropped.txt")).toHaveAttribute("data-state", "done");
});

test("progress shows, and a running upload can be cancelled", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "retry");
  await input(page).setInputFiles(file("long.pdf", 1_500_000));
  const item = row(page, "long.pdf");
  await expect(item).toHaveAttribute("data-state", "uploading");
  await expect(item.getByRole("progressbar")).toHaveAccessibleName(
    "Uploading long.pdf"
  );
  await page.getByRole("button", { name: "Cancel long.pdf" }).click();
  await expect(item).toHaveCount(0);
});

test("a failed upload is sent again with retry", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "retry");
  await input(page).setInputFiles(file("report.pdf", 100_000));
  const item = row(page, "report.pdf");
  await expect(item).toHaveAttribute("data-state", "error");
  await expect(item.getByRole("alert")).toHaveText("The upload failed");

  await page.getByRole("button", { name: "Try report.pdf again" }).press("Enter");
  await expect(item).toHaveAttribute("data-state", "done");
  await expect(item).toContainText("100 KB");
});

test("the keyboard reaches the input, and focus stays after a removal", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "several");
  await input(page).setInputFiles([file("a.pdf"), file("b.pdf")]);
  await expect(row(page, "b.pdf")).toHaveAttribute("data-state", "done");

  await page.keyboard.press("Shift");
  await input(page).focus();
  await expect(page.locator('[data-slot="file-upload-button"]')).toHaveCSS(
    "outline-style",
    "solid"
  );
  await expect(input(page)).toHaveAccessibleName("Choose files");

  await page.getByRole("button", { name: "Remove a.pdf" }).press("Enter");
  await expect(page.getByRole("button", { name: "Remove b.pdf" })).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(input(page)).toBeFocused();
});

test("submit consumes the files; with none, it says so", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "form");
  await page.getByRole("button", { name: "Send" }).click();
  await expect(page.getByRole("alert").filter({ hasText: /\S/ })).toHaveText("Attach the receipt");

  await page.getByLabel("What it was for").fill("Fuel");
  await input(page).setInputFiles(file("receipt.pdf"));
  // Waiting, not uploading, until the form is submitted.
  await expect(row(page, "receipt.pdf")).toHaveAttribute("data-state", "done");
  await page.getByRole("button", { name: "Send" }).click();
  await expect(page.getByText("Sent with 1 file", { exact: true })).toBeVisible();
  await expect(row(page, "receipt.pdf")).toHaveCount(0);
});

for (const [locale, message] of [
  ["en", "The connection was lost. Choose the files again."],
  ["sw", "Muunganisho ulipotea. Chagua faili tena."],
] as const) {
  test(`files lost with the connection are said so (${locale})`, async ({
    page,
    gotoExample,
    reconnect,
    axeCheck,
  }) => {
    await gotoExample("file_upload", "several", { locale });
    // With no file listed, a reconnect says nothing.
    await reconnect(page);
    await expect(page.getByText(message)).toHaveCount(0);

    await input(page).setInputFiles(file("a.pdf"));
    await expect(row(page, "a.pdf")).toHaveAttribute("data-state", "done");
    await reconnect(page);
    await expect(row(page, "a.pdf")).toHaveCount(0);
    await expect(page.getByRole("alert").filter({ hasText: message })).toBeVisible();
    await axeCheck(page);

    // It stays through a patch, and goes when files are chosen again.
    await input(page).setInputFiles(file("b.pdf"));
    await expect(row(page, "b.pdf")).toHaveAttribute("data-state", "done");
    await expect(page.getByText(message)).toHaveCount(0);
  });
}

test("on a phone the buttons are 40 px high", async ({ page, gotoExample }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("file_upload", "several");
  await input(page).setInputFiles(file("a.pdf"));
  for (const target of [
    page.locator('[data-slot="file-upload-button"]'),
    page.getByRole("button", { name: "Remove a.pdf" }),
  ]) {
    expect((await target.boundingBox())!.height).toBeGreaterThanOrEqual(40);
  }
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("file_upload", "several", { locale: "sw" });
  await input(page).setInputFiles(file("x.exe", 10, "application/octet-stream"));
  await expect(row(page, "x.exe")).toContainText(
    "Aina hii ya faili hairuhusiwi"
  );
  await expect(page.getByRole("button", { name: "Ondoa x.exe" })).toBeVisible();
});

test("right-to-left: a size keeps its order and progress runs from the right", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "retry");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await input(page).setInputFiles(file("long.pdf", 1_500_000));
  const item = row(page, "long.pdf");
  const bar = item.getByRole("progressbar");
  await expect(bar).toBeVisible();
  // The size is set apart from the page's direction, so "1.5 MB" stays so.
  await expect(item.locator("bdi").last()).toHaveText("1.5 MB");
  const track = (await bar.boundingBox())!;
  const fill = (await bar.locator(":scope > *").boundingBox())!;
  expect(
    Math.abs(fill.x + fill.width - (track.x + track.width))
  ).toBeLessThanOrEqual(1);
});

test("the line for a lost connection takes no room until it says something", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("file_upload", "several");
  await expect(page.locator('[data-slot="file-upload-lost"]')).toHaveCSS(
    "display",
    "none"
  );
});

test("file_upload/animated passes axe in both themes", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("file_upload", "animated", { theme });
    await axeCheck(page);
  });
});

test("a chosen file rises into the list", async ({ page, gotoExample }) => {
  await gotoExample("file_upload", "animated");
  await page.locator('input[type="file"]').setInputFiles([file("a.pdf")]);
  const row = page.locator('[data-slot="file-upload-item"]');
  await expect(row).toBeVisible();
  await expect(row).toHaveClass(/animate-enter/);
});
