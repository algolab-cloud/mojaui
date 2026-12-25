defmodule MojaUI.Examples.NumberInput.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.NumberInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server validates the number on submit.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"quantity" => "2"}, as: "order") end)
     |> assign_new(:ordered, fn -> nil end)}
  end

  @impl true
  def handle_event("validate", %{"order" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "order", errors: errors(params)))}
  end

  def handle_event("save", %{"order" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply,
         assign(socket, ordered: params["quantity"], form: to_form(params, as: "order"))}

      errors ->
        {:noreply,
         assign(socket, ordered: nil, form: to_form(params, as: "order", errors: errors))}
    end
  end

  defp errors(%{"quantity" => ""}), do: [quantity: {"can't be blank", []}]
  defp errors(_params), do: []

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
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
          field={@form[:quantity]}
          label={dgettext("examples", "Quantity")}
          description={dgettext("examples", "How many to order, 1 to 10.")}
        >
          <.number_input {c} min={1} max={10} />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Order")}</.button>
        <p :if={@ordered} id={"#{@id}-ordered"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Ordered:")} {@ordered}
        </p>
      </.form>
    </div>
    """
  end
end
