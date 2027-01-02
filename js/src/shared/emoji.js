// Puts the list of emoji and the names of one language together, and leaves out what this
// device cannot draw: an emoji that is newer than its font, or flags on Windows.
import list from "./emoji_list.js";

const WORDS = {
  en: () => import("./emoji_en.js"),
  sw: () => import("./emoji_sw.js"),
};
const loaded = {};

/** "👋~^13" → { emoji: "👋", tone: "👋*", version: 13 } */
export function read(text) {
  const [, emoji, tone, version] = text.match(
    /^([^~^]+)(~[^^]*)?(?:\^(.+))?$/u,
  );
  return {
    emoji,
    // `*` is where the tone goes; a tone takes the place of the variation selector
    tone: tone && (tone.slice(1) || `${emoji.replace(/\u{FE0F}/gu, "")}*`),
    version: Number(version ?? 0),
  };
}

/** The groups, each `[key, [{ emoji, tone, name, words }]]`, named in `locale` or in English. */
export async function load(locale) {
  const lang = WORDS[locale?.split(/[-_]/)[0]] ? locale.split(/[-_]/)[0] : "en";
  const lines = await (loaded[lang] ??= WORDS[lang]().then(
    (m) => m.default.split("\n"),
    (error) => {
      delete loaded[lang];
      throw error;
    },
  ));
  const draws = drawable();
  let n = 0;
  return list
    .map(([key, text]) => [
      key,
      text.split(" ").flatMap((one) => {
        const { emoji, tone, version } = read(one);
        const [name, ...words] = lines[n++].split("|");
        return draws(emoji, version, key) ? [{ emoji, tone, name, words }] : [];
      }),
    ])
    .filter(([, items]) => items.length);
}

// One emoji of each version stands for the others of it.
export function drawable(look = looker()) {
  const known = new Map();
  const ask = (key, emoji) => {
    if (!known.has(key)) known.set(key, look(emoji));
    return known.get(key);
  };
  // No colour at all, as where there is no canvas: only what every device has had for years.
  const colour = look("😀");
  return (emoji, version, group) => {
    if (!colour) return version < 13;
    if (
      group === "flags" &&
      /^[\u{1F1E6}-\u{1F1FF}]/u.test(emoji) &&
      !ask("flag", "🇹🇿")
    )
      return false;
    return version < 13 || ask(version, emoji);
  };
}

// An emoji has its own colours and is as wide as any other. What a font does not have is a
// box in the colour of the text, or its parts side by side.
function looker() {
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = 24;
  const ctx = canvas.getContext("2d", { willReadFrequently: true });
  if (!ctx) return () => false;
  ctx.font =
    '16px "Apple Color Emoji","Segoe UI Emoji","Noto Color Emoji",sans-serif';
  ctx.textBaseline = "top";
  ctx.fillStyle = "red";
  const wide = ctx.measureText("😀").width;
  return (emoji) => {
    if (ctx.measureText(emoji).width > wide * 1.5) return false;
    ctx.clearRect(0, 0, 24, 24);
    ctx.fillText(emoji, 2, 2);
    const { data } = ctx.getImageData(0, 0, 24, 24);
    for (let i = 0; i < data.length; i += 4)
      if (data[i + 3] > 100 && (data[i + 1] > 60 || data[i + 2] > 60))
        return true;
    return false;
  };
}
