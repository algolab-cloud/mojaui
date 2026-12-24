## Usage

```heex
<.label for="password">Password</.label>
<.password_input id="password" name="password" autocomplete="current-password" />
```

## Strength

`strength` draws the bar. Work it out on the server, from the value your form receives.

## Accessibility

The show button says what it will do. Keep `autocomplete` right so password managers work: `current-password` to sign in, `new-password` to choose one.
