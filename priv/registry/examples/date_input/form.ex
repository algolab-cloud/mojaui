defmodule MojaUI.Examples.DateInput.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DateInput
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "In a form")

  def description,
    do: dgettext("examples", "Submitted with a form and validated.")

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"on" => ""}, as: "booking") end)
     |> assign_new(:saved, fn -> nil end)}
  end

  def handle_event("validate", %{"booking" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "booking", errors: errors(params)))}
  end

  def handle_event("save", %{"booking" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply, assign(socket, saved: params["on"], form: to_form(params, as: "booking"))}

      errors ->
        {:noreply,
         assign(socket, saved: nil, form: to_form(params, as: "booking", errors: errors))}
    end
  end

  defp errors(%{"on" => ""}), do: [on: {"can't be blank", []}]
  defp errors(_params), do: []

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:on]}
          label={dgettext("examples", "Appointment date")}
          description={dgettext("examples", "The day you would like to come.")}
        >
          <.date_input {c} calendar />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Save")}</.button>
        <p :if={@saved} id={"#{@id}-saved"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Saved:")} <span dir="ltr">{@saved}</span>
        </p>
      </.form>
    </div>
    """
  end
end
