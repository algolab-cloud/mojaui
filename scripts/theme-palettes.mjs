// Finds the ready-made colours of the theme builder (lib/moja_ui/theme/catalog.ex).
//
//   node scripts/theme-palettes.mjs
//
// It prints Elixir literals for the accents and the chart sets. The rules are the ones of
// docs/decisions (text 4.5:1, chart colours 3:1, chart pairs apart for colour-blind readers);
// test/moja_ui/theme_catalog_test.exs proves the values that were pasted. The search is seeded, so a
// second run prints the same. Nothing runs this script but a person who adds a hue.

const rad = (d) => (d * Math.PI) / 180;
const lin2s = (v) => (v <= 0.0031308 ? 12.92 * v : 1.055 * v ** (1 / 2.4) - 0.055);
const s2lin = (v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
const clamp = (x) => Math.min(1, Math.max(0, x));

const rawLinear = ([L, C, h]) => {
  const a = C * Math.cos(rad(h)), b = C * Math.sin(rad(h));
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ];
};
const linear = (c) => rawLinear(c).map(clamp);
const inGamut = (c) => rawLinear(c).every((v) => v >= -0.0005 && v <= 1.0005);
const oklab = ([r, g, b]) => {
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [
    0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
  ];
};
const lum = ([r, g, b]) => 0.2126 * r + 0.7152 * g + 0.0722 * b;
const ratio = (a, b) => {
  const [lo, hi] = [lum(a), lum(b)].sort((x, y) => x - y);
  return (hi + 0.05) / (lo + 0.05);
};
// One colour over another, in sRGB as the browser does it.
const over = (top, alpha, under) =>
  top.map((v, i) => s2lin(alpha * lin2s(v) + (1 - alpha) * lin2s(under[i])));

// Machado, Oliveira and Fernandes 2009, severity 1.
const CVD = {
  protan: [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
  deutan: [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.01182, 0.04294, 0.968881]],
  tritan: [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.3039]],
};
const see = (m, c) => m.map((row) => clamp(row[0] * c[0] + row[1] * c[1] + row[2] * c[2]));
const dist = (a, b) => {
  const [x, y] = [oklab(a), oklab(b)];
  return 100 * Math.hypot(x[0] - y[0], x[1] - y[1], x[2] - y[2]);
};
const spread = (colours) => {
  const out = { pd: 99, tri: 99, normal: 99 };
  for (let i = 0; i < colours.length; i++)
    for (let j = 0; j < i; j++) {
      const d = (k) => dist(see(CVD[k], colours[i]), see(CVD[k], colours[j]));
      out.pd = Math.min(out.pd, d("protan"), d("deutan"));
      out.tri = Math.min(out.tri, d("tritan"));
      out.normal = Math.min(out.normal, dist(colours[i], colours[j]));
    }
  return out;
};

const DEFAULTS = {
  light: [[0.45, 0.18, 260], [0.65, 0.16, 55], [0.625, 0.11, 185], [0.45, 0.19, 345], [0.675, 0.2, 300]],
  dark: [[0.525, 0.21, 260], [0.65, 0.16, 55], [0.675, 0.13, 170], [0.55, 0.21, 350], [0.69, 0.18, 300]],
};
for (const [mode, set] of Object.entries(DEFAULTS)) console.error("default", mode, spread(set.map(linear)));

let seed = 7;
const rnd = () => {
  seed = (seed * 1664525 + 1013904223) % 4294967296;
  return seed / 4294967296;
};

const HUES = {
  red: 27, orange: 45, amber: 65, yellow: 90, lime: 125, green: 148, emerald: 162, teal: 184, cyan: 215,
  sky: 238, blue: 260, indigo: 277, violet: 292, purple: 306, fuchsia: 324, pink: 350, rose: 14,
};
const css = ([L, C, h]) => `oklch(${+L.toFixed(3)} ${+C.toFixed(3)} ${+(((h % 360) + 360) % 360).toFixed(1)})`;
const maxC = (L, h, cap) => {
  let c = cap;
  while (c > 0 && !inGamut([L, c, h])) c -= 0.002;
  return Math.max(0, c);
};

// Accents: the lightest one in light, near its natural lightness in dark, that still reads with its text
// on it at rest, hovered (90 %) and as a pressed bubble (80 %).
const WHITE = linear([1, 0, 0]), LIGHT_TEXT = linear([0.985, 0, 0]);
const DARK_BG = linear([0.145, 0, 0]), DARK_CARD = linear([0.205, 0, 0]);
const MUTED = linear([0.965, 0.004, 90]);
const accents = Object.entries(HUES).map(([name, h]) => {
  let light, dark;
  for (let L = 0.62; L > 0.2 && !light; L -= 0.005) {
    const c = [L, maxC(L, h, 0.25) * 0.97, h], x = linear(c);
    if (ratio(LIGHT_TEXT, over(x, 0.8, WHITE)) >= 4.6 && ratio(x, MUTED) >= 4.6) light = c;
  }
  const natural = { yellow: 0.85, amber: 0.8, lime: 0.82, green: 0.77, emerald: 0.76, teal: 0.76, cyan: 0.77 }[name] ?? 0.7;
  const text = [0.16, 0.02, h];
  for (let L = natural; L < 0.95 && !dark; L += 0.005) {
    const c = [L, maxC(L, h, 0.2) * 0.97, h], x = linear(c);
    if (ratio(linear(text), over(x, 0.8, DARK_BG)) >= 4.6 && ratio(x, linear([0.275, 0.01, 90])) >= 4.6) dark = c;
  }
  return [name, light, dark, text];
});
console.log("  @accents [");
for (const [name, light, dark, text] of accents)
  console.log(`    {"${name}", "${css(light)}", "${css(dark)}", "${css(text)}"},`);
console.log("  ]\n");

// Chart sets: the lead hue first, four companions as far apart as the rules ask, by hill climbing.
const RANGE = { light: [0.36, 0.66], dark: [0.52, 0.86] };
const ok = (mode, c) =>
  inGamut(c) && c[1] >= 0.085 && c[0] >= RANGE[mode][0] && c[0] <= RANGE[mode][1] &&
  (mode === "light" ? ratio(linear(c), WHITE) >= 3.12 : ratio(linear(c), linear([0.21, 0.012, 90])) >= 3.12);
const score = (set) => {
  const s = spread(set.map(linear));
  return Math.min(s.pd / 11, s.tri / 11, s.normal / 19, 1.1) + 0.02 * set.reduce((n, c) => n + Math.min(c[1], 0.17), 0);
};
const climb = (mode, start, steps, hueRoom) => {
  let best = start, value = score(start);
  for (let i = 0; i < steps; i++) {
    const k = Math.floor(rnd() * 5), heat = 1 - i / steps;
    const next = best.map((c) => [...c]);
    next[k][0] += (rnd() - 0.5) * 0.16 * (heat + 0.1);
    next[k][1] += (rnd() - 0.5) * 0.1 * (heat + 0.1);
    next[k][2] += (rnd() - 0.5) * (k === 0 ? 4 : 60) * (heat + 0.1);
    const home = start[k][2], room = k === 0 ? 5 : hueRoom;
    next[k][2] = Math.min(home + room, Math.max(home - room, next[k][2]));
    if (!ok(mode, next[k])) continue;
    const v = score(next);
    if (v > value) [best, value] = [next, v];
  }
  return best;
};
const seedFor = (mode, h) => {
  const L = mode === "light" ? [0.5, 0.62, 0.45, 0.63, 0.5] : [0.62, 0.75, 0.58, 0.78, 0.62];
  return [0, 144, 216, 72, 288].map((d, i) => {
    let c = [L[i], 0.1, (h + d) % 360], l = L[i];
    c[1] = maxC(l, c[2], 0.17);
    while (!ok(mode, c) && c[0] > 0.3 && c[0] < 0.9) { c[0] += mode === "light" ? -0.01 : 0.01; c[1] = maxC(c[0], c[2], 0.17); }
    return c;
  });
};
console.log("  @chart_sets [");
for (const [name, h] of Object.entries(HUES)) {
  const pick = (mode, starts, room) =>
    starts.map((s) => climb(mode, s, 1500, room)).sort((a, b) => score(b) - score(a))[0];
  const light = pick("light", [seedFor("light", h), seedFor("light", h)], 40);
  const start = light.map((c) => {
    let d = [mode2(c[0]), c[1], c[2]];
    d[1] = maxC(d[0], d[2], Math.max(0.09, c[1]));
    while (!ok("dark", d) && d[0] < 0.86) { d[0] += 0.01; d[1] = maxC(d[0], d[2], Math.max(0.09, c[1])); }
    return d;
  });
  const dark = pick("dark", [start, start], 12);
  const s = (set) => { const x = spread(set.map(linear)); return [x.pd, x.tri, x.normal].map((n) => n.toFixed(1)).join("/"); };
  console.error(name.padEnd(9), "light", s(light), " dark", s(dark));
  console.log(`    {"${name}",\n     ~w[${light.map(css).join("|")}],\n     ~w[${dark.map(css).join("|")}]},`);
}
console.log("  ]");
function mode2(L) { return Math.min(0.84, L + 0.12); }
