import {
  autoId,
  copy,
  createPopupController,
  definePart,
  definePrimitive,
  element,
  findOwner,
  formatShortcut,
  initialApple,
  instanceOf,
  menuApi,
  menuArrow,
  menuCheckable,
  menuContextTrigger,
  menuItemIcons,
  menuSlots,
  pointerModalAttribute,
  popupApi,
  popupKinds,
  popupState,
  sheetPortal,
  templateOf,
  wrappedButton
} from "./chunk-ZAZTF4LP.js";
import "./chunk-HTNMJGBC.js";
import "./chunk-JH4M22HA.js";
import "./chunk-FYMBXPPP.js";
import "./chunk-4AEZHEMY.js";
import "./chunk-HATBNPJ6.js";
import "./chunk-67NUGLQ6.js";

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/menu/menu.js
function createMenuController() {
  return createPopupController();
}
var menuPrimitive = /* @__PURE__ */ definePrimitive({
  name: "menu",
  options: {
    container: "value",
    open: "boolean",
    defaultOpen: "boolean",
    onOpenChange: "callback",
    onOpenChangeComplete: "callback",
    onPayloadChange: "callback",
    onAction: "action",
    pendingAnnouncement: "string",
    onCheckedChange: "callback",
    onValueChange: "callback",
    items: "value",
    itemShortcuts: "boolean",
    loop: "boolean",
    delay: "number",
    presentation: "string",
    controller: "value",
    modal: pointerModalAttribute,
    dismissible: "boolean",
    onDismissAttempt: "callback",
    // Internal: passed by renderers.
    parent: "value",
    menubar: "value"
  },
  state: (options) => ({
    nested: !!options.parent,
    barred: !options.parent && !!options.menubar,
    open: options.defaultOpen ?? false,
    mounted: options.open ?? options.defaultOpen ?? false,
    highlighted: null,
    values: {},
    presentation: "popover",
    openChild: null,
    apple: initialApple(),
    trigger: null,
    payload: void 0,
    barStop: null,
    barDisabled: !options.parent && !!options.menubar?.()?.internal.disabled(),
    groupLabels: [],
    triggers: [],
    triggerElements: {},
    shortcutItems: void 0,
    pending: [],
    error: null
  }),
  live: ["highlighted", "shortcutItems"],
  // Closed and on its own, it waits for its trigger to be used.
  asleep: (options) => options.open === void 0 && !options.defaultOpen && !options.controller && !options.parent && !options.menubar,
  sync: (options) => ({
    shortcutItems: options.itemShortcuts === false ? void 0 : options.items,
    ...options.open === void 0 ? {} : { open: options.open }
  }),
  api: (context) => {
    const api = menuApi(context);
    const parent = context.options().parent;
    parent?.internal.children.add(api);
    context.onDestroy(() => parent?.internal.children.delete(api));
    return api;
  },
  // Checked items keep their state in one record, `values`, so every slot
  // says which of its entries it reads: a toggle reaches the item and its
  // indicator, not every part (`packages/core/test/selects.test.ts`).
  slots: menuSlots,
  agent: { actions: ["setOpen"] }
});
var menu = menuPrimitive;

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/menubar.js
function menubarOf(el) {
  const found = el.parentElement?.closest("ui-menubar, ui-menu");
  return found?.localName === "ui-menubar" ? instanceOf(found)?.api : void 0;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/menu.js
var owner = "ui-menu, ui-menu-sub";
var generated = /* @__PURE__ */ new WeakMap();
function defineMenuElements() {
  definePart(menu, "root", {
    tag: "ui-menu",
    display: "contents",
    kinds: { ...popupKinds, parent: null, menubar: null },
    defaults: { loop: true, itemShortcuts: true, dismissible: true },
    // Read when needed, since the menubar may upgrade after the menu.
    options: (el) => ({
      container: void 0,
      menubar: el.closest("ui-menubar") ? () => menubarOf(el) : void 0
    }),
    // In a menubar, the wrappers sit between its items. Without this, screen
    // readers count each trigger as its own list of one.
    host: { role: "none" },
    state: popupState,
    api: popupApi,
    // Checkbox and radio parts fire their own `checkedchange` and `valuechange`,
    // which a listener on the menu hears with `{ capture: true }`.
    silent: ["onCheckedChange", "onValueChange"],
    // container="#id" renders the popup there, and a sheet's viewport with it.
    portal: sheetPortal("ui-menu-viewport"),
    // Runs again whenever `items` is set.
    render(el) {
      const { items } = el;
      const content = generated.get(el);
      if (!items) {
        content?.remove();
        generated.delete(el);
        return;
      }
      const template = templateOf(el);
      if (content) {
        content.replaceChildren(...renderMenuItems(items, template));
        return;
      }
      if (el.querySelector(":scope > ui-menu-content")) {
        return;
      }
      const created = copy(template, "ui-menu-content", false);
      created.append(...renderMenuItems(items, template));
      generated.set(el, created);
      el.append(created);
    }
  });
  definePart(menu, "root", {
    tag: "ui-menu-sub",
    defaults: { loop: true },
    // The wrapper sits between items. Without this, screen readers count the
    // submenu trigger as its own list of one.
    host: { role: "none" },
    display: "contents",
    // A submenu opens from its parent, and takes none of the root menu's own options.
    kinds: {
      itemShortcuts: null,
      presentation: null,
      modal: null,
      dismissible: null,
      container: null,
      items: null,
      controller: null,
      parent: null,
      menubar: null
    },
    options: (el) => ({
      parent: instanceOf(findOwner(el, owner))?.api
    }),
    state: popupState,
    api: popupApi
  });
  definePart(menu, "trigger", {
    tag: "ui-menu-trigger",
    display: "contents",
    target: wrappedButton,
    render: (el) => el.setAttribute("role", "none")
  });
  definePart(menu, "context-trigger", {
    tag: "ui-menu-context-trigger",
    feature: menuContextTrigger,
    display: "block"
  });
  definePart(menu, "content", { tag: "ui-menu-content", kinds: popupKinds });
  definePart(menu, "content", {
    tag: "ui-menu-sub-content",
    // Moves with its root menu, so it names no container of its own.
    kinds: { container: null }
  });
  definePart(menu, "trigger", { tag: "ui-menu-sub-trigger", display: "block" });
  definePart(menu, "item", {
    tag: "ui-menu-item",
    display: "block",
    defaults: { closeOnSelect: true },
    // Items with a shortcut get its glyph, like React and Vue items, and it
    // follows the attribute.
    render: renderShortcut,
    changed: renderShortcut
  });
  definePart(menu, "checkbox-item", {
    tag: "ui-menu-checkbox-item",
    feature: menuCheckable,
    display: "block"
  });
  definePart(menu, "radio-group", {
    tag: "ui-menu-radio-group",
    feature: menuCheckable,
    display: "block",
    // A `value` of null, as a property, controls the group with nothing
    // selected. No attribute can say that.
    properties: ["value"],
    // Its `name` attribute keys it, or a generated one that lasts as long as
    // the element, which stays in the page while the menu is closed.
    kinds: { name: null, unnamed: null },
    context: (el) => ({ id: groupName(el), name: groupName(el) })
  });
  definePart(menu, "radio-item", {
    tag: "ui-menu-radio-item",
    feature: menuCheckable,
    display: "block",
    context: (el) => ({
      group: groupName(el.closest("ui-menu-radio-group") ?? el)
    })
  });
  definePart(menu, "item-indicator", {
    tag: "ui-menu-item-indicator",
    feature: menuCheckable,
    // The item and group around it say which they are.
    kinds: { item: null, itemKey: null, group: null },
    context: (el) => {
      const item = el.closest("ui-menu-checkbox-item, ui-menu-radio-item");
      if (!item) {
        return {};
      }
      const radio = item.localName === "ui-menu-radio-item";
      const group = item.closest("ui-menu-radio-group");
      return {
        item: radio ? "radio-item" : "checkbox-item",
        itemKey: item.getAttribute("value") ?? "",
        group: radio && group ? groupName(group) : void 0
      };
    }
  });
  definePart(menu, "group", { tag: "ui-menu-group", display: "block" });
  definePart(menu, "group-label", {
    tag: "ui-menu-group-label",
    display: "block",
    kinds: { group: null },
    context: (el) => {
      const group = el.closest("ui-menu-group, ui-menu-radio-group") ?? el;
      return {
        group: group.localName === "ui-menu-radio-group" ? groupName(group) : autoId(group)
      };
    }
  });
  definePart(menu, "separator", { tag: "ui-menu-separator", display: "block" });
  definePart(menu, "shortcut", "ui-menu-shortcut");
  definePart(menu, "item-icon", {
    tag: "ui-menu-item-icon",
    feature: menuItemIcons
  });
  definePart(menu, "arrow", {
    tag: "ui-menu-arrow",
    display: "block",
    feature: menuArrow
  });
}
var generatedShortcuts = /* @__PURE__ */ new WeakSet();
function renderShortcut(item) {
  const shortcut = item.getAttribute("shortcut");
  if (!shortcut && !item.childElementCount) {
    return;
  }
  const glyph = item.querySelector(":scope > ui-menu-shortcut");
  if (!glyph) {
    if (!shortcut || item.querySelector("ui-menu-shortcut")) {
      return;
    }
    const added = element("ui-menu-shortcut", {}, formatShortcut(shortcut));
    generatedShortcuts.add(added);
    item.append(added);
    return;
  }
  if (!generatedShortcuts.has(glyph)) {
    return;
  }
  if (shortcut) {
    glyph.textContent = formatShortcut(shortcut);
  } else {
    glyph.remove();
  }
}
function groupName(el) {
  return el.getAttribute("name") ?? autoId(el);
}
function renderMenuItems(items, template) {
  const option = (tagName, attributes, label) => {
    const el = element(tagName, attributes, label, template);
    const glyph = el.querySelector(":scope > ui-menu-shortcut");
    if (glyph) {
      generatedShortcuts.add(glyph);
    }
    return el;
  };
  const closeOnSelect = (value) => value === void 0 ? void 0 : String(value);
  return items.map((entry) => {
    const item = typeof entry === "string" ? { value: entry, label: entry } : entry;
    switch (item.type) {
      case void 0:
      case "item":
        return option(
          "ui-menu-item",
          {
            value: item.value,
            disabled: item.disabled,
            shortcut: item.shortcut,
            destructive: item.destructive,
            "close-on-select": closeOnSelect(item.closeOnSelect)
          },
          item.label
        );
      case "separator":
        return element("ui-menu-separator", {}, "", template);
      case "group": {
        const el = copy(template, "ui-menu-group", false);
        if (item.label) {
          el.append(element("ui-menu-group-label", {}, item.label, template));
        }
        el.append(...renderMenuItems(item.items, template));
        return el;
      }
      case "checkbox":
        return option(
          "ui-menu-checkbox-item",
          {
            value: item.value,
            disabled: item.disabled,
            checked: item.checked === void 0 ? void 0 : String(item.checked),
            "default-checked": item.defaultChecked,
            "close-on-select": closeOnSelect(item.closeOnSelect)
          },
          item.label
        );
      case "radio-group": {
        const el = copy(template, "ui-menu-radio-group", false);
        if (item.name) {
          el.setAttribute("name", item.name);
        }
        if (item.value != null) {
          el.setAttribute("value", item.value);
        }
        if (item.defaultValue != null) {
          el.setAttribute("default-value", item.defaultValue);
        }
        if (item.value === null) {
          Object.assign(el, { value: null });
        }
        if (item.label) {
          el.append(element("ui-menu-group-label", {}, item.label, template));
        }
        el.append(
          ...item.items.map(
            (radio) => option(
              "ui-menu-radio-item",
              { value: radio.value, disabled: radio.disabled },
              radio.label
            )
          )
        );
        return el;
      }
      case "submenu": {
        const sub = copy(template, "ui-menu-sub", false);
        const trigger = element(
          "ui-menu-sub-trigger",
          { disabled: item.disabled },
          item.label,
          template
        );
        const content = copy(template, "ui-menu-sub-content", false);
        content.append(...renderMenuItems(item.items, template));
        sub.append(trigger, content);
        return sub;
      }
    }
  });
}

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/entries/menu.js
defineMenuElements();
export {
  createMenuController
};
