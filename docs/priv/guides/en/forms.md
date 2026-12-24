# Forms

A form in MojaUI is a Phoenix form. Phoenix has `<.form>`, `to_form/2`, the params and the validation. MojaUI has the controls, and ties each one to its label, its help text and its error.

Try this one: leave a field empty, or send it as it is.

<!-- example: form/signup -->

Its source is the file this page is running. A second one, with settings, is on the [form page](/components/form).

## With a changeset

Most forms in a Phoenix app stand on an Ecto changeset. This is a whole one:

```elixir
defmodule MyAppWeb.OrderLive.New do
  use MyAppWeb, :live_view

  alias MyApp.Repo
  alias MyApp.Sales.Order

  @new %Order{status: "pending"}

  def mount(_params, _session, socket),
    do: {:ok, assign(socket, form: to_form(Order.changeset(@new, %{})))}

  def handle_event("validate", %{"order" => params}, socket) do
    changeset = Order.changeset(@new, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"order" => params}, socket) do
    case Repo.insert(Order.changeset(@new, params)) do
      {:ok, order} ->
        {:noreply,
         socket
         |> put_flash(:info, "Saved #{order.number}")
         |> push_navigate(to: ~p"/orders")}

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.form for={@form} id="order-form" phx-change="validate" phx-submit="save" class="grid gap-6">
        <.field :let={c} field={@form[:number]} label="Order number">
          <.input {c} />
        </.field>
        <.field :let={c} field={@form[:customer]} label="Customer">
          <.input {c} autocomplete="name" />
        </.field>
        <.field :let={c} field={@form[:amount]} label="Amount" description="Whole shillings.">
          <.input {c} type="number" min="0" />
        </.field>
        <.field :let={c} field={@form[:placed_on]} label="Date">
          <.input {c} type="date" />
        </.field>
        <.field :let={c} field={@form[:status]} label="Status">
          <.select {c} label="Status" options={[{"Pending", "pending"}, {"Paid", "paid"}]} />
        </.field>
        <.button type="submit" phx-disable-with="Saving">Save</.button>
      </.form>
    </Layouts.app>
    """
  end
end
```

## The shape

Use one Phoenix form and put every control inside `<.field>`:

- `<.form for={@form}>` carries `phx-change` for validation and `phx-submit` for the save event.
- `<.field :let={c} field={@form[:email]} label="Email">` renders the label, description and error, and yields `c`.
- Spread `c` on the control (`<.input {c} type="email" />`). It carries `id`, `name`, `value`, `aria-describedby` and `aria-invalid`.
- Controls that are not a plain input take the same map: textarea, checkbox, radio group, switch, slider, native select and the input inside an input group.
- In a LiveComponent, add `phx-target={@myself}` to the form.

A radio group also needs its group label. `<.field>` renders that label with an id derived from the control id, so the example passes `aria-labelledby={"#{c.id}-label"}`.

## Validation while the user types

Without Ecto, keep validation in one function. On `phx-change`, rebuild the form with `to_form(params, as: "signup", errors: errors(params))`; on submit, run the same validation again. The server remains the source of truth: the value in the control always comes from the form assign.

Error tuples such as `{"can't be blank", []}` and `{"should be at least %{count} character(s)", [count: 8]}` are translated at render time from the app's Gettext domain `errors`. A plain string is already translated and is shown as it is, so application-specific messages should be produced with your own `dgettext` call before they reach `<.field>`.

Ecto's messages with a number say "character(s)". For "1 character" and "8 characters", fill in both `msgstr[0]` and `msgstr[1]` of that message in `priv/gettext/en/LC_MESSAGES/errors.po`; Phoenix leaves them empty.

## `used_input?` and `_unused_*`

A form should not start red before anyone has touched it. MojaUI controls and `<.field>` use `Phoenix.Component.used_input?/1`: a field error is rendered only after the params say that input was used. LiveView sends `_unused_<name>` markers for inputs the current change did not touch.

When the form is sent, the browser leaves the markers out. Sending is an act on the whole form, so every error that remains is shown. The example above removes the markers all the same, because a test may send them.

Make sure every control can submit a value. Boolean checkbox and switch controls render a hidden `"false"` input. Give a radio group a valid initial choice or another deliberate value; a browser does not submit a radio group with no checked radio. The same goes for a select with nothing chosen: its name is missing from the params, so its error stays hidden. The changeset form above starts with `status: "pending"` for this reason. An empty option, `{"Choose one", ""}`, works too, because it sends `""`.

## After a lost connection

When the connection comes back, LiveView sends the form to the new process through `phx-change`, so nothing typed is lost. It cannot read class C controls, which send their own values again a moment later. Two things follow:

- A form whose only fields are class C controls would first send its event without the form's name in the params. Put `phx-auto-recover="ignore"` on it, as `date_range_filter` does.
- The form is sent back untouched too. Show an error only for a used field, or a closed dialog's form turns red by itself.

## Testing

Native controls are visible to `Phoenix.LiveViewTest.form/3`, so a component test can change and submit the real form. Include `_unused_*` keys in a `render_change` payload when the test is specifically about an untouched field.

Widgets (class C) such as select, combobox and date picker are form-associated custom elements: in a browser they join `phx-change` and submit with no hook. **LiveViewTest's `form/3` does not see them.** Send their params with `render_change/2`, or use `MojaUI.Test.change_value/4` where the helper fits the control. A browser test is still needed for the real element, its keyboard interaction and its hidden input.

Run form tests in both languages. Your labels and help texts come from your own Gettext domain, and the standard errors from the domain `errors`, so one can be translated while the other is not.
