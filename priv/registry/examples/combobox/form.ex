defmodule MojaUI.Examples.Combobox.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Combobox
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "In a form")

  def description,
    do: dgettext("examples", "Inside a form, with validation.")

  # A tick every second patches the form while you type, to show that the
  # search text and the focus survive it.
  def tick?, do: true

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "order") end)
     |> assign_new(:saved, fn -> nil end)}
  end

  def handle_event("validate", %{"order" => params}, socket) do
    {:noreply,
     assign(socket, form: to_form(params, as: "order", errors: errors(params)), saved: nil)}
  end

  def handle_event("save", %{"order" => params}, socket) do
    # A submit counts every field as used, so every error shows. A combobox
    # with nothing chosen submits nothing, so its key is added.
    params =
      params
      |> Map.reject(fn {key, _} -> String.starts_with?(key, "_unused_") end)
      |> Map.put_new("fruit", "")

    case errors(params) do
      [] ->
        {:noreply, assign(socket, form: to_form(params, as: "order"), saved: params["fruit"])}

      errors ->
        {:noreply, assign(socket, form: to_form(params, as: "order", errors: errors), saved: nil)}
    end
  end

  defp errors(params) do
    if params["fruit"] in [nil, ""], do: [fruit: {"can't be blank", []}], else: []
  end

  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"},
        {dgettext("examples", "Passion fruit"), "passion"},
        {dgettext("examples", "Pineapple"), "pineapple"}
      ])

    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id="order-form"
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field :let={c} field={@form[:name]} label={dgettext("examples", "Name")}>
          <.input {c} placeholder={dgettext("examples", "Your name")} />
        </.field>
        <.field
          :let={c}
          field={@form[:fruit]}
          label={dgettext("examples", "Favourite fruit")}
          description={dgettext("examples", "We deliver it every week.")}
        >
          <.combobox
            {c}
            placeholder={dgettext("examples", "Select a fruit")}
            search_placeholder={dgettext("examples", "Search fruits…")}
            options={@fruits}
          />
        </.field>
        <.button type="submit">{dgettext("examples", "Save")}</.button>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "Chosen on the server:")}
          <span id="order-chosen" class="font-medium text-foreground">{@form[:fruit].value}</span>
          <span id="order-saved" class="sr-only">{@saved}</span>
          <span id="order-tick" class="sr-only">{@tick}</span>
        </p>
      </.form>
    </div>
    """
  end
end
