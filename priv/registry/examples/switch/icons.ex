defmodule MojaUI.Examples.Switch.Icons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Icons and the large size")

  def description,
    do: dgettext("examples", "An icon on the thumb says on and off without colour.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-4">
      <div class="flex items-center gap-3">
        <.switch id={"#{@id}-a"} name="a" size="lg" on_icon="check" off_icon="x" checked />
        <.label for={"#{@id}-a"}>{dgettext("examples", "Send receipts")}</.label>
      </div>
      <div class="flex items-center gap-3">
        <.switch id={"#{@id}-b"} name="b" size="lg" on_icon="check" off_icon="x" />
        <.label for={"#{@id}-b"}>{dgettext("examples", "Weekly summary")}</.label>
      </div>
      <div class="flex items-center gap-3">
        <.switch id={"#{@id}-c"} name="c" on_icon="check" off_icon="x" checked />
        <.label for={"#{@id}-c"}>{dgettext("examples", "Low stock alerts")}</.label>
      </div>
    </div>
    """
  end
end
