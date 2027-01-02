// Fetches the emoji and their names when the first `emoji_picker` shows (its hook calls
// `window.mojaEmoji`), as load_rich_text.js does for the editor.
const src = document.currentScript?.dataset.emoji || "/assets/js/emoji.js"
let loading

window.mojaEmoji = (locale) =>
  (loading ??= new Promise((resolve, reject) => {
    const script = document.createElement("script")
    script.src = src
    // The file puts its own function in the place of this one.
    script.onload = () => resolve(window.mojaEmoji)
    script.onerror = () => {
      loading = null
      script.remove()
      reject(new Error(`${src} did not load`))
    }
    document.head.append(script)
  })).then((load) => load(locale))
