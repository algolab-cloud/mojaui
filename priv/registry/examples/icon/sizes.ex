defmodule MojaUI.Examples.Icon.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Size")

  def description,
    do: dgettext("examples", "The default is 16 pixels. A size class changes it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-6">
      <.icon name="bell" class="size-3" />
      <.icon name="bell" />
      <.icon name="bell" class="size-6" />
      <.icon name="bell" class="size-8" />
    </div>
    """
  end
end
