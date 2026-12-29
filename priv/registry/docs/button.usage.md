## Usage

```heex
<.button variant="outline">Save</.button>
```

`variant` and `size` pick the look; `loading` shows a spinner.

Use `state` when a person waits for an answer, such as after Save: the label says what is going on and how it ended. Set it back to `idle` after about two seconds. For work that takes longer or can be left alone, use a toast.

## Accessibility

An icon-only button needs `label`. A button that goes to a page should be a link: pass `navigate`, `patch` or `href`. The theme decides the pointer cursor, not the component.

## Button or toggle

A `button` does something once. A `toggle` stays on or off.
