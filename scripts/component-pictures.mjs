// The pictures of the new components, for their cards on `/components` and the home page,
// light and dark:
//
//   node scripts/component-pictures.mjs [http://127.0.0.1:4000] [name …]
//
// The docs site must be running, and `e2e/` installed (its Playwright and Chromium are
// used). Each is drawn in a window that suits its size and kept at 640 by 400 in
// docs/priv/static/images/components/. Run it again when a component looks different; a
// test says when a picture of `MojaUIDocs.Nav.new/0` is missing.
import { mkdirSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));
const { chromium } = createRequire(root + "e2e/package.json")("@playwright/test");
const [site = "http://127.0.0.1:4000", ...only] = process.argv.slice(2);
const out = root + "docs/priv/static/images/components/";
mkdirSync(out, { recursive: true });

// name: [example, width of the window, what to press first]
const pictures = {
  scheduler: ["crew", 1200],
  rich_text: ["basic", 640],
  image_cropper: ["avatar", 640],
  emoji_picker: ["basic", 640],
  event_calendar: ["week", 960],
  gantt: ["project", 960],
  kanban: ["basic", 800],
  spreadsheet: ["budget", 720],
  sortable: ["basic", 480],
  color_picker: ["inline", 480],
  filter_builder: ["basic", 640],
  cascader: ["basic", 560, "button[aria-haspopup]"],
  cell_chart: ["table", 640],
  signature_pad: ["saved", 480],
  animated_number: ["basic", 400],
  file_type: ["basic", 480],
  scroll_spy: ["basic", 640],
  icon_tile: ["variants", 400],
  hold_button: ["basic", 320],
  swap: ["basic", 320],
  copy_button: ["basic", 320],
};
// Narrower than their window: they stand in the middle of it.
const middle = new Set(["animated_number", "cascader", "color_picker", "hold_button", "icon_tile", "swap"]);
const jobs = Object.keys(pictures)
  .filter((name) => !only.length || only.includes(name))
  .flatMap((name) => ["light", "dark"].map((theme) => [name, theme]));
const count = jobs.length;

const browser = await chromium.launch();
async function worker() {
  for (let job; (job = jobs.shift()); ) {
    const [name, theme] = job;
    const [example, width, press] = pictures[name];
    const context = await browser.newContext({
      viewport: { width, height: (width * 5) / 8 },
      deviceScaleFactor: 1280 / width,
      colorScheme: theme,
      reducedMotion: "reduce",
    });
    const page = await context.newPage();
    const response = await page.goto(
      `${site}/examples/${name}/${example}?frame=center&locale=en&theme=${theme}`,
    );
    if (response.status() !== 200) throw new Error(`${name}: ${response.status()}`);
    await page.waitForSelector("[data-phx-main].phx-connected");
    await page.waitForTimeout(500);
    // What is higher than the window begins at the top, and a popup needs the room below.
    await page.evaluate(({ press, middle }) => {
      const main = document.querySelector("[data-phx-main] main, main") ?? document.body;
      for (const el of [main, ...main.querySelectorAll(".min-h-svh")])
        if (press || el.scrollHeight > innerHeight) el.style.alignItems = "flex-start";
      const box = main.matches(".min-h-svh") ? main : main.querySelector(".min-h-svh");
      if (middle && box) {
        box.style.justifyContent = "center";
        for (const el of box.children) el.style.width = "fit-content";
      }
      scrollTo(0, 0);
    }, { press, middle: middle.has(name) });
    if (press) await page.locator(press).first().click();
    await page.waitForTimeout(500);
    const png = (await page.screenshot()).toString("base64");
    const webp = await page.evaluate(async (png) => {
      const image = new Image();
      image.src = "data:image/png;base64," + png;
      await image.decode();
      const canvas = Object.assign(document.createElement("canvas"), { width: 640, height: 400 });
      const context = canvas.getContext("2d");
      context.imageSmoothingQuality = "high";
      context.drawImage(image, 0, 0, 640, 400);
      return canvas.toDataURL("image/webp", 0.88).split(",")[1];
    }, png);
    writeFileSync(`${out}${name}-${theme}.webp`, Buffer.from(webp, "base64"));
    await context.close();
  }
}
await Promise.all([worker(), worker()]);
await browser.close();
console.log(`${count} pictures`);
