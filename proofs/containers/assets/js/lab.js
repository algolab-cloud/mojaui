// M0-01 lab helpers: UI SDK upgrade, attribute snapshots, and the
// wrapper-to-property mirror (a minimal version of plan 6.2's runtime).

// The attributes UI SDK owns: plan 6.1's ignore list, plus style.
const OWNED = /^(role|aria-.*|data-.*|tabindex|popover|open|inert|hidden|style)$/
// Attributes the server renders on purpose, left out of the comparison.
const SERVER = /^(data-lab-.*|data-phx-.*)$/

export async function upgrade() {
  await Promise.all([
    import("@ui-sdk/web/dialog"),
    import("@ui-sdk/web/popover"),
    import("@ui-sdk/web/tabs"),
    import("@ui-sdk/web/alert-dialog"),
    import("@ui-sdk/web/drawer"),
    import("@ui-sdk/web/command"),
  ])
  await Promise.all(["ui-dialog", "ui-popover", "ui-tabs", "ui-alert-dialog", "ui-drawer", "ui-command"].map((t) => customElements.whenDefined(t)))
  // Let the elements finish their first render (attributes are written in
  // connectedCallback and in the frame after it).
  await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)))
  document.querySelectorAll("[data-lab-root]").forEach(apply)
}

// { "<data-lab-part>": { attr: value, ... } } for every part on the page.
export function snapshot() {
  const out = {}
  document.querySelectorAll("[data-lab-part]").forEach((el) => {
    const attrs = {}
    for (const {name, value} of el.attributes) {
      // UI SDK numbers its CSS anchor names per page load (--ui-anchor-1, -2...):
      // a fresh copy after navigation gets the next number.
      if (OWNED.test(name) && !SERVER.test(name)) attrs[name] = value.replace(/--ui-anchor-\d+/g, "--ui-anchor-N")
    }
    out[el.getAttribute("data-lab-part")] = attrs
  })
  return out
}

// Server state lives on the wrapper (data-lab-open, data-lab-value); write it
// into the UI SDK root's property when it differs. A property write fires no
// change event, so it is never echoed back to the server.
function apply(wrapper) {
  const el = wrapper.firstElementChild
  if (!el || !el.localName.startsWith("ui-")) return
  if (wrapper.hasAttribute("data-lab-open")) {
    const next = wrapper.getAttribute("data-lab-open") === "true"
    if (el.open !== next) el.open = next
  }
  if (wrapper.hasAttribute("data-lab-value")) {
    const next = wrapper.getAttribute("data-lab-value")
    if (el.value !== next) el.value = next
  }
}

export function startMirror() {
  new MutationObserver((records) => {
    for (const r of records) {
      if (r.type === "attributes") apply(r.target)
      else r.addedNodes.forEach((n) => n.querySelectorAll && n.querySelectorAll("[data-lab-root]").forEach(apply))
    }
  }).observe(document.documentElement, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: ["data-lab-open", "data-lab-value"],
  })
}
