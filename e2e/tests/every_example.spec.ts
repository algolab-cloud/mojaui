// Every example in the registry, at 390 px, in both languages: it fits the
// screen, no id is used twice, no text label is a pill, and the page raises no error. In Kiswahili and
// both themes axe finds nothing serious, and a lost connection that comes back
// leaves the same parts on the page, with no error. Each component's
// page shows its examples together, so it is the same component several times
// on one page.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { test, expect, onServerMessage } from "../fixtures/moja";
import { pills } from "../fixtures/pills";

const registry = JSON.parse(
  readFileSync(
    join(
      process.env.E2E_REPO_ROOT ?? join(__dirname, "../.."),
      "priv/registry/registry.json",
    ),
    "utf8",
  ),
) as { components: { name: string; examples: string[] }[] };

const inspect = () => {
  const ids = [...document.querySelectorAll("[id]")].map((el) => el.id);
  const root = document.documentElement;
  return {
    overflow: root.scrollWidth - root.clientWidth,
    twice: [...new Set(ids.filter((id, i) => ids.indexOf(id) !== i))],
  };
};

// A component with many examples (the charts) is tested in parts, so that no
// test needs more than its time.
const PART = 10;
const parts = registry.components.flatMap(({ name, examples }) =>
  Array.from(
    { length: Math.max(1, Math.ceil(examples.length / PART)) },
    (_, i) => ({
      component: name,
      name: examples.length > PART ? `${name} ${i + 1}` : name,
      examples: examples.slice(i * PART, (i + 1) * PART),
    }),
  ),
);

for (const { component, name, examples } of parts) {
  test(`${name}: every example fits 390 px, with unique ids and no error`, async ({
    page,
    gotoExample,
  }) => {
    test.setTimeout(120_000);
    const errors: string[] = [];
    page.on("pageerror", (error) =>
      errors.push(`${page.url()} ${error.message}`),
    );
    page.on("console", (message) => {
      // Two examples ask for a file that is not there, on purpose: a picture
      // of the avatar and a sound of the player.
      if (
        /\/(images\/missing-avatar\.png|missing-recording\.wav)$/.test(
          message.location().url,
        )
      )
        return;
      // Firefox and WebKit write an error for a socket that was given up while
      // it opened: the development server's reload socket when the test goes on, and
      // LiveView's own when it changes to long polling. gotoExample has already
      // failed if the page did not connect.
      if (
        /(establish a connection to the server at|The connection to) wss?:\/\//.test(
          message.text(),
        )
      )
        return;
      if (
        /WebSocket is closed before the connection is established/.test(
          message.text(),
        )
      )
        return;
      if (message.type() === "error")
        errors.push(`${page.url()} ${message.text()}`);
    });
    await page.setViewportSize({ width: 390, height: 844 });
    for (const locale of ["en", "sw"] as const) {
      for (const example of examples) {
        await gotoExample(component, example, { locale });
        expect
          .soft(await page.evaluate(inspect), `${example} ${locale}`)
          .toEqual({ overflow: 0, twice: [] });
        if (locale === "en")
          expect
            .soft(await pills(page), `${example}: text labels with round ends`)
            .toEqual([]);
      }
    }
    expect(errors).toEqual([]);
  });

  test(`${name}: every example passes axe in Kiswahili in both themes`, async ({
    page,
    gotoExample,
    axeCheck,
    forEachTheme,
  }) => {
    test.setTimeout(180_000);
    await page.setViewportSize({ width: 390, height: 844 });
    await forEachTheme(async (theme) => {
      for (const example of examples) {
        await test.step(example, async () => {
          await gotoExample(component, example, { theme, locale: "sw" });
          // An open branch holds the text of its children, which axe misses in the
          // branch's own name (see tree.spec.ts).
          await axeCheck(page, {
            without: ["file_tree", "tree"].includes(component)
              ? ["label-content-name-mismatch"]
              : [],
          });
        });
      }
    });
  });

  test(`${name}: every example is whole after a lost connection`, async ({
    page,
    gotoExample,
    reconnect,
  }) => {
    test.setTimeout(120_000);
    const errors: string[] = [];
    page.on("pageerror", (error) =>
      errors.push(`${page.url()} ${error.message}`),
    );
    // What LiveView tells the page when its process on the server has crashed.
    onServerMessage(page, (raw) => {
      if (raw.includes('"phx_error"')) errors.push(`${page.url()} crashed`);
    });
    for (const example of examples) {
      await gotoExample(component, example);
      const parts = () =>
        page
          .locator("#example-root [data-slot]")
          .evaluateAll((all) =>
            all.map((el) => el.getAttribute("data-slot")).sort(),
          );
      const before = await parts();
      await reconnect(page);
      // The controls send their values again just after the page is back.
      await page.waitForTimeout(200);
      await expect.poll(parts, example).toEqual(before);
      expect((await page.evaluate(inspect)).twice, example).toEqual([]);
    }
    expect(errors).toEqual([]);
  });
}

for (const { name } of registry.components) {
  test(`${name}: its examples share a page without sharing an id @docs`, async ({
    page,
    gotoPage,
  }) => {
    await gotoPage(`/components/${name}`);
    expect((await page.evaluate(inspect)).twice).toEqual([]);
  });
}
