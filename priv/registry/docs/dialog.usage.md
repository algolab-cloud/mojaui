## Usage

```heex
<.dialog id="rename">
  <.dialog_trigger for="rename" variant="outline">Rename</.dialog_trigger>
  <.dialog_content for="rename">
    <.dialog_header>
      <.dialog_title for="rename">Rename the file</.dialog_title>
      <.dialog_description for="rename">The link stays the same.</.dialog_description>
    </.dialog_header>
  </.dialog_content>
</.dialog>
```

The server can own `open`, with `on_open_change`.

## Composition

```text
dialog
├─ dialog_trigger
└─ dialog_content
   ├─ dialog_header
   │  ├─ dialog_title
   │  └─ dialog_description
   └─ dialog_footer
      └─ dialog_close
```

## Accessibility

Focus is kept inside and returns to the trigger. A `dialog_title` is required.

## Dialog, drawer or sheet

A `dialog` sits in the middle, a `drawer` rises from the bottom and a `sheet` slides from a side.
