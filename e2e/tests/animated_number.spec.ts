// Animated number (class A): the digits roll to the new value, the ones that stay
// keep their place, a screen reader has the whole number, and axe.
import { test, expect } from "../fixtures/moja";

test("no serious or critical finding", async ({
  page,
  gotoExample,
  axeCheck,
  forEachTheme,
}) => {
  await forEachTheme(async (theme) => {
    await gotoExample("animated_number", "basic", { theme });
    await axeCheck(page);
  });
});

for (const reducedMotion of ["no-preference", "reduce"] as const) {
  test(`shows the server's number, motion: ${reducedMotion}`, async ({
    page,
    gotoExample,
  }) => {
    await page.emulateMedia({ reducedMotion });
    await gotoExample("animated_number", "basic");
    const number = page.locator('[data-slot="animated-number"]');
    // What stands in the window: the number under the middle of each column.
    const seen = () =>
      number.evaluate((el) => {
        const box = el.querySelector("[aria-hidden]")!.getBoundingClientRect();
        const middle = box.top + box.height / 2;
        return [...el.querySelectorAll("[data-digit]")]
          .map(
            (column) =>
              [...column.children].find((n) => {
                const r = n.getBoundingClientRect();
                return r.top <= middle && r.bottom >= middle;
              })?.textContent,
          )
          .reverse()
          .join("");
      });
    await expect.poll(seen).toBe("962");
    // Counts the columns that move.
    await number.evaluate((el) => {
      el.addEventListener("transitionrun", () => {
        el.dataset.rolled = String(Number(el.dataset.rolled ?? 0) + 1);
      });
    });
    const kept = await number.locator("[data-digit]").first().elementHandle();
    await page.getByRole("button", { name: "Add 137" }).click();
    await expect(number.locator(".sr-only")).toHaveText("1,099");
    if (reducedMotion === "reduce") expect(await seen()).toBe("1099");
    await expect.poll(seen).toBe("1099");
    const rolled = await number.evaluate((el) =>
      Number(el.dataset.rolled ?? 0),
    );
    // 962 to 1,099: units, tens and hundreds roll, the new digit is just there.
    expect(rolled).toBe(reducedMotion === "reduce" ? 0 : 3);
    // The units are the same element, not a new one.
    expect(await kept!.evaluate((el) => el.isConnected)).toBe(true);
    expect(await kept!.getAttribute("data-digit")).toBe("9");
  });
}
