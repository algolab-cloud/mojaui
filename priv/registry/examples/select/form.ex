defmodule MojaUI.Examples.Select.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label
  import MojaUI.Components.Select

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "In a form, with server validation.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, tick: 0, form: to_form(%{"name" => "", "fruit" => nil}))}
  end

  @impl true
  def handle_event("validate", params, socket) do
    {:noreply, assign(socket, :form, to_form(Map.take(params, ["name", "fruit"])))}
  end

  def handle_event("save", params, socket) do
    {:noreply, assign(socket, :form, to_form(Map.take(params, ["name", "fruit"])))}
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"},
        {dgettext("examples", "Pineapple"), "pineapple"}
      ])

    # The labels carry their own ids: UI SDK names the select's trigger with
    # aria-labelledby, and an id it had to generate would be removed by the
    # next patch.
    ~H"""
    <div id={@id} class="p-6">
      <.form
        for={@form}
        id="fruit-form"
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid w-full max-w-sm gap-6"
      >
        <div class="grid gap-2">
          <.label id="form-name-label" for="form-name">{dgettext("examples", "Name")}</.label>
          <.input
            id="form-name"
            field={@form[:name]}
            placeholder={dgettext("examples", "Your name")}
          />
        </div>
        <div class="grid gap-2">
          <.label id="form-fruit-label" for="form-fruit">
            {dgettext("examples", "Favourite fruit")}
          </.label>
          <.select
            id="form-fruit"
            field={@form[:fruit]}
            placeholder={dgettext("examples", "Select a fruit")}
            options={@fruits}
          />
        </div>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "Chosen on the server:")}
          <span id="form-chosen" class="font-medium text-foreground">{@form[:fruit].value}</span>
        </p>
      </.form>
    </div>
    """
  end
end
