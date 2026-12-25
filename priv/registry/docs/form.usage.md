## Usage

```heex
<.form for={@form} id="profile" phx-change="validate" phx-submit="save">
  <.field :let={c} field={@form[:name]} label="Name">
    <.input {c} />
  </.field>
  <.button type="submit">Save</.button>
</.form>
```

There is no form component: use `Phoenix.Component.form/1` with `field` and the controls.

## Accessibility

Every control needs a label, and errors show after the control is used.
