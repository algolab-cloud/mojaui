// The seed of js/src/runtime.js (plan 6.2), as far as proof M0-03 needs it.
//
// One MutationObserver watches the data-moja-* attributes that LiveView still
// merges on a phx-update="ignore" wrapper, and writes them to the UI SDK
// element (the wrapper's [data-moja-el] child) as properties. A property write
// fires no UI SDK event, so nothing is echoed back to the server.
//
//   data-moja-value        -> el.value (only when it differs)
//   data-moja-value-label  -> the label itemToLabel returns for that value
//   data-moja-items        -> el.items, from {"seq": n, "items": [...]};
//                             a reply older than the last one applied is dropped
//   data-moja-text         -> the words of the result announcement (no English
//                             from UI SDK reaches the user)

const ATTRS = [
  "data-moja-value",
  "data-moja-value-label",
  "data-moja-items",
  "data-moja-text",
];

function state(el) {
  if (!el.__moja) {
    el.__moja = {
      sent: 0,
      applied: 0,
      labels: new Map(),
      dropped: 0,
      texts: {},
      stale: false,
    };
  }
  return el.__moja;
}

function element(root) {
  return root.querySelector("[data-moja-el]");
}

function syncText(root, el, st) {
  try {
    st.texts = JSON.parse(root.dataset.mojaText || "{}");
  } catch (_e) {
    st.texts = {};
  }
  const t = st.texts;
  el.announcement = (change) => {
    if (change.type !== "results") return null;
    if (change.loading) return t.loading ?? null;
    if (change.count === 0) return t.no_results ?? null;
    if (change.count === 1) return t.one_result ?? null;
    return (t.results ?? "").replace("{count}", String(change.count));
  };
}

function syncLabel(root, el, st) {
  const value = root.dataset.mojaValue;
  const label = root.dataset.mojaValueLabel;
  if (value && label) st.labels.set(value, label);
  if (!el.__mojaLabelFn) {
    el.__mojaLabelFn = true;
    el.itemToLabel = (v) => st.labels.get(v) ?? String(v ?? "");
  }
}

function syncValue(root, el, st) {
  // While the socket is down or rejoining, the server's value is not trusted
  // (see the hook's disconnected/reconnected callbacks).
  if (st.stale) return;
  const next = root.dataset.mojaValue ?? null;
  if ((el.value ?? null) !== next) el.value = next;
}

function syncItems(root, el, st) {
  const raw = root.dataset.mojaItems;
  if (!raw) return;
  let payload;
  try {
    payload = JSON.parse(raw);
  } catch (_e) {
    return;
  }
  const seq = Number(payload.seq ?? 0);
  // The sequence check: replies arrive out of order, so a reply older than the
  // last one applied is dropped.
  if (seq < st.applied) {
    st.dropped += 1;
    return;
  }
  if (seq === st.applied && st.appliedRaw === raw) return;
  st.applied = seq;
  st.appliedRaw = raw;
  for (const item of payload.items || []) st.labels.set(item.value, item.label);
  el.items = payload.items || [];
  if (seq >= st.sent) el.setAttribute("status", "idle");
}

function sync(root, names = ATTRS) {
  const el = element(root);
  if (!el) return;
  const st = state(el);
  if (names.includes("data-moja-text")) syncText(root, el, st);
  if (
    names.includes("data-moja-value-label") ||
    names.includes("data-moja-value")
  ) {
    syncLabel(root, el, st);
  }
  if (names.includes("data-moja-items")) syncItems(root, el, st);
  if (names.includes("data-moja-value")) syncValue(root, el, st);
}

if (!window.MojaRuntimeSeed) {
  const observer = new MutationObserver((records) => {
    const byRoot = new Map();
    for (const { target, attributeName } of records) {
      if (!target.hasAttribute("data-moja-root")) continue;
      if (!byRoot.has(target)) byRoot.set(target, new Set());
      byRoot.get(target).add(attributeName);
    }
    // Label before value, so a server-set value shows its label at once.
    for (const [root, names] of byRoot) sync(root, [...names]);
  });
  observer.observe(document.documentElement, {
    subtree: true,
    attributes: true,
    attributeFilter: ATTRS,
  });
  window.MojaRuntimeSeed = { sync, state };
}

export default window.MojaRuntimeSeed;
