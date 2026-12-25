defmodule MojaUI.Examples.Toggle.Icon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toggle
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Icons")

  @impl true
  def description,
    do: dgettext("examples", "A button that stays pressed, with only an icon.")

  # Ticked once a second: the toggles are the browser's, so a press must hold
  # while the server patches the page.
  @impl true
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-2 p-6" data-tick={@tick}>
      <.toggle id="toggle-bold" label={dgettext("examples", "Bold")}><.icon name="bold" /></.toggle>
      <.toggle id="toggle-italic" label={dgettext("examples", "Italic")} pressed>
        <.icon name="italic" />
      </.toggle>
      <.toggle id="toggle-underline" label={dgettext("examples", "Underline")}>
        <.icon name="underline" />
      </.toggle>
    </div>
    """
  end
end
