// Fetches the text editor when the first `rich_text` is on the page (its hook calls
// `window.mojaRichText`), so a page without one never downloads it. `app.js` is one file here;
// with `--splitting` esbuild does the same by itself. The root layout says where the file is,
// in `data-rich-text` on the script tag, for its name changes with each release.
const src = document.currentScript?.dataset.richText || "/assets/js/rich_text.js"
let loading

window.mojaRichText = () =>
  (loading ??= new Promise((resolve, reject) => {
    const script = document.createElement("script")
    script.src = src
    // The file puts its own function in the place of this one.
    script.onload = () => window.mojaRichText().then(resolve, reject)
    script.onerror = () => {
      loading = null
      script.remove()
      reject(new Error(`${src} did not load`))
    }
    document.head.append(script)
  }))
