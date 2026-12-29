## Usage

```heex
<.field :let={c} field={@form[:signature]} label="Signature">
  <.signature_pad {c} typed_value={@form.params["signature_typed"]} />
</.field>
```

Show a saved one again with `signature`.

```heex
<.signature value={@contract.signature} typed={@contract.signature_typed} label="Signed by the tenant" />
```

## Composition

```text
signature_pad   the field to sign in
signature       a saved signature, only to look at
```

## Two values, not one

The form sends `signature` and `signature_typed`, and one of them is empty. Accept either: not everyone can draw. Inside `field` the pad does not see the form, so hand it `typed_value`, or a typed name is lost when the page is drawn again.

## Check it before you keep it

The ink comes from the browser. `valid?/1` says whether it is a path or a PNG of this pad.
