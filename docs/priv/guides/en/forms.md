# Forms

MojaUI does not copy a form library or a schema library into your application. A form belongs to the host: Phoenix owns `<.form>`, `to_form/2`, the params and validation; MojaUI owns the controls and the way they are labelled and announced.

The two examples on the [form reference page](/components/form) are complete LiveComponents. Choose **View code** under each one: it is the code the page is running, with the names of your application.

## The shape

Use one Phoenix form and put every control inside `<.field>`:

- `<.form for={@form}>` carries `phx-change` for validation and `phx-submit` for the save event.
- `<.field :let={c} field={@form[:email]} label="Email">` renders the label, description and error, and yields `c`.
- Spread `c` on the control (`<.input {c} type="email" />`). It carries `id`, `name`, `value`, `aria-describedby` and `aria-invalid`.
- Controls that are not a plain input take the same map: textarea, checkbox, radio group, switch, slider, native select and the input inside an input group.
- In a LiveComponent, add `phx-target={@myself}` to the form.

A radio group also needs its group label. `<.field>` renders that label with an id derived from the control id, so the example passes `aria-labelledby={"#{c.id}-label"}`.

## Validation while the user types

Keep validation in one function of the host component. On `phx-change`, rebuild the form with `to_form(params, as: "signup", errors: errors(params))`; on submit, run the same validation again. The server remains the source of truth: the value in the control always comes from the form assign.

Error tuples such as `{"can't be blank", []}` and `{"should be at least %{count} character(s)", [count: 8]}` are translated at render time from the host's Gettext domain `errors`. A plain string is already translated and is shown as it is, so application-specific messages should be produced with the host's own `dgettext` call before they reach `<.field>`.

Ecto's messages with a number say "character(s)". For "1 character" and "8 characters", fill in both `msgstr[0]` and `msgstr[1]` of that message in `priv/gettext/en/LC_MESSAGES/errors.po`; Phoenix leaves them empty.

## `used_input?` and `_unused_*`

A form should not start red before anyone has touched it. MojaUI controls and `<.field>` use `Phoenix.Component.used_input?/1`: a field error is rendered only after the params say that input was used. LiveView sends `_unused_<name>` markers for inputs the current change did not touch.

On submit, remove those marker keys before validating (`Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)`), as the examples do. A submit is the user's whole-form action, so every error that remains is allowed to show.

Make sure every control can submit a value. Boolean checkbox and switch controls render a hidden `"false"` input. Give a radio group a valid initial choice or another deliberate value; a browser does not submit a radio group with no checked radio.

## After a lost connection

When the connection comes back, LiveView sends the form to the new process through `phx-change`, so nothing typed is lost. It cannot read class C controls, which send their own values again a moment later. Two things follow:

- A form whose only fields are class C controls would first send its event without the form's name in the params. Put `phx-auto-recover="ignore"` on it, as `date_range_filter` does.
- The form is sent back untouched too. Show an error only for a used field, or a closed dialog's form turns red by itself.

## Testing

Native controls are visible to `Phoenix.LiveViewTest.form/3`, so a component test can change and submit the real form. Include `_unused_*` keys in a `render_change` payload when the test is specifically about an untouched field.

Class C controls such as select, combobox and date picker are form-associated custom elements: in a browser they join `phx-change` and submit with no hook. **LiveViewTest's `form/3` does not see them.** Send their params with `render_change/2`, or use `MojaUI.Test.change_value/4` where the helper fits the control. A browser test is still needed for the real element, its keyboard interaction and its hidden input.

Run form tests in both languages. Labels, placeholders, descriptions and success text come from the application's `examples` or application domain, while standard validation tuples come from its `errors` domain; they are independent translation sets.
