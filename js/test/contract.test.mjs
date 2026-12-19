// Plan 6.4, fence 2 (test layer 8.5): everything the registry relies on from
// UI SDK is listed in a contract, and the contract is checked against the
// pinned version's custom-elements.json. A rename upstream fails here, before
// any browser starts.
//
// Contract parts: js/src/contract/<widget>.json, one per widget entry,
// written by the component card:
//
//   {
//     "entry": "@ui-sdk/web/select",
//     "elements": {
//       "ui-select": {
//         "attributes": ["name", "placeholder"],
//         "properties": ["value", "open", "items"],
//         "events": ["valuechange", "openchange"]
//       }
//     }
//   }
//
// `mix moja_ui.registry.build` merges the parts into js/src/sdk-contract.json
// as {"widgets": {"<widget>": <part>}}; this test reads that file.
import { test } from "node:test";
import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";

const JS = new URL("../", import.meta.url);
const ROOT = new URL("../../", import.meta.url);
const read = (url) => JSON.parse(readFileSync(url, "utf8"));

const sdkDir = new URL("node_modules/@ui-sdk/web/", JS);
const manifest = read(new URL("custom-elements.json", sdkDir));
const sdkExports = Object.keys(read(new URL("package.json", sdkDir)).exports);

const byTag = new Map();
for (const mod of manifest.modules)
  for (const d of mod.declarations || [])
    if (d.tagName) byTag.set(d.tagName, d);

const names = (list) => new Set((list || []).map((x) => x.name));

// Attributes any element may carry: HTML globals, LiveView bindings, HEEx.
export function isGlobalAttribute(name) {
  return (
    /^(aria|data|phx)-/.test(name) ||
    name.startsWith(":") ||
    [
      "id",
      "class",
      "slot",
      "hidden",
      "role",
      "tabindex",
      "title",
      "lang",
      "dir",
      "inert",
    ].includes(name)
  );
}

// The <ui-*> tags in a HEEx source, each with its attribute names. Quotes and
// {…} expressions are skipped, so a ">" inside them does not end the tag.
export function scanTags(source) {
  const found = [];
  const re = /<(ui-[a-z0-9-]+)/g;
  let m;
  while ((m = re.exec(source))) {
    const attrs = [];
    let i = m.index + m[0].length;
    while (i < source.length) {
      const c = source[i];
      if (c === ">" || (c === "/" && source[i + 1] === ">")) break;
      if (/\s/.test(c)) {
        i++;
      } else if (c === "{") {
        i = skipBraces(source, i); // a spread: {@rest}, {part_attrs()}
      } else {
        const name = source.slice(i).match(/^[^\s=>/{]+/)[0];
        attrs.push(name);
        i += name.length;
        if (source[i] === "=") {
          i++;
          if (source[i] === "{") i = skipBraces(source, i);
          else if (source[i] === '"' || source[i] === "'")
            i = source.indexOf(source[i], i + 1) + 1;
          else while (i < source.length && !/[\s>]/.test(source[i])) i++;
        }
      }
    }
    found.push({ tag: m[1], attrs });
  }
  return found;
}

function skipBraces(s, i) {
  let depth = 0;
  for (; i < s.length; i++) {
    const c = s[i];
    if (c === '"' || c === "'") i = s.indexOf(c, i + 1);
    else if (c === "{") depth++;
    else if (c === "}" && --depth === 0) return i + 1;
  }
  return i;
}

// Problems with one contract part, measured against the pinned manifest.
export function checkPart(widget, part) {
  const problems = [];
  if (
    !sdkExports.includes(`./${String(part.entry).replace("@ui-sdk/web/", "")}`)
  )
    problems.push(
      `${widget}: entry ${part.entry} is not exported by @ui-sdk/web`,
    );
  for (const [tag, spec] of Object.entries(part.elements || {})) {
    const d = byTag.get(tag);
    if (!d) {
      problems.push(`${widget}: no element <${tag}>`);
      continue;
    }
    const attributes = names(d.attributes);
    const members = names(d.members);
    const events = names(d.events);
    for (const a of spec.attributes || [])
      if (!attributes.has(a))
        problems.push(`${widget}: <${tag}> has no attribute ${a}`);
    for (const p of spec.properties || [])
      if (!members.has(p))
        problems.push(`${widget}: <${tag}> has no property ${p}`);
    for (const e of spec.events || [])
      if (!events.has(e)) problems.push(`${widget}: <${tag}> fires no ${e}`);
  }
  return problems;
}

// Problems with one registry source: tags and attributes outside the contract.
export function checkSource(file, source, contract) {
  const allowed = new Map();
  for (const part of Object.values(contract.widgets || {}))
    for (const [tag, spec] of Object.entries(part.elements || {})) {
      if (!allowed.has(tag)) allowed.set(tag, new Set());
      for (const a of spec.attributes || []) allowed.get(tag).add(a);
    }
  const problems = [];
  for (const { tag, attrs } of scanTags(source)) {
    if (!allowed.has(tag)) {
      problems.push(`${file}: <${tag}> is not in the contract`);
      continue;
    }
    for (const a of attrs)
      if (!isGlobalAttribute(a) && !allowed.get(tag).has(a))
        problems.push(`${file}: <${tag} ${a}> is not in the contract`);
  }
  return problems;
}

const contractFile = new URL("src/sdk-contract.json", JS);
const contract = existsSync(contractFile)
  ? read(contractFile)
  : { widgets: {} };
const partsDir = new URL("src/contract/", JS);
const parts = existsSync(partsDir)
  ? readdirSync(partsDir)
      .filter((f) => f.endsWith(".json"))
      .sort()
  : [];

test("sdk-contract.json holds exactly the contract parts", () => {
  assert.ok(contract.widgets && typeof contract.widgets === "object");
  const merged = Object.keys(contract.widgets).sort();
  assert.deepEqual(
    merged,
    parts.map((f) => f.replace(/\.json$/, "")),
    "run `mix moja_ui.registry.build`",
  );
  for (const f of parts)
    assert.deepEqual(
      contract.widgets[f.replace(/\.json$/, "")],
      read(new URL(f, partsDir)),
      `${f} differs from sdk-contract.json: run \`mix moja_ui.registry.build\``,
    );
});

test("every tag, attribute, property and event in the contract exists in the pin", () => {
  const problems = Object.entries(contract.widgets).flatMap(([w, part]) =>
    checkPart(w, part),
  );
  assert.deepEqual(problems, []);
});

test("every <ui-*> tag and attribute in the registry sources is in the contract", () => {
  const dir = new URL("priv/registry/components/", ROOT);
  const files = existsSync(dir)
    ? readdirSync(dir).filter((f) => f.endsWith(".ex"))
    : [];
  const problems = files.flatMap((f) =>
    checkSource(f, readFileSync(new URL(f, dir), "utf8"), contract),
  );
  assert.deepEqual(problems, []);
});

test("the runtime's own events and properties exist in the pin", () => {
  // js/src/runtime.js listens to these and writes these properties.
  const fired = new Set(
    [...byTag.values()].flatMap((d) => [...names(d.events)]),
  );
  for (const e of [
    "valuechange",
    "checkedchange",
    "pressedchange",
    "openchange",
    "querychange",
  ])
    assert.ok(fired.has(e), `no element fires ${e}`);
  for (const tag of ["ui-select", "ui-combobox"]) {
    const members = names(byTag.get(tag).members);
    for (const p of [
      "value",
      "open",
      "items",
      "announcement",
      "itemToLabel",
      "name",
    ])
      assert.ok(members.has(p), `<${tag}> has no property ${p}`);
  }
  assert.ok(names(byTag.get("ui-dialog").members).has("open"));
});

// The checks themselves, on inline samples, so a pass with no parts yet is
// not a vacuous one.
test("the checks find what they must", () => {
  const sample = {
    widgets: {
      select: {
        entry: "@ui-sdk/web/select",
        elements: {
          "ui-select": {
            attributes: ["name", "placeholder"],
            properties: ["value"],
            events: ["valuechange"],
          },
        },
      },
    },
  };
  assert.deepEqual(checkPart("select", sample.widgets.select), []);
  assert.deepEqual(
    checkPart("bad", {
      entry: "@ui-sdk/web/nope",
      elements: {
        "ui-select": {
          attributes: ["colour"],
          properties: ["valu"],
          events: ["picked"],
        },
        "ui-gone": {},
      },
    }),
    [
      "bad: entry @ui-sdk/web/nope is not exported by @ui-sdk/web",
      "bad: <ui-select> has no attribute colour",
      "bad: <ui-select> has no property valu",
      "bad: <ui-select> fires no picked",
      "bad: no element <ui-gone>",
    ],
  );

  const source = `
    <.sdk_root id={@id} strategy="ignore">
      <ui-select data-moja-el id={"#{@id}-select"} name={@name} placeholder={dgettext("moja_ui", "Pick > one")}
        class={cn(["a", @class])} :if={@show} {@rest} aria-label="x" phx-click={JS.push("x")}>
        <ui-select-trigger colour="red" {MojaUI.SDK.part_attrs()} />
      </ui-select>
    </.sdk_root>`;
  assert.deepEqual(scanTags(source), [
    {
      tag: "ui-select",
      attrs: [
        "data-moja-el",
        "id",
        "name",
        "placeholder",
        "class",
        ":if",
        "aria-label",
        "phx-click",
      ],
    },
    { tag: "ui-select-trigger", attrs: ["colour"] },
  ]);
  assert.deepEqual(checkSource("x.ex", source, sample), [
    "x.ex: <ui-select-trigger> is not in the contract",
  ]);
  sample.widgets.select.elements["ui-select-trigger"] = { attributes: [] };
  assert.deepEqual(checkSource("x.ex", source, sample), [
    "x.ex: <ui-select-trigger colour> is not in the contract",
  ]);
});
