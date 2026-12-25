defmodule MojaUI.Examples.Toggle.Outline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toggle
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Outline")

  @impl true
  def description,
    do: dgettext("examples", "With a border.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-2 p-6">
      <.toggle id="toggle-outline-italic" variant="outline" label={dgettext("examples", "Italic")}>
        <.icon name="italic" />
      </.toggle>
      <.toggle
        id="toggle-outline-bold"
        variant="outline"
        label={dgettext("examples", "Bold")}
        pressed
      >
        <.icon name="bold" />
      </.toggle>
      <.toggle id="toggle-outline-text" variant="outline">
        <.icon name="underline" />{dgettext("examples", "Underline")}
      </.toggle>
    </div>
    """
  end
end
