## Usage

Import `input/1`, then give it a form field, or a `name` of its own. Every input needs a name a screen reader can say: a label, a `field/1` around it, or `aria-label`.

```heex
<.label for="email">Email</.label>
<.input id="email" name="email" type="email" autocomplete="email" />
```

## Input or textarea

Use `input/1` for one line. For several lines use `textarea/1`, and for a list of fixed answers use `select/1` or `native_select/1`.
