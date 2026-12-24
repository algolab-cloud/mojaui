defmodule MojaUI.Examples.Tooltip.DisabledButton do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Tooltip

  def title, do: dgettext("examples", "Disabled button")

  def description,
    do:
      dgettext(
        "examples",
        "A disabled button gets no events, so wrap it in an element that can be focused."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-12">
      <.tooltip id={"#{@id}-tip"}>
        <.tooltip_trigger>
          <span tabindex="0" class="inline-block rounded-md">
            <.button disabled>{dgettext("examples", "Send")}</.button>
          </span>
        </.tooltip_trigger>
        <.tooltip_content>{dgettext("examples", "Add a phone number first.")}</.tooltip_content>
      </.tooltip>
    </div>
    """
  end
end
