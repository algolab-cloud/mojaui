import type { Page } from "@playwright/test";

// Text labels drawn as pills (CONVENTIONS.md, "Shapes"): a small box with a fill
// or a border, text of its own, and corners near half its height. Initials and
// "+3" stand in avatars, which are round by nature. With the corners of the theme
// at their largest, controls may be rounder, so only labels are looked at.
const look = (largest: boolean) => {
  const found: string[] = [];
  for (const el of document.querySelectorAll<HTMLElement>("body *")) {
    const label = el.matches(
      '[data-slot="badge"], [data-slot="bubble-reactions"]',
    );
    const text = [...el.childNodes]
      .filter((n) => n.nodeType === Node.TEXT_NODE)
      .map((n) => n.textContent!.trim())
      .join("");
    if (!label && (!text || /^(\p{Lu}{1,2}|\+\d+)$/u.test(text))) continue;
    if (
      largest &&
      !label &&
      (el.closest(
        "button, label, [role=tab], [role=tooltip], [data-slot=tooltip-content]",
      ) ||
        el.matches("a, input"))
    )
      continue;
    // The days of `calendar day_shape="round"` are circles by choice.
    // So is the number of today in an event calendar.
    if (
      /^\d{1,2}$/.test(text) &&
      el.closest('[data-slot="calendar"], [data-slot="event-calendar"]')
    )
      continue;
    const { width, height } = el.getBoundingClientRect();
    if (width < 8 || height < 10 || height > (largest ? 26 : 34)) continue;
    const s = getComputedStyle(el);
    const clear = "rgba(0, 0, 0, 0)";
    const line = s.borderTopWidth !== "0px" && s.borderTopColor !== clear;
    if (!label && s.backgroundColor === clear && !line) continue;
    const radius = parseFloat(s.borderTopLeftRadius);
    if (radius / height > 0.42)
      found.push(
        `${el.dataset.slot ?? el.tagName} "${el.textContent!.trim().slice(0, 20)}" ${radius}px of ${height}px`,
      );
  }
  return found;
};

/** The text labels with round ends, at the page's corners and at the largest of the theme builder. */
export async function pills(page: Page): Promise<string[]> {
  const usual = await page.evaluate(look, false);
  await page.evaluate(() =>
    document.documentElement.style.setProperty("--radius", "1.375rem"),
  );
  const largest = await page.evaluate(look, true);
  await page.evaluate(() =>
    document.documentElement.style.removeProperty("--radius"),
  );
  return [...usual, ...largest.map((x) => `largest corners: ${x}`)];
}
