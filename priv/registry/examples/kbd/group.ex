defmodule MojaUI.Examples.Kbd.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "Group")

  def description,
    do: dgettext("examples", "Group keys that belong to one shortcut.")

  @impl true
  def render(assigns) do
    ~H"""
    <p id={@id} class="text-sm text-muted-foreground">
      {dgettext("examples", "Save with")}
      <.kbd_group>
        <.kbd>{"Ctrl"}</.kbd><.kbd>{"S"}</.kbd>
      </.kbd_group>
      {dgettext("examples", "and search with")}
      <.kbd_group>
        <.kbd>{"Ctrl"}</.kbd><.kbd>{"K"}</.kbd>
      </.kbd_group>
    </p>
    """
  end
end
