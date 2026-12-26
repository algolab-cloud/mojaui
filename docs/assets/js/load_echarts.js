// Fetches the chart library when the first chart is on the page (the `chart`
// component calls `window.loadEcharts`), so a page without one never downloads it.
// `echarts.js` is a file of its own beside `app.js`; the root layout says where, in
// `data-echarts` on the script tag, for its name changes with each release.
const src = document.currentScript?.dataset.echarts || "/assets/js/echarts.js"
let loading

window.loadEcharts = () =>
  (loading ??= new Promise((resolve, reject) => {
    const script = document.createElement("script")
    script.src = src
    script.onload = resolve
    script.onerror = () => {
      // The next chart, or the next change of this one, tries again.
      loading = null
      script.remove()
      reject(new Error(`${src} did not load`))
    }
    document.head.append(script)
  }))

// A page that comes with a chart does not wait for the socket to open.
if (!window.echarts && document.querySelector("[data-slot=chart]"))
  window.loadEcharts().catch(() => {})
