// Fetches the chart library once a chart is near the screen and the page has been
// painted (the `chart` component calls `window.loadEcharts`), so a page without one
// never downloads it, and the text of a page with one does not wait for it. A chart's
// box has its height from the start: nothing moves when it is drawn.
// `echarts.js` is a file of its own beside `app.js`; the root layout says where, in
// `data-echarts` on the script tag, for its name changes with each release.
const src = document.currentScript?.dataset.echarts || "/assets/js/echarts.js"
const CHART = "[data-slot=chart]"
let loading

const near = () =>
  new Promise((resolve) => {
    const seen = new IntersectionObserver(
      (entries) => {
        if (!entries.some((entry) => entry.isIntersecting)) return
        seen.disconnect()
        watch = null
        requestAnimationFrame(() => setTimeout(resolve))
      },
      {rootMargin: "600px 0px"},
    )
    watch = () => document.querySelectorAll(CHART).forEach((chart) => seen.observe(chart))
  })
let watch

const fetchScript = () =>
  new Promise((resolve, reject) => {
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
  })

window.loadEcharts = () => {
  loading ??= near().then(fetchScript)
  // Charts that came since the last call count too.
  watch?.()
  return loading
}

// A page that comes with a chart does not wait for the socket to open.
if (!window.echarts && document.querySelector(CHART)) window.loadEcharts().catch(() => {})
