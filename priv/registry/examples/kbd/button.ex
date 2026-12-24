defmodule MojaUI.Examples.Kbd.Button do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "Button")

  def description,
    do: dgettext("examples", "A key inside a button shows the shortcut for it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex gap-2">
      <.button variant="outline">{dgettext("examples", "Accept")}
      <.kbd>{"Enter"}</.kbd></.button>
      <.button variant="outline">{dgettext("examples", "Cancel")}
      <.kbd>{"Esc"}</.kbd></.button>
    </div>
    """
  end
end
