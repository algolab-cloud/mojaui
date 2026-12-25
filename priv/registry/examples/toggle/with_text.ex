defmodule MojaUI.Examples.Toggle.WithText do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toggle
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "With text")

  @impl true
  def description,
    do: dgettext("examples", "An icon and a word.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-2 p-6">
      <.toggle id="toggle-text-italic">
        <.icon name="italic" />{dgettext("examples", "Italic")}
      </.toggle>
      <.toggle id="toggle-text-bold" pressed>
        <.icon name="bold" />{dgettext("examples", "Bold")}
      </.toggle>
    </div>
    """
  end
end
