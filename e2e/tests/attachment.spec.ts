// Attachment (class A) and its upload example: a real LiveView upload with an
// accepted file, a file the server refuses by type and one it refuses by size.
import { test, expect } from "../fixtures/moja";

test.describe("axe", () => {
  for (const example of ["states", "upload"] as const) {
    test(`the ${example} example has no serious or critical finding`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("attachment", example, { theme });
        await expect(
          page.locator('[data-slot="attachment"]').first().or(
            page.getByTestId("pick-file")
          )
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test.describe("states", () => {
  test("every state is drawn and the busy ones say so", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("attachment", "states");
    for (const state of ["idle", "uploading", "processing", "error", "done"]) {
      await expect(
        page.locator(`[data-slot="attachment"][data-state="${state}"]`).first()
      ).toBeVisible();
    }
    await expect(
      page.locator('[data-slot="attachment"][data-state="uploading"]')
    ).toHaveAttribute("aria-busy", "true");
    await expect(
      page.locator('[data-slot="attachment"][data-state="done"]').first()
    ).not.toHaveAttribute("aria-busy", /.*/);
  });
});

test.describe("upload", () => {
  const png = Buffer.from(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAHnOcQAAAAABJRU5ErkJggg==",
    "base64"
  );
  const input = (page) => page.locator('input[type="file"]');

  test("an accepted file finishes as done and can be removed", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("attachment", "upload");
    await input(page).setInputFiles({
      name: "pixel.png",
      mimeType: "image/png",
      buffer: png,
    });
    const item = page.locator('[data-slot="attachment"]', {
      hasText: "pixel.png",
    });
    await expect(item).toHaveAttribute("data-state", "done");
    await expect(item).toContainText(/\d+(\.\d)? ?B|KB/);

    await item.getByRole("button", { name: "Remove pixel.png" }).click();
    await expect(item).toHaveCount(0);
  });

  test("a file of the wrong type is refused and says why", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("attachment", "upload");
    await input(page).setInputFiles({
      name: "setup.exe",
      mimeType: "application/octet-stream",
      buffer: Buffer.from("MZ"),
    });
    const item = page.locator('[data-slot="attachment"]', {
      hasText: "setup.exe",
    });
    await expect(item).toHaveAttribute("data-state", "error");
    await expect(item).toContainText("This kind of file is not allowed");
  });

  test("a file that is too large is refused and says why", async ({
    page,
    gotoExample,
  }) => {
    await gotoExample("attachment", "upload");
    await input(page).setInputFiles({
      name: "big.txt",
      mimeType: "text/plain",
      buffer: Buffer.alloc(250_000, "a"),
    });
    const item = page.locator('[data-slot="attachment"]', {
      hasText: "big.txt",
    });
    await expect(item).toHaveAttribute("data-state", "error");
    await expect(item).toContainText("The file is larger than 200 KB");
  });

  test("the refusal reads in Kiswahili", async ({ page, gotoExample }) => {
    await gotoExample("attachment", "upload", { locale: "sw" });
    await input(page).setInputFiles({
      name: "setup.exe",
      mimeType: "application/octet-stream",
      buffer: Buffer.from("MZ"),
    });
    await expect(
      page.locator('[data-slot="attachment"][data-state="error"]')
    ).toContainText("Aina hii ya faili hairuhusiwi");
  });
});
