// The picture that a chat or a search engine shows beside a link to the site, in each language:
//
//   node scripts/social-picture.mjs [http://127.0.0.1:4000]
//
// The docs site must be running, and `e2e/` installed (its Playwright and Chromium are used).
// The words are the home page's own, and so are the tiles. It writes 1200 by 630 to
// docs/priv/static/images/social.png and social-sw.png, and the icon of a phone's home screen.
// Run it again when the home page says something else.
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));
const { chromium } = createRequire(root + "e2e/package.json")("@playwright/test");
const site = process.argv[2] ?? "http://127.0.0.1:4000";
const out = root + "docs/priv/static/images/";
const columns = [["color_picker", "time_chart"], ["card", "sortable"]];

const browser = await chromium.launch();
let mark;
for (const [locale, name] of [["en", "social"], ["sw", "social-sw"]]) {
  const large = await browser.newPage({
    viewport: { width: 1440, height: 900 },
    deviceScaleFactor: 2,
    colorScheme: "dark",
    reducedMotion: "reduce",
  });
  await large.goto(`${site}/?locale=${locale}`);
  await large.waitForSelector("[data-phx-main].phx-connected");
  await large.waitForTimeout(1500);
  const words = await large.evaluate(() => ({
    title: document.querySelector("#home-title").innerText,
    text: document.querySelector("#tagline").innerText,
    logo: document.querySelector("#brand").innerHTML,
  }));
  mark = words.logo.match(/<svg[\s\S]*?<\/svg>/)[0];
  // The header stays on top of the page and would be in the pictures.
  await large.addStyleTag({ content: "header { visibility: hidden }" });
  const tiles = {};
  for (const tile of columns.flat())
    tiles[tile] = (await large.locator(`[data-tile=${tile}]`).screenshot()).toString("base64");
  await large.close();

  const page = await browser.newPage({ viewport: { width: 1200, height: 630 }, colorScheme: "dark" });
  await page.goto(`${site}/?locale=${locale}`);
  await page.waitForSelector("[data-phx-main].phx-connected");
  // The bar of a page that loads.
  await page.addStyleTag({ content: "canvas { display: none }" });
  await page.evaluate(({ words, tiles, columns }) => {
    const column = (names, up) =>
      `<div style="display:grid;align-content:start;gap:16px;width:300px;margin-top:${up}px">${names
        .map((n) => `<img style="width:100%;display:block" src="data:image/png;base64,${tiles[n]}">`)
        .join("")}</div>`;
    document.body.innerHTML = `
      <div style="position:fixed;inset:0;z-index:99;overflow:hidden;background:var(--background)">
        <div style="position:absolute;inset:0 auto 0 64px;width:470px;display:flex;flex-direction:column;justify-content:center;gap:28px">
          <div id="mark" style="display:flex;align-items:center;gap:12px;font-size:32px;font-weight:600">${words.logo}</div>
          <div style="font-size:54px;line-height:1.08;font-weight:600;letter-spacing:-.03em;text-wrap:balance">${words.title}</div>
          <div style="font-size:22px;line-height:1.45;color:var(--muted-foreground);text-wrap:pretty">${words.text}</div>
        </div>
        <div style="position:absolute;top:0;left:580px;display:flex;gap:16px">
          ${column(columns[0], -28)}${column(columns[1], 48)}
        </div>
      </div>`;
    const svg = document.querySelector("#mark svg");
    svg.style.width = svg.style.height = "48px";
  }, { words, tiles, columns });
  await page.evaluate(() => Promise.all([...document.images].map((i) => i.decode())));
  await page.screenshot({ path: `${out}${name}.png` });
  await page.close();
}

const icon = await browser.newPage({ viewport: { width: 180, height: 180 } });
await icon.setContent(
  `<body style="margin:0;height:180px;display:grid;place-items:center;background:#0a0a0a;color:#fafafa">${mark}
   <style>svg{width:124px;height:124px}</style></body>`,
);
await icon.screenshot({ path: `${out}touch-icon.png` });
await browser.close();

for (const name of ["social", "social-sw", "touch-icon"])
  console.log(`${name}.png ${Math.round(readFileSync(`${out}${name}.png`).length / 1024)} KB`);
