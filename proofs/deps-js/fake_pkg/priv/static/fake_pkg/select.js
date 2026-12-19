import {
  adoptDefaultValue,
  autoId,
  copy,
  createController,
  createParts,
  definePrimitive,
  filterAttribute,
  initialSelectState,
  itemText,
  listAttribute,
  pointerModalAttribute,
  popupKinds,
  popupState,
  renderData,
  renderListItems,
  selectAllKey,
  selectApi,
  selectArrow,
  selectClear,
  selectEmpty,
  selectItemIcons,
  selectItemIndicator,
  selectItemText,
  selectSearch,
  selectSelectAll,
  selectSlots,
  selectStatus,
  sheetPortal,
  stashedEmpty,
  syncSelectState,
  templateOf,
  valuesOf,
  wrappedButton,
  wrappedChild
} from "./chunk-ZAZTF4LP.js";
import "./chunk-HTNMJGBC.js";
import "./chunk-JH4M22HA.js";
import "./chunk-4AEZHEMY.js";
import "./chunk-HATBNPJ6.js";
import "./chunk-67NUGLQ6.js";

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/select/select.js
function createSelectController() {
  return createController();
}
var selectPrimitive = /* @__PURE__ */ definePrimitive({
  name: "select",
  options: {
    container: "value",
    value: "string",
    defaultValue: "string",
    onValueChange: "callback",
    open: "boolean",
    defaultOpen: "boolean",
    onOpenChange: "callback",
    onOpenChangeComplete: "callback",
    multiple: "boolean",
    items: "value",
    emptyItems: "value",
    query: "string",
    defaultQuery: "string",
    onQueryChange: "callback",
    filter: filterAttribute(["contains", "startsWith"], "contains"),
    status: "string",
    onLoadMore: "callback",
    announcement: "value",
    placeholder: "string",
    itemToValue: "value",
    itemToLabel: "value",
    isItemEqualToValue: "value",
    onHighlight: "callback",
    loop: "boolean",
    virtualFocus: "boolean",
    modal: pointerModalAttribute,
    presentation: "string",
    disabled: "boolean",
    readOnly: "boolean",
    required: "boolean",
    name: "string",
    form: "string",
    autoComplete: "string",
    controller: "value",
    dismissible: "boolean",
    onDismissAttempt: "callback"
  },
  state: initialSelectState,
  live: ["highlighted", "labels"],
  controlled: ["open", "value", "query"],
  sync: syncSelectState,
  api: selectApi,
  // An arrow function, so TypeScript infers the slot names before it checks the parts.
  slots: (slot) => selectSlots(slot),
  agent: {
    actions: ["setOpen", "setValue", "clear", "setQuery"],
    closed: true
  }
});
var select = selectPrimitive;

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/select.js
var owner = "ui-select";
var generated = /* @__PURE__ */ new WeakMap();
var automatic = /* @__PURE__ */ new WeakSet();
var markupLists = /* @__PURE__ */ new WeakMap();
function defineSelectElements() {
  createParts(select, {
    root: {
      tag: owner,
      defaults: { loop: true, dismissible: true },
      formAssociated: true,
      display: "contents",
      kinds: popupKinds,
      // A filter function is a property; the attribute takes the named modes.
      properties: ["filter"],
      options: (el) => {
        const data = el;
        const multiple = el.hasAttribute("multiple") && el.getAttribute("multiple") !== "false";
        const start = el.getAttribute("default-value") ?? el.getAttribute("value");
        const items = data.items ?? optionItems(el);
        const toValues = (keys) => valuesOf(keys, items, data.itemToValue);
        return {
          items,
          ...(typeof data.filter === "function" || data.filter === false) && {
            filter: data.filter
          },
          itemToValue: data.itemToValue,
          itemToLabel: data.itemToLabel,
          isItemEqualToValue: data.isItemEqualToValue,
          container: void 0,
          ...start !== null && {
            defaultValue: multiple ? toValues(listAttribute(start)) : toValues([start])[0]
          }
        };
      },
      state: {
        value: {
          get: (api) => api.getValue(),
          // A string names items by key, comma-separated with multiple.
          set: (api, value) => {
            if (typeof value !== "string") {
              return api.setValue(value);
            }
            const keys = api.internal.options().multiple ? listAttribute(value) : [value];
            const found = keys.map(
              (key) => api.internal.listbox.valueOf(key) ?? key
            );
            api.setValue(
              api.internal.options().multiple ? found : found[0] ?? null
            );
          }
        },
        query: {
          get: (api) => api.getQuery(),
          set: (api, query) => api.setQuery(query ?? "")
        },
        ...popupState
      },
      api: [
        "isOpen",
        "setOpen",
        "open",
        "close",
        "toggle",
        "getValue",
        "setValue",
        "clear",
        "getQuery",
        "setQuery",
        "focus"
      ],
      portal: sheetPortal("ui-select-viewport"),
      // Runs again whenever `items` is set.
      render(el, instance) {
        const target = el;
        const items = target.items ?? optionItems(el);
        const content = generated.get(el);
        if (!items) {
          content?.remove();
          generated.delete(el);
          return;
        }
        const { api, subscribe } = instance;
        const toKey = api.internal.keyOf;
        const template = templateOf(el);
        adoptDefaultValue(el, items, api);
        if (content) {
          content.replaceChildren(
            ...renderListItems("ui-select", items, toKey, template)
          );
          return;
        }
        const markup = el.querySelector(":scope > ui-select-content");
        if (markup && !markupLists.has(el)) {
          markupLists.set(el, markup.querySelector("ui-select-list"));
        }
        if (markupLists.has(el)) {
          renderSearched(target, api);
          return subscribe(() => renderSearched(target, api));
        }
        const created = copy(template, "ui-select-content", false);
        created.append(...renderListItems("ui-select", items, toKey, template));
        generated.set(el, created);
        el.append(created);
      }
    },
    label: { tag: "ui-select-label", display: "block" },
    // A wrapper, so the trigger stays a real button. An empty button shows the value.
    trigger: {
      tag: "ui-select-trigger",
      display: "contents",
      target: wrappedButton,
      render(el) {
        const target = wrappedButton(el);
        if (target && !target.childNodes.length) {
          target.append(document.createElement("ui-select-value"));
        }
      }
    },
    value: {
      tag: "ui-select-value",
      rebind: ["placeholder", "maxLabels", "getMoreLabel"],
      render(el) {
        if (!el.childNodes.length && !el.hasAttribute("as-child")) {
          automatic.add(el);
        }
      },
      context: (el) => ({ text: automatic.has(el) }),
      kinds: { text: null }
    },
    clear: {
      tag: "ui-select-clear",
      display: "contents",
      target: wrappedButton,
      feature: selectClear
    },
    content: { tag: "ui-select-content", kinds: popupKinds },
    list: { tag: "ui-select-list", display: "block", feature: selectSearch },
    // A wrapper, so the search field stays a real input.
    input: {
      tag: "ui-select-input",
      display: "contents",
      target: wrappedChild("input"),
      feature: selectSearch
    },
    empty: { tag: "ui-select-empty", feature: selectEmpty, ...stashedEmpty },
    status: {
      tag: "ui-select-status",
      display: "block",
      feature: selectStatus
    },
    // Its text, with what the search matched in <mark>. It holds text only.
    "item-text": {
      tag: "ui-select-item-text",
      feature: selectItemText,
      ...itemText
    },
    // Selects every item that matches, in its <ui-select-group> or in the whole list.
    "select-all": {
      tag: "ui-select-select-all",
      display: "block",
      feature: selectSelectAll,
      context: (el) => {
        const group = el.closest("ui-select-group");
        return { id: selectAllKey(group ? autoId(group) : void 0) };
      }
    },
    item: { tag: "ui-select-item", display: "block", properties: ["value"] },
    "item-indicator": {
      tag: "ui-select-item-indicator",
      feature: selectItemIndicator
    },
    // An icon inside an item. Screen readers, typeahead and the search skip it.
    "item-icon": { tag: "ui-select-item-icon", feature: selectItemIcons },
    // The selected item's icon, copied from its <ui-select-item-icon>, like before the value in the trigger.
    "value-icon": { tag: "ui-select-value-icon", feature: selectItemIcons },
    group: { tag: "ui-select-group", display: "block" },
    "group-label": { tag: "ui-select-group-label", display: "block" },
    separator: { tag: "ui-select-separator", display: "block" },
    arrow: { tag: "ui-select-arrow", display: "block", feature: selectArrow },
    "scroll-up-arrow": { tag: "ui-select-scroll-up-arrow", display: "block" },
    "scroll-down-arrow": {
      tag: "ui-select-scroll-down-arrow",
      display: "block"
    }
  });
}
function renderSearched(el, api) {
  const list = markupLists.get(el);
  const items = el.items ?? optionItems(el);
  if (!list || !items) {
    return;
  }
  const visible = api.internal.listbox.visibleData()?.list ?? items;
  renderData(list, "ui-select", visible, templateOf(el), api.internal.keyOf);
}
var fromOptions = /* @__PURE__ */ new WeakMap();
function optionItems(el) {
  if (!fromOptions.has(el)) {
    fromOptions.set(el, readOptions(el));
  }
  return fromOptions.get(el);
}
function readOptions(el) {
  let children;
  for (let child = el.firstElementChild; child; child = child.nextElementSibling) {
    if (child.localName === "option" || child.localName === "optgroup") {
      ;
      (children ??= []).push(child);
    }
  }
  if (!children) {
    return void 0;
  }
  const read = (option) => ({
    value: option.value,
    label: option.label || option.textContent?.trim() || option.value,
    disabled: option.disabled || void 0
  });
  const items = children.map((child) => {
    ;
    child.hidden = true;
    if (child instanceof HTMLOptGroupElement) {
      return {
        type: "group",
        label: child.label,
        items: Array.from(child.querySelectorAll("option")).map(read)
      };
    }
    return read(child);
  });
  return items;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/entries/select.js
defineSelectElements();
export {
  createSelectController
};
