// Audio player (class B) over a plain <audio>: play and pause, the position
// slider's keys, speed, download, one at a time, loading and errors, a playing
// sound across server patches and a reconnect, and axe in both themes.
import { test, expect } from "../fixtures/moja";
import type { Page } from "@playwright/test";

const EXAMPLES = ["basic", "list", "states"] as const;

/** A short, quiet tone as a WAV file: 8 kHz, one channel, 8 bit. */
function wav(seconds: number): Buffer {
  const rate = 8000;
  const data = Buffer.alloc(rate * seconds);
  for (let n = 0; n < data.length; n++) {
    data[n] = Math.round(128 + 30 * Math.sin((2 * Math.PI * 440 * n) / rate));
  }
  const head = Buffer.alloc(44);
  head.write("RIFF", 0);
  head.writeUInt32LE(36 + data.length, 4);
  head.write("WAVEfmt ", 8);
  head.writeUInt32LE(16, 16);
  head.writeUInt16LE(1, 20);
  head.writeUInt16LE(1, 22);
  head.writeUInt32LE(rate, 24);
  head.writeUInt32LE(rate, 28);
  head.writeUInt16LE(1, 32);
  head.writeUInt16LE(8, 34);
  head.write("data", 36);
  head.writeUInt32LE(data.length, 40);
  return Buffer.concat([head, data]);
}

const player = (page: Page, id: string) => page.locator(`#${id}`);
const audio = (page: Page, id: string) => page.locator(`#${id}-audio`);
const position = (page: Page, id: string) => page.locator(`#${id}-position`);
const currentTime = (page: Page, id: string) =>
  audio(page, id).evaluate((a: HTMLAudioElement) => a.currentTime);
const paused = (page: Page, id: string) =>
  audio(page, id).evaluate((a: HTMLAudioElement) => a.paused);
const ready = (page: Page, id: string) =>
  expect
    .poll(() => audio(page, id).evaluate((a: HTMLAudioElement) => a.readyState))
    .toBeGreaterThan(0);

/**
 * These tests run on people's own machines, so nothing may reach the speaker.
 * Every `play()` mutes its element first; muted sound still runs its clock, so
 * playing, the time and one-at-a-time are still really tested. It covers the
 * sounds made here and the examples' own. (Headless Chromium is also started
 * with `--mute-audio`; WebKit has no such switch.)
 */
// `@sound`: the sound has to play. scripts/pages-check.sh leaves these out, and says so, where
// the browser plays none even on a blank page (static/sound.mjs).
test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    const play = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function () {
      this.muted = true;
      this.volume = 0;
      return play.call(this);
    };
  });
});

test.describe("axe", () => {
  for (const example of EXAMPLES) {
    test(`audio_player/${example} passes axe in both themes`, async ({
      page,
      gotoExample,
      axeCheck,
      forEachTheme,
    }) => {
      await forEachTheme(async (theme) => {
        await gotoExample("audio_player", example, { theme });
        await expect(
          page.locator('[data-slot="audio-player"]').first()
        ).toBeVisible();
        await axeCheck(page);
      });
    });
  }
});

test("play and pause from the keyboard, and the button says which", { tag: "@sound" }, async ({
  page,
  gotoExample,
}) => {
  await gotoExample("audio_player", "basic");
  await ready(page, "example-one");
  const root = player(page, "example-one");
  await expect(root).toHaveRole("group");
  await expect(root).toHaveAccessibleName("Voice note");

  const toggle = root.getByRole("button", { name: "Play Voice note" });
  await toggle.press("Enter");
  await expect(root).toHaveAttribute("data-state", "playing");
  // No test may be heard: see `silence` above.
  await expect(audio(page, "example-one")).toHaveJSProperty("muted", true);
  await expect.poll(() => currentTime(page, "example-one")).toBeGreaterThan(0.3);
  await root.getByRole("button", { name: "Pause Voice note" }).press("Space");
  await expect(root).toHaveAttribute("data-state", "paused");
  expect(await paused(page, "example-one")).toBe(true);
});

test("the position slider moves by the keys and says the time", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("audio_player", "basic");
  await ready(page, "example-one");
  const slider = position(page, "example-one");
  await expect(slider).toHaveAccessibleName("Position in Voice note");
  await slider.focus();
  await page.keyboard.press("ArrowRight");
  await expect.poll(() => currentTime(page, "example-one")).toBeCloseTo(5, 0);
  await expect(slider).toHaveAttribute("aria-valuetext", "0:05 of 0:12");
  await page.keyboard.press("ArrowLeft");
  await expect.poll(() => currentTime(page, "example-one")).toBeCloseTo(0, 0);
  await page.keyboard.press("End");
  await expect(slider).toHaveAttribute("aria-valuetext", "0:12 of 0:12");
  await page.keyboard.press("Home");
  await expect(player(page, "example-one")).toContainText("0:00 / 0:12");
});

test("in right-to-left the left arrow moves on", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("audio_player", "basic");
  await ready(page, "example-one");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  await position(page, "example-one").focus();
  await page.keyboard.press("ArrowLeft");
  await expect.poll(() => currentTime(page, "example-one")).toBeCloseTo(5, 0);
});

test("speed, download, and both stay after server patches", { tag: "@sound" }, async ({
  page,
  gotoExample,
}) => {
  await gotoExample("audio_player", "basic");
  await ready(page, "example-one");
  const root = player(page, "example-one");
  await root.getByLabel("Speed of Voice note").selectOption("1.5");
  await root.getByRole("button", { name: "Play Voice note" }).click();
  await expect
    .poll(() =>
      audio(page, "example-one").evaluate(
        (a: HTMLAudioElement) => a.playbackRate
      )
    )
    .toBe(1.5);

  const tick = page.getByTestId("tick");
  const before = Number(await tick.textContent());
  await expect
    .poll(async () => Number(await tick.textContent()))
    .toBeGreaterThanOrEqual(before + 2);
  await expect(root).toHaveAttribute("data-state", "playing");
  await expect(root.getByLabel("Speed of Voice note")).toHaveValue("1.5");
  expect(await currentTime(page, "example-one")).toBeGreaterThan(1);
  await expect(
    root.getByRole("button", { name: "Pause Voice note" })
  ).toBeVisible();
  await expect(position(page, "example-one")).not.toHaveValue("0");

  const download = root.getByRole("link", { name: "Download Voice note" });
  await expect(download).toHaveAttribute("download", "voice-note.wav");
  await expect(download).toHaveAttribute("href", /^data:audio\/wav/);
});

test("a reconnect keeps the sound where it is", async ({
  page,
  gotoExample,
  reconnect,
}) => {
  await gotoExample("audio_player", "basic");
  await ready(page, "example-one");
  await position(page, "example-one").focus();
  await page.keyboard.press("ArrowRight");
  await reconnect(page);
  await expect(player(page, "example-one")).toContainText("0:05 / 0:12");
  expect(await currentTime(page, "example-one")).toBeCloseTo(5, 0);
});

test("only one sound plays at a time", { tag: "@sound" }, async ({ page, gotoExample }) => {
  await gotoExample("audio_player", "list");
  await page.getByRole("button", { name: "Play Message 1" }).click();
  await expect(player(page, "example-1")).toHaveAttribute(
    "data-state",
    "playing"
  );
  await page.getByRole("button", { name: "Play Message 2" }).click();
  await expect(player(page, "example-2")).toHaveAttribute(
    "data-state",
    "playing"
  );
  await expect(player(page, "example-1")).toHaveAttribute(
    "data-state",
    "paused"
  );
  expect(await paused(page, "example-1")).toBe(true);
  // Rows have no speed and no download.
  await expect(page.locator("select")).toHaveCount(0);
  await expect(page.getByRole("link")).toHaveCount(0);
});

test("loading, a server error, and a sound that cannot be read", { tag: "@sound" }, async ({
  page,
  gotoExample,
}) => {
  let found = false;
  await page.route("**/missing-recording.wav", (route) =>
    found
      ? route.fulfill({ contentType: "audio/wav", body: wav(3) })
      : route.fulfill({ status: 404, body: "" })
  );
  await gotoExample("audio_player", "states");

  const loading = player(page, "example-loading");
  await expect(loading).toHaveAttribute("aria-busy", "true");
  await expect(loading.getByRole("button", { name: "Play Greeting" })).toBeDisabled();

  const server = player(page, "example-server");
  await expect(server.getByRole("alert")).toHaveText(
    "The recording is not ready yet"
  );
  await server.getByRole("button", { name: "Try again" }).click();
  await expect(page.getByTestId("asked")).toHaveText("1");

  const broken = player(page, "example-broken");
  await expect(broken).toHaveAttribute("data-state", "error");
  await expect(broken.getByRole("alert")).toHaveText(
    "This sound could not be played"
  );
  await expect(broken.getByRole("button", { name: "Play Old message" })).toBeDisabled();

  found = true;
  await broken.getByRole("button", { name: "Try again" }).press("Enter");
  await ready(page, "example-broken");
  await expect(broken).toHaveAttribute("data-state", "paused");
  await expect(broken).toContainText("0:00 / 0:03");
  await broken.getByRole("button", { name: "Play Old message" }).click();
  await expect.poll(() => currentTime(page, "example-broken")).toBeGreaterThan(0);
});

test("on a phone the controls are 40 px high", async ({
  page,
  gotoExample,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await gotoExample("audio_player", "basic");
  const root = player(page, "example-one");
  for (const target of [
    root.locator("[data-audio-toggle]"),
    root.locator("select"),
    root.getByRole("link"),
    position(page, "example-one"),
  ]) {
    expect((await target.boundingBox())!.height).toBeGreaterThanOrEqual(40);
  }
});

test("Kiswahili", async ({ page, gotoExample }) => {
  await gotoExample("audio_player", "basic", { locale: "sw" });
  await expect(
    page.getByRole("button", { name: "Cheza Ujumbe wa sauti" })
  ).toBeVisible();
  await expect(page.getByLabel("Kasi ya Ujumbe wa sauti")).toBeVisible();
});

test("right-to-left: the speed reads 1×, the slider runs from the right, play is not mirrored", async ({
  page,
  gotoExample,
}) => {
  await gotoExample("audio_player", "basic");
  await ready(page, "example-one");
  await page.evaluate(() => (document.documentElement.dir = "rtl"));
  const root = player(page, "example-one");
  // An isolate keeps the number before the sign.
  expect(await root.locator("option:checked").textContent()).toBe(
    "\u20661×\u2069"
  );
  await expect(position(page, "example-one")).toHaveCSS("direction", "rtl");
  await expect(root.locator('[data-icon="play"]')).toHaveCSS(
    "transform",
    "none"
  );
  await expect(root.locator('[data-icon="play"]')).toHaveCSS("scale", "none");
});
