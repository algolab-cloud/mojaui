defmodule MojaUI.Examples.Switch.Size do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Size")

  def description,
    do: dgettext("examples", "The small size for dense rows.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-3">
      <div class="flex items-center gap-2">
        <.switch id={"#{@id}-sm"} name="sm" size="sm" checked /><.label for={"#{@id}-sm"}>
          {dgettext("examples", "Small")}
        </.label>
      </div>
      <div class="flex items-center gap-2">
        <.switch id={"#{@id}-md"} name="md" checked /><.label for={"#{@id}-md"}>
          {dgettext("examples", "Default")}
        </.label>
      </div>
    </div>
    """
  end
end
