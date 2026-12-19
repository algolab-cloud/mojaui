// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/env.js
var isBrowser = typeof window !== "undefined" && typeof document !== "undefined";
function isIOS() {
  return isBrowser && (/iP(hone|ad|od)/.test(navigator.platform) || navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
}
function isAndroid() {
  return isBrowser && /Android/i.test(navigator.userAgent);
}
function isRTL(el) {
  return !!el && isBrowser && getComputedStyle(el).direction === "rtl";
}
function cssSupports(property, value) {
  return typeof CSS !== "undefined" && typeof CSS.supports === "function" && CSS.supports(property, value);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/sides.js
var isLogical = (side) => side === "start" || side === "end" || side === "inline-start" || side === "inline-end";
function physicalSide(side, rtl = false) {
  if (side === "start" || side === "inline-start") {
    return rtl ? "right" : "left";
  }
  if (side === "end" || side === "inline-end") {
    return rtl ? "left" : "right";
  }
  return side;
}
var opposite = {
  top: "bottom",
  bottom: "top",
  left: "right",
  right: "left"
};

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/drag-and-drop/pointer.js
var followed = /* @__PURE__ */ new WeakSet();
var isDragPress = (event) => followed.has(event);
function swallowNextClick(doc, untilRelease = false, pointerId, spared = []) {
  const view = doc.defaultView ?? window;
  const ours = (event) => pointerId === void 0 || !("pointerId" in event) || event.pointerId === pointerId;
  const swallow = (event) => {
    if (!ours(event)) {
      return;
    }
    if (!spared.some((el) => el.contains(event.target))) {
      event.preventDefault();
      event.stopPropagation();
    }
    doc.removeEventListener("click", swallow, true);
    doc.removeEventListener("auxclick", swallow, true);
  };
  const forget = () => {
    doc.removeEventListener("click", swallow, true);
    doc.removeEventListener("auxclick", swallow, true);
    doc.removeEventListener("pointerdown", press, true);
    doc.removeEventListener("pointerup", release, true);
    doc.removeEventListener("pointercancel", release, true);
  };
  const press = (event) => ours(event) && forget();
  const release = (event) => ours(event) && view.setTimeout(forget);
  doc.addEventListener("click", swallow, true);
  doc.addEventListener("auxclick", swallow, true);
  doc.addEventListener("pointerdown", press, true);
  if (!untilRelease) {
    return view.setTimeout(forget);
  }
  doc.addEventListener("pointerup", release, true);
  doc.addEventListener("pointercancel", release, true);
}

export {
  isBrowser,
  isIOS,
  isAndroid,
  isRTL,
  cssSupports,
  isLogical,
  physicalSide,
  opposite,
  isDragPress,
  swallowNextClick
};
