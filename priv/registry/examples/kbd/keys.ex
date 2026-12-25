defmodule MojaUI.Examples.Kbd.Keys do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "Single keys")

  def description,
    do: dgettext("examples", "Single keys, shown as they are printed on the keyboard.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-2 p-6">
      <.kbd>{"Esc"}</.kbd>
      <.kbd>{"Tab"}</.kbd>
      <.kbd>{"Enter"}</.kbd>
      <.kbd>{"Space"}</.kbd>
      <.kbd>{"/"}</.kbd>
      <.kbd>{"?"}</.kbd>
    </div>
    """
  end
end
