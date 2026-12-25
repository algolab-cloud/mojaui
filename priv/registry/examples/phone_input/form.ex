defmodule MojaUI.Examples.PhoneInput.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.PhoneInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server validates the number in a form.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"phone" => ""}, as: "booking") end)
     |> assign_new(:saved, fn -> nil end)}
  end

  @impl true
  def handle_event("validate", %{"booking" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "booking", errors: errors(params)))}
  end

  def handle_event("save", %{"booking" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply, assign(socket, saved: params["phone"], form: to_form(params, as: "booking"))}

      errors ->
        {:noreply,
         assign(socket, saved: nil, form: to_form(params, as: "booking", errors: errors))}
    end
  end

  defp errors(%{"phone" => ""}), do: [phone: {"can't be blank", []}]
  defp errors(_params), do: []

  @impl true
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
          field={@form[:phone]}
          label={dgettext("examples", "Phone number")}
          description={dgettext("examples", "We send the receipt to it.")}
        >
          <.phone_input {c} />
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
