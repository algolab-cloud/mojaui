// The emoji of `emoji_picker`, with their names. The component's own hook asks for them when
// the first picker shows, so a host that splits its bundle downloads them only there, and
// only in the language of the page.
let loading;

window.mojaEmoji = (locale) =>
  (loading ??= import("./shared/emoji.js").catch((error) => {
    // the next picker tries again
    loading = null;
    throw error;
  })).then(({ load }) => load(locale));
