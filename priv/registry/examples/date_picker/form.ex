defmodule MojaUI.Examples.DatePicker.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DatePicker
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "In a form")

  def description,
    do: dgettext("examples", "Inside a form, with validation.")

  def mount(socket) do
    {:ok, assign(socket, tick: 0, form: person_form(%{}))}
  end

  def handle_event("validate", %{"person" => params}, socket) do
    {:noreply, assign(socket, :form, person_form(params))}
  end

  def handle_event("save", %{"person" => params}, socket) do
    {:noreply, assign(socket, :form, person_form(params))}
  end

  # "can't be blank" from the host's `errors` domain, as Ecto would give it.
  # The params keep LiveView's `_unused_` keys, so the field shows the error
  # only once the date picker was used or the form submitted.
  defp person_form(params) do
    errors =
      if params != %{} and params["birthday"] in [nil, ""],
        do: [birthday: {"can't be blank", [validation: :required]}],
        else: []

    to_form(params, as: :person, errors: errors)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.form
        for={@form}
        id="birthday-form"
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid w-full max-w-sm gap-6"
      >
        <.field :let={c} field={@form[:name]} label={dgettext("examples", "Name")}>
          <.input {c} placeholder={dgettext("examples", "Your name")} />
        </.field>
        <.field
          :let={c}
          field={@form[:birthday]}
          label={dgettext("examples", "Date of birth")}
          description={dgettext("examples", "Your date of birth is used to calculate your age.")}
        >
          <.date_picker {c} max={~D[2026-12-31]} />
        </.field>
        <div>
          <.button type="submit" id="birthday-save">{dgettext("examples", "Save")}</.button>
        </div>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "Date on the server:")}
          <span id="birthday-chosen" class="font-medium text-foreground">
            {@form[:birthday].value}
          </span>
        </p>
      </.form>
    </div>
    """
  end
end
