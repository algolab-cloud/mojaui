// M0-04: the UI SDK inventory (docs/decisions/M0-04-inventory.md) must not drift
// from the pinned @ui-sdk/web. This reads custom-elements.json and package.json
// of the pin and checks every element, event, entry point and size the record names.
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { gzipSync } from "node:zlib";
import { build } from "esbuild";

const require = createRequire(import.meta.url);
const webDir = new URL("../node_modules/@ui-sdk/web/", import.meta.url);
const manifest = JSON.parse(
  readFileSync(new URL("custom-elements.json", webDir), "utf8"),
);
const webPkg = JSON.parse(
  readFileSync(new URL("package.json", webDir), "utf8"),
);
const record = readFileSync(
  new URL("../../docs/decisions/M0-04-inventory.md", import.meta.url),
  "utf8",
);

// Elements the record must name (every class C root, and the parts the answers
// to the plan's open items rest on). Add a tag here and the record must name it,
// and the manifest must know it.
const NAMED_TAGS = [
  "ui-select",
  "ui-combobox",
  "ui-command",
  "ui-menu",
  "ui-menu-context-trigger",
  "ui-menu-sub",
  "ui-menu-sub-trigger",
  "ui-menu-sub-content",
  "ui-menu-checkbox-item",
  "ui-menu-radio-group",
  "ui-menu-radio-item",
  "ui-menubar",
  "ui-navigation-menu",
  "ui-calendar",
  "ui-calendar-grid",
  "ui-date-picker",
  "ui-dialog",
  "ui-alert-dialog",
  "ui-drawer",
  "ui-popover",
  "ui-tooltip",
  "ui-hover-card",
  "ui-tabs",
  "ui-toggle-group",
  "ui-toggle",
];

// The 60 components of plan section 4.1, with the provisional class in the plan.
const PLAN_CLASSES = {
  accordion: "A",
  alert: "A",
  "alert-dialog": "C",
  "aspect-ratio": "A",
  avatar: "A",
  badge: "A",
  breadcrumb: "A",
  button: "A",
  "button-group": "A",
  calendar: "C",
  card: "A",
  carousel: "B",
  chart: "B",
  checkbox: "A",
  collapsible: "A",
  combobox: "C",
  command: "C",
  "context-menu": "C",
  "data-table": "A",
  "date-picker": "C",
  dialog: "C",
  drawer: "C",
  "dropdown-menu": "C",
  empty: "A",
  field: "A",
  form: "A",
  "hover-card": "C",
  input: "A",
  "input-group": "A",
  "input-otp": "B",
  item: "A",
  kbd: "A",
  label: "A",
  menubar: "C",
  "native-select": "A",
  "navigation-menu": "C",
  pagination: "A",
  popover: "C",
  progress: "A",
  "radio-group": "A",
  resizable: "B",
  "scroll-area": "A",
  select: "C",
  separator: "A",
  sheet: "C",
  sidebar: "B",
  skeleton: "A",
  slider: "A",
  sonner: "B",
  spinner: "A",
  switch: "A",
  table: "A",
  tabs: "C",
  textarea: "A",
  toggle: "A",
  "toggle-group": "C",
  tooltip: "C",
  typography: "A",
  icon: "A",
  "number-input": "B",
};

const declarations = manifest.modules.flatMap((m) =>
  (m.declarations || [])
    .filter((d) => d.tagName)
    .map((d) => ({ ...d, modulePath: m.path })),
);
const byTag = new Map(declarations.map((d) => [d.tagName, d]));

// Markdown table rows of a section: from its heading to the next heading.
function sectionRows(heading) {
  const start = record.indexOf(heading);
  assert.ok(start >= 0, `record has no heading "${heading}"`);
  const rest = record.slice(start + heading.length);
  const end = rest.search(/\n#{2,3} /);
  const body = end < 0 ? rest : rest.slice(0, end);
  return body
    .split("\n")
    .filter(
      (l) =>
        l.startsWith("| ") && !l.startsWith("| ---") && !l.startsWith("|---"),
    )
    .slice(1) // header row
    .map((l) => l.replace(/^\| /, "").replace(/ \|$/, "").split(" | "));
}

const ticks = (cell) => [...cell.matchAll(/`([^`]+)`/g)].map((m) => m[1]);

test("the record is for the pinned version", () => {
  assert.equal(webPkg.version, "0.1.0-beta.25");
  assert.ok(record.includes("`0.1.0-beta.25`"));
});

test("the manifest has the elements the record needs", () => {
  for (const tag of NAMED_TAGS) {
    assert.ok(byTag.has(tag), `${tag} is not in custom-elements.json`);
    assert.ok(record.includes(`\`${tag}\``), `the record does not name ${tag}`);
  }
});

test("every ui-* element named in the record exists in the manifest", () => {
  const named = new Set(
    [...record.matchAll(/`(ui-[a-z0-9]+(?:-[a-z0-9]+)*)`/g)].map((m) => m[1]),
  );
  assert.ok(named.size > 100, "the record should name many elements");
  const unknown = [...named].filter((t) => !byTag.has(t));
  assert.deepEqual(unknown, [], `not in custom-elements.json: ${unknown}`);
});

test("section 1 lists exactly the package's entry points, with their elements", () => {
  const rows = sectionRows("## 1. Entry points");
  const expected = Object.keys(webPkg.exports).filter(
    (k) => k !== "./package.json",
  );
  const specOf = (k) =>
    k === "." ? "@ui-sdk/web" : `@ui-sdk/web/${k.slice(2)}`;
  assert.deepEqual(
    rows.map((r) => ticks(r[0])[0]),
    expected.map(specOf),
  );
  for (const [i, key] of expected.entries()) {
    const target = (webPkg.exports[key].default || webPkg.exports[key]).replace(
      "./",
      "",
    );
    const tags = declarations
      .filter((d) => d.modulePath === target)
      .map((d) => d.tagName);
    assert.deepEqual(ticks(rows[i][1]), tags, `elements of ${key}`);
    assert.equal(Number(rows[i][2]), tags.length, `count of ${key}`);
  }
});

test("section 1 sizes match a fresh esbuild bundle (gzip, within 3%)", async () => {
  const rows = sectionRows("## 1. Entry points");
  for (const row of rows) {
    const spec = ticks(row[0])[0];
    const recorded = Number(row[3]);
    const hasElements = ticks(row[1]).length > 0;
    // An entry that registers nothing is measured as `export *`: a bare
    // import of it is tree-shaken to nothing.
    const contents = hasElements
      ? `import "${spec}";`
      : `export * from "${spec}";`;
    const result = await build({
      stdin: { contents, resolveDir: new URL("..", import.meta.url).pathname },
      bundle: true,
      minify: true,
      format: "esm",
      target: "es2022",
      write: false,
      logLevel: "silent",
    });
    const gz = gzipSync(result.outputFiles[0].contents, { level: 9 }).length;
    const tolerance = Math.max(40, recorded * 0.03);
    assert.ok(
      Math.abs(gz - recorded) <= tolerance,
      `${spec}: recorded ${recorded} bytes gzipped, built ${gz}`,
    );
  }
});

test("section 2 has the 60 components of the plan, each with a class", () => {
  const rows = sectionRows("## 2. The 60 components and their final classes");
  assert.equal(rows.length, 60);
  assert.deepEqual(
    rows.map((r) => r[0]),
    Object.keys(PLAN_CLASSES),
  );
  const tally = { A: 0, B: 0, C: 0 };
  for (const r of rows) {
    const [name, plan, final, elements] = r;
    assert.equal(plan, PLAN_CLASSES[name], `plan class of ${name}`);
    const cls = final.replace(/\*/g, "");
    assert.match(cls, /^[ABC]$/, `final class of ${name}`);
    tally[cls]++;
    const tags = ticks(elements);
    if (cls === "C") {
      assert.ok(tags.length > 0, `class C ${name} names no UI SDK element`);
    }
    // Imports are real entry points.
    for (const imp of ticks(r[4])) {
      const key = "./" + imp.replace("@ui-sdk/web/", "");
      assert.ok(webPkg.exports[key], `${name}: ${imp} is not an entry point`);
    }
    // Every class C component's elements are defined by the entries it imports.
    if (cls === "C") {
      const defined = new Set(
        ticks(r[4]).flatMap((imp) => {
          const key = "./" + imp.replace("@ui-sdk/web/", "");
          const target = webPkg.exports[key].default.replace("./", "");
          return declarations
            .filter((d) => d.modulePath === target)
            .map((d) => d.tagName);
        }),
      );
      // The date-picker entry also defines the calendar parts (docs, date-picker.md).
      if (ticks(r[4]).includes("@ui-sdk/web/date-picker")) {
        for (const d of declarations)
          if (d.tagName.startsWith("ui-calendar")) defined.add(d.tagName);
      }
      for (const t of tags) {
        assert.ok(
          defined.has(t),
          `${name}: ${t} is not defined by its imports`,
        );
      }
    }
  }
  const totals = record.match(
    /\*\*Totals: A = (\d+), B = (\d+), C = (\d+), total = (\d+)\.\*\*/,
  );
  assert.ok(totals, "the record has no totals line");
  assert.deepEqual(
    { A: Number(totals[1]), B: Number(totals[2]), C: Number(totals[3]) },
    tally,
  );
  assert.equal(Number(totals[4]), 60);
});

test('section 3d lists the elements that accept presentation="auto"', () => {
  const line = record
    .split("\n")
    .find((l) => l.startsWith('Accept `presentation="auto"`:'));
  assert.ok(line, "the record has no presentation line");
  const fromManifest = declarations
    .filter((d) =>
      (d.attributes || []).some(
        (a) => a.name === "presentation" && /"auto"/.test(a.type?.text ?? ""),
      ),
    )
    .map((d) => d.tagName)
    .sort();
  assert.deepEqual(
    ticks(line)
      .filter((t) => t.startsWith("ui-"))
      .sort(),
    fromManifest,
  );
});

test("section 3e names only events that the element fires", () => {
  const rows = sectionRows(
    "### 3e. Event names for value change and open change",
  );
  assert.ok(rows.length >= 20);
  for (const row of rows) {
    const tag = ticks(row[0])[0];
    const events = new Set((byTag.get(tag).events || []).map((e) => e.name));
    for (const cell of row.slice(1)) {
      // Descriptions in parentheses may name other things; look at the event names only.
      for (const name of ticks(cell.replace(/\([^)]*\)/g, ""))) {
        assert.ok(events.has(name), `${tag} does not fire ${name}`);
      }
    }
  }
  // The value and open events the runtime depends on.
  const eventsOf = (tag) =>
    new Set((byTag.get(tag).events || []).map((e) => e.name));
  for (const tag of ["ui-select", "ui-combobox", "ui-date-picker"]) {
    assert.ok(
      eventsOf(tag).has("valuechange") && eventsOf(tag).has("openchange"),
      tag,
    );
  }
  for (const tag of [
    "ui-popover",
    "ui-dialog",
    "ui-alert-dialog",
    "ui-drawer",
    "ui-tooltip",
    "ui-hover-card",
    "ui-menu",
  ]) {
    assert.ok(eventsOf(tag).has("openchange"), tag);
  }
  assert.ok(eventsOf("ui-tabs").has("valuechange"));
  assert.ok(eventsOf("ui-toggle").has("pressedchange"));
  assert.ok(!eventsOf("ui-navigation-menu").has("openchange"));
});

test("the sub-menu, checkbox and radio answers rest on real parts", () => {
  const menuParts = declarations
    .filter((d) => d.modulePath === "dist/entries/menu.js")
    .map((d) => d.tagName);
  for (const t of [
    "ui-menu-sub",
    "ui-menu-sub-trigger",
    "ui-menu-sub-content",
    "ui-menu-checkbox-item",
    "ui-menu-radio-group",
    "ui-menu-radio-item",
    "ui-menu-context-trigger",
  ]) {
    assert.ok(menuParts.includes(t), `${t} is not part of the menu entry`);
  }
  assert.deepEqual(
    declarations
      .filter((d) => d.modulePath === "dist/entries/menubar.js")
      .map((d) => d.tagName),
    ["ui-menubar"],
  );
});

test("the strings the record names are really defaults of the pin", () => {
  const pending = declarations.filter((d) =>
    (d.attributes || []).some(
      (a) =>
        a.name === "pending-announcement" && /Loading/.test(a.default ?? ""),
    ),
  );
  const named = [...record.matchAll(/`(ui-[a-z0-9-]+)`/g)].map((m) => m[1]);
  assert.ok(pending.length >= 9);
  for (const d of pending) {
    if (["ui-menu-sub", "ui-tree", "ui-trigger-menu"].includes(d.tagName))
      continue;
    assert.ok(
      named.includes(d.tagName),
      `the record does not name ${d.tagName}, which has pending-announcement`,
    );
  }
  // The English text lives in @ui-sdk/core: resolve it through the web package's own dependency.
  const coreDir = require.resolve("@ui-sdk/core/package.json", {
    paths: [new URL(webDir).pathname],
  });
  assert.ok(coreDir.includes("@ui-sdk"));
  const listSearch = readFileSync(
    new URL(
      "foundation/lists/listbox-search.js",
      "file://" + coreDir.replace("package.json", "dist/"),
    ),
    "utf8",
  );
  for (const text of ["Loading", "No results", "1 result"]) {
    assert.ok(listSearch.includes(`"${text}"`), text);
  }
});
