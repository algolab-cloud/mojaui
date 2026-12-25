## Usage

```heex
<.accordion :let={a} id="help" type="single" value="delivery">
  <.accordion_item {a} value="delivery">
    <.accordion_trigger>How long does delivery take?</.accordion_trigger>
    <.accordion_content>Three to five working days.</.accordion_content>
  </.accordion_item>
</.accordion>
```

`value` is the section the server opens. With `type="multiple"` it is a list.

## Composition

```text
accordion
└─ accordion_item
   ├─ accordion_trigger
   └─ accordion_content
```

Pass `{a}` from `:let` to every item, so that one group of items opens one at a time.

## Accessibility

Each item is a native `<details>`: `Enter` and `Space` on the heading open and close it, and the content is found by the browser's search in supporting browsers. Keep the heading short and say what is inside.

## Accordion or collapsible

Use `accordion` for several headings that belong together. For one section that opens on its own, use `collapsible`.
