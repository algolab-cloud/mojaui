defmodule MojaUI.Examples.Toggle.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Toggle

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The icon sits to the right of its word.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar">
      <.toggle id={"#{@id}-bold"} variant="outline"><.icon name="bold" />{"عريض"}</.toggle>
    </div>
    """
  end
end
