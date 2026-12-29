defmodule MojaUI.Examples.Tooltip.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tooltip
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Sizes and colours")

  def description,
    do:
      dgettext(
        "examples",
        "A small one, one in the colours of a menu, and a longer hint with no arrow."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-4 p-16">
      <.tooltip id="tooltip-looks-small">
        <.tooltip_trigger>
          <.button variant="outline">{dgettext("examples", "Small")}</.button>
        </.tooltip_trigger>
        <.tooltip_content size="sm">{dgettext("examples", "Add to library")}</.tooltip_content>
      </.tooltip>
      <.tooltip id="tooltip-looks-popover">
        <.tooltip_trigger>
          <.button variant="outline">{dgettext("examples", "Quiet")}</.button>
        </.tooltip_trigger>
        <.tooltip_content variant="popover">
          {dgettext("examples", "Add to library")}
        </.tooltip_content>
      </.tooltip>
      <.tooltip id="tooltip-looks-large">
        <.tooltip_trigger>
          <.button variant="outline">{dgettext("examples", "Long")}</.button>
        </.tooltip_trigger>
        <.tooltip_content variant="popover" size="lg" arrow={false}>
          {dgettext(
            "examples",
            "Orders you place today keep the old price."
          )}
        </.tooltip_content>
      </.tooltip>
    </div>
    """
  end
end
