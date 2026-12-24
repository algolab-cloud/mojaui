## Usage

```heex
<.breadcrumb>
  <.breadcrumb_list>
    <.breadcrumb_item><.breadcrumb_link navigate="/">Home</.breadcrumb_link></.breadcrumb_item>
    <.breadcrumb_separator />
    <.breadcrumb_item><.breadcrumb_page>Settings</.breadcrumb_page></.breadcrumb_item>
  </.breadcrumb_list>
</.breadcrumb>
```

## Composition

```text
breadcrumb
└─ breadcrumb_list
   ├─ breadcrumb_item
   │  └─ breadcrumb_link | breadcrumb_page | breadcrumb_ellipsis
   └─ breadcrumb_separator
```

## Accessibility

The `<nav>` is named "Breadcrumb" and the current page carries `aria-current="page"`. Separators are hidden from screen readers.
