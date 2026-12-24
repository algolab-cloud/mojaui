defmodule MojaUI.Examples.ButtonGroup.Split do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Split button")

  def description,
    do: dgettext("examples", "An action and a second, narrow one beside it.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.button_group label={dgettext("examples", "Save")}>
        <.button variant="secondary">{dgettext("examples", "Save")}</.button>
        <.button_group_separator />
        <.button variant="secondary" size="icon" label={dgettext("examples", "More ways to save")}><.icon name="plus" /></.button>
      </.button_group>
    </div>
    """
  end
end
