// What a form sends when its answers are slow: what it held when it was asked,
// even if the field that asked is gone by then. tags_input draws its fields anew
// with each tag.
import { expect, test } from "../fixtures/moja";

test("each event of a form sends what the form held at that moment", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("tags_input", "form");
  const sent: string[][] = [];
  page.on("request", (request) => {
    if (!/\/(validate|save)$/.test(request.url())) return;
    const form = new URLSearchParams(request.postData() ?? "");
    sent.push(form.getAll("post[tags][]"));
  });
  await page.evaluate(() => (window as any).liveSocket.enableLatencySim(250));
  const field = page.locator("#post_tags");
  for (const word of ["Water", "Roads", "Schools"]) {
    await field.fill(word);
    await field.press("Enter");
  }
  await field.press("Enter");
  await expect(page.locator("#example-saved")).toContainText("Water, Roads, Schools");
  // Each word twice: once as it is typed, and once when it is a tag.
  expect(sent.map((tags) => tags.join(" "))).toEqual([
    "",
    "Water",
    "Water",
    "Water Roads",
    "Water Roads",
    "Water Roads Schools",
    "Water Roads Schools",
  ]);
});

test("the answer to an earlier press does not undo a later one", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("questionnaire", "basic");
  await page.evaluate(() => (window as any).liveSocket.enableLatencySim(250));
  const answers: string[] = [];
  page.on("response", (response) => {
    if (response.url().endsWith("/change")) answers.push(response.url());
  });
  const role = page.locator("#setup-questions-role");
  await role.getByRole("radio").first().focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("ArrowDown");
  await expect.poll(() => answers.length).toBe(2);
  await expect(page.locator("#setup-questions")).not.toHaveClass(/loading/);
  await expect(role.getByRole("radio", { name: "Engineering" })).toBeChecked();
});
