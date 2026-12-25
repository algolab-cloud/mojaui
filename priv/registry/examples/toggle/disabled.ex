defmodule MojaUI.Examples.Toggle.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toggle
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Disabled")

  @impl true
  def description,
    do: dgettext("examples", "A toggle that cannot be pressed.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-2 p-6">
      <.toggle id="toggle-disabled" disabled>
        <.icon name="underline" />{dgettext("examples", "Underline")}
      </.toggle>
      <.toggle id="toggle-disabled-pressed" variant="outline" disabled pressed>
        <.icon name="underline" />{dgettext("examples", "Underline")}
      </.toggle>
    </div>
    """
  end
end
