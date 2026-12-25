## Usage

`icon/1` draws the Lucide icons the library itself uses. Any other name is put on the element as a CSS class, so your app's own icon set works too.

```heex
<.icon name="bell" />
<.icon name="check" class="size-6" />
```

## Accessibility

Icons are hidden from screen readers. Say the meaning in text, or in the `label` of the button around them.
