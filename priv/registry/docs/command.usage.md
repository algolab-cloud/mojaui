## Usage

```heex
<.command id="palette">
  <.command_input for="palette" />
  <.command_empty for="palette" />
  <.command_list for="palette">
    <.command_group for="palette" key="pages" heading="Pages">
      <.command_item for="palette" value="home">Home</.command_item>
    </.command_group>
  </.command_list>
</.command>
```

`on_select` receives the value of the item chosen.

## Composition

```text
command | command_dialog
├─ command_input
├─ command_empty
└─ command_list
   ├─ command_group
   │  └─ command_item
   └─ command_separator
```

Every part takes `for`, the id of its `command`.

## Accessibility

Focus stays in the search field while the arrows move the highlight.
