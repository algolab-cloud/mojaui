## Usage

```heex
<.button variant="outline">Save</.button>
```

`variant` and `size` pick the look; `loading` shows a spinner.

## Accessibility

An icon-only button needs `label`. A button that goes to a page should be a link: pass `navigate`, `patch` or `href`. The theme decides the pointer cursor, not the component.

## Button or toggle

A `button` does something once. A `toggle` stays on or off.
