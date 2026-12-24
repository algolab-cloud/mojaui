defmodule MojaUI.Examples.Popover.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Start and end follow the reading direction.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex justify-center py-20">
      <.popover id={"#{@id}-pop"}>
        <.popover_trigger for={"#{@id}-pop"}>{"الإعدادات"}</.popover_trigger>
        <.popover_content for={"#{@id}-pop"} align="start" class="w-56">
          <.popover_header>
            <.popover_title for={"#{@id}-pop"}>{"المظهر"}</.popover_title>
            <.popover_description for={"#{@id}-pop"}>{"اختر ما يناسبك."}</.popover_description>
          </.popover_header>
        </.popover_content>
      </.popover>
    </div>
    """
  end
end
