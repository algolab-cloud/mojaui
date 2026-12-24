defmodule MojaUI.Examples.Kbd.Combination do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kbd
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Combinations")

  def description,
    do: dgettext("examples", "Keys pressed together.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-6 p-6">
      <.kbd_group>
        <.kbd label={dgettext("examples", "Command")}><.icon name="command" class="size-3" /></.kbd>
        <.kbd>{"K"}</.kbd>
      </.kbd_group>
      <.kbd_group>
        <.kbd>{"Ctrl"}</.kbd>
        <.kbd>{"Shift"}</.kbd>
        <.kbd>{"P"}</.kbd>
      </.kbd_group>
      <.kbd_group>
        <.kbd>{"Alt"}</.kbd>
        <.kbd label={dgettext("examples", "Left arrow")}>
          <.icon name="arrow-left" class="size-3 rtl:-scale-x-100" />
        </.kbd>
      </.kbd_group>
    </div>
    """
  end
end
