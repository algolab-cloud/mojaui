defmodule MojaUI.Examples.ColorPicker.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ColorPicker
  import MojaUI.Components.Field

  @white "#ffffff"

  @impl true
  def title, do: dgettext("examples", "In a form")

  @impl true
  def description,
    do: dgettext("examples", "The server asks for a colour that white text can be read on.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, form: to_form(%{"colour" => ""}, as: "shop"), saved: nil, white: @white)}
  end

  @impl true
  def handle_event("change", %{"shop" => params}, socket) do
    form = to_form(params, as: "shop", errors: errors(params))
    {:noreply, assign(socket, form: form, saved: nil)}
  end

  def handle_event("save", %{"shop" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _value} -> String.starts_with?(key, "_unused_") end)
    errors = errors(params)

    {:noreply,
     assign(socket,
       form: to_form(params, as: "shop", errors: errors),
       saved: if(errors == [], do: to_hex(params["colour"]))
     )}
  end

  defp errors(%{"colour" => colour}) do
    cond do
      not valid?(colour) -> [colour: {"can't be blank", []}]
      contrast(colour, @white) < 4.5 -> [colour: {"is invalid", []}]
      true -> []
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="change"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:colour]}
          label={dgettext("examples", "Colour of the shop")}
          description={dgettext("examples", "Your name stands on it in white.")}
        >
          <.color_picker {c} contrast={@white} />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Save")}</.button>
        <p :if={@saved} id={"#{@id}-saved"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Saved: %{colour}", colour: @saved)}
        </p>
      </.form>
    </div>
    """
  end
end
