## Usage

```heex
<.label for="phone">Phone number</.label>
<.phone_input id="phone" name="phone" default_country="TZ" />
```

## The value

The form receives the number with its country code, such as `+255700000000`. Validate it on the server; the input does not promise the number exists.
