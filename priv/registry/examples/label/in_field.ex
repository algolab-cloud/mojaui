defmodule MojaUI.Examples.Label.InField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Label in a field")

  def description,
    do: dgettext("examples", "The field component writes the label for you and links it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field
        :let={c}
        id={"#{@id}-ref"}
        label={dgettext("examples", "Order reference")}
        description={dgettext("examples", "Printed at the top of your receipt.")}
      >
        <.input {c} name="reference" />
      </.field>
    </div>
    """
  end
end
