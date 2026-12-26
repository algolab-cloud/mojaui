// The small pictures of the blocks that `/blocks` shows on a phone, light and dark:
//
//   node scripts/block-pictures.mjs [http://127.0.0.1:4000] [name …]
//
// The docs site must be running, and `e2e/` installed (its Playwright and Chromium
// are used). Each block's first example is drawn at 1440 by 900, as a visitor's
// computer shows it, and kept at 800 by 500 in docs/priv/static/images/blocks/.
// Run it again when a block looks different; a test says when a picture is missing.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));
const { chromium } = createRequire(root + "e2e/package.json")("@playwright/test");
const [site = "http://127.0.0.1:4000", ...only] = process.argv.slice(2);
const out = root + "docs/priv/static/images/blocks/";
mkdirSync(out, { recursive: true });

const registry = JSON.parse(readFileSync(root + "priv/registry/registry.json", "utf8"));
const names = (registry.components ?? registry)
  .filter((c) => c.block && (!only.length || only.includes(c.name)))
  .map((c) => c.name);
const jobs = names.flatMap((name) => ["light", "dark"].map((theme) => [name, theme]));

// The same address as the frame of the gallery (MojaUIDocsWeb.BlockFrame).
const frames = new Map();
for (const group of ["sidebar", "sign-in", "sign-up", "dashboard", "app"]) {
  const html = await (await fetch(`${site}/blocks/${group}?locale=en`)).text();
  for (const [, src, name] of html.matchAll(/src="(\/examples\/(\w+)\/basic\?[^"]+)"/g))
    frames.set(name, src.replaceAll("&amp;", "&"));
}

const browser = await chromium.launch();
async function worker() {
  for (let job; (job = jobs.shift()); ) {
    const [name, theme] = job;
    const context = await browser.newContext({
      viewport: { width: 1440, height: 900 },
      colorScheme: theme,
      reducedMotion: "reduce",
    });
    const page = await context.newPage();
    const response = await page.goto(`${site}${frames.get(name)}&theme=${theme}`);
    if (response.status() !== 200) throw new Error(`${name}: ${response.status()}`);
    await page.waitForSelector("[data-phx-main].phx-connected");
    await page.waitForFunction(() => !document.querySelector("[data-slot=chart] [data-state=loading]"));
    await page.waitForTimeout(700);
    const png = (await page.screenshot()).toString("base64");
    const webp = await page.evaluate(async (png) => {
      const image = new Image();
      image.src = "data:image/png;base64," + png;
      await image.decode();
      const canvas = Object.assign(document.createElement("canvas"), { width: 800, height: 500 });
      const context = canvas.getContext("2d");
      context.imageSmoothingQuality = "high";
      context.drawImage(image, 0, 0, 800, 500);
      return canvas.toDataURL("image/webp", 0.86).split(",")[1];
    }, png);
    writeFileSync(`${out}${name}-${theme}.webp`, Buffer.from(webp, "base64"));
    await context.close();
  }
}
await Promise.all([worker(), worker(), worker()]);
await browser.close();
console.log(`${names.length} blocks, ${names.length * 2} pictures`);
