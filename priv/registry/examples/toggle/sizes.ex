defmodule MojaUI.Examples.Toggle.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toggle
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Sizes")

  @impl true
  def description,
    do: dgettext("examples", "Small, default and large.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-2 p-6">
      <.toggle id="toggle-size-sm" size="sm" variant="outline" label={dgettext("examples", "Bold")}>
        <.icon name="bold" />
      </.toggle>
      <.toggle id="toggle-size-default" variant="outline" label={dgettext("examples", "Bold")}>
        <.icon name="bold" />
      </.toggle>
      <.toggle id="toggle-size-lg" size="lg" variant="outline" label={dgettext("examples", "Bold")}>
        <.icon name="bold" />
      </.toggle>
    </div>
    """
  end
end
