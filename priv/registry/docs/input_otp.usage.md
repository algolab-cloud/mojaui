## Usage

`input_otp/1` is one real input drawn as separate boxes. Give it an `id`, a `name` or a form field, a `length`, and a `label` for screen readers.

```heex
<.input_otp id="code" name="code" length={6} groups={[3, 3]} label="Verification code" />
```

## Composition

`groups` draws the slots and separators for you. To draw them yourself, use the parts.

```text
input_otp
├── input_otp_group
│   └── input_otp_slot (index)
└── input_otp_separator
```

## Accessibility

Screen readers meet one text field, not six. Paste and the phone's one-time-code suggestion fill it in one step.
