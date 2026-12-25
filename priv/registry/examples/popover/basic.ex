defmodule MojaUI.Examples.Popover.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Dimensions")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A small panel of settings next to its button.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.popover id="popover-basic">
        <.popover_trigger for="popover-basic">
          {dgettext("examples", "Open popover")}
        </.popover_trigger>
        <.popover_content for="popover-basic" class="w-80">
          <div class="grid gap-4">
            <.popover_header>
              <.popover_title for="popover-basic" class="leading-none">
                {dgettext("examples", "Dimensions")}
              </.popover_title>
              <.popover_description for="popover-basic">
                {dgettext("examples", "Set the dimensions for the layer.")}
              </.popover_description>
            </.popover_header>
            <div class="grid gap-2">
              <div :for={{key, label, value} <- fields()} class="grid grid-cols-3 items-center gap-4">
                <.label for={"popover-basic-#{key}"}>{label}</.label>
                <.input
                  id={"popover-basic-#{key}"}
                  name={key}
                  value={value}
                  size="sm"
                  class="col-span-2"
                />
              </div>
            </div>
          </div>
        </.popover_content>
      </.popover>
    </div>
    """
  end

  defp fields do
    [
      {"width", dgettext("examples", "Width"), "100%"},
      {"max-width", dgettext("examples", "Max. width"), "300px"},
      {"height", dgettext("examples", "Height"), "25px"},
      {"max-height", dgettext("examples", "Max. height"), "none"}
    ]
  end
end
