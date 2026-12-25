defmodule MojaUI.Examples.Tooltip.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tooltip
  import MojaUI.Components.Button

  @impl true
  def title, do: dgettext("examples", "Basic tooltip")

  @impl true
  def description,
    do: dgettext("examples", "A few words that appear over a button.")

  # The page re-renders every second, so a tooltip left open shows that a
  # server patch does not close it.
  @impl true
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="flex items-center justify-center p-16">
      <.tooltip id="basic-tooltip">
        <.tooltip_trigger>
          <.button variant="outline">
            {dgettext("examples", "Hover here")}
          </.button>
        </.tooltip_trigger>
        <.tooltip_content>
          <p>{dgettext("examples", "Add to library")}</p>
        </.tooltip_content>
      </.tooltip>
    </div>
    """
  end
end
