// Every example in the registry, at 390 px, in both languages: it fits the
// screen, no id is used twice, and the page raises no error. Each component's
// page shows its examples together, so it is the same component several times
// on one page.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test, expect } from "../fixtures/moja";

const registry = JSON.parse(
  readFileSync(join(__dirname, "../../priv/registry/registry.json"), "utf8"),
) as { components: { name: string; examples: string[] }[] };

const inspect = () => {
  const ids = [...document.querySelectorAll("[id]")].map((el) => el.id);
  const root = document.documentElement;
  return {
    overflow: root.scrollWidth - root.clientWidth,
    twice: [...new Set(ids.filter((id, i) => ids.indexOf(id) !== i))],
  };
};

for (const { name, examples } of registry.components) {
  test(`${name}: every example fits 390 px, with unique ids and no error`, async ({
    page,
    gotoExample,
  }) => {
    test.setTimeout(120_000);
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(`${page.url()} ${error.message}`));
    page.on("console", (message) => {
      // The avatar example asks for a picture that is not there, on purpose.
      if (message.location().url.endsWith("/images/missing-avatar.png")) return;
      if (message.type() === "error") errors.push(`${page.url()} ${message.text()}`);
    });
    await page.setViewportSize({ width: 390, height: 844 });
    for (const locale of ["en", "sw"] as const) {
      for (const example of examples) {
        await gotoExample(name, example, { locale });
        expect
          .soft(await page.evaluate(inspect), `${example} ${locale}`)
          .toEqual({ overflow: 0, twice: [] });
      }
    }
    expect(errors).toEqual([]);
  });

  test(`${name}: its examples share a page without sharing an id @docs`, async ({
    page,
    gotoPage,
  }) => {
    await gotoPage(`/components/${name}`);
    expect((await page.evaluate(inspect)).twice).toEqual([]);
  });
}
