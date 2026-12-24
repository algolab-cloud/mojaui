defmodule MojaUI.Examples.ButtonGroup.Size do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Sizes")

  def description,
    do: dgettext("examples", "The buttons set the size of the group.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-center gap-4 p-6">
      <.button_group
        :for={size <- ~w(sm default lg)}
        label={dgettext("examples", "Zoom, %{size}", size: size)}
      >
        <.button variant="outline" size={size}><.icon name="minus" /><span class="sr-only">{dgettext(
          "examples",
          "Zoom out"
        )}</span></.button>
        <.button variant="outline" size={size}>100%</.button>
        <.button variant="outline" size={size}><.icon name="plus" /><span class="sr-only">{dgettext(
          "examples",
          "Zoom in"
        )}</span></.button>
      </.button_group>
    </div>
    """
  end
end
