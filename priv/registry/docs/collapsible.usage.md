## Usage

```heex
<.collapsible id="more">
  <.collapsible_trigger>Show more</.collapsible_trigger>
  <.collapsible_content>The rest of it.</.collapsible_content>
</.collapsible>
```

With `on_open_change` the server owns `open`; spread `:let` onto the trigger.

## Composition

```text
collapsible
├─ collapsible_trigger
└─ collapsible_content
```

## Accessibility

The trigger reports whether it is open. Write text that makes sense in both states.

## Collapsible or accordion

Use `collapsible` for one section and `accordion` for a set of headed sections.
