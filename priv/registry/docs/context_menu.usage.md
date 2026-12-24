## Usage

```heex
<.context_menu id="file-menu">
  <.context_menu_trigger>Right click here</.context_menu_trigger>
  <.context_menu_content>
    <.context_menu_item>Open</.context_menu_item>
  </.context_menu_content>
</.context_menu>
```

## Composition

```text
context_menu
├─ context_menu_trigger
└─ context_menu_content
   ├─ context_menu_item | _checkbox_item | _radio_group
   ├─ context_menu_sub
   ├─ context_menu_label
   └─ context_menu_separator
```

## Accessibility

A context menu is hidden until asked for, so offer the same actions elsewhere too.

## Context menu or dropdown menu

A `dropdown_menu` has a visible button. A `context_menu` is a shortcut on a thing.
