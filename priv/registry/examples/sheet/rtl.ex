defmodule MojaUI.Examples.Sheet.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Open it from the left, the end side of a right-to-left page.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar">
      <.sheet id={"#{@id}-sheet"} side="end">
        <.sheet_trigger for={"#{@id}-sheet"} variant="outline">{"فتح"}</.sheet_trigger>
        <.sheet_content for={"#{@id}-sheet"} close_label="إغلاق">
          <.sheet_header>
            <.sheet_title for={"#{@id}-sheet"}>{"ساعات العمل"}</.sheet_title>
            <.sheet_description for={"#{@id}-sheet"}>{"من الإثنين إلى السبت."}</.sheet_description>
          </.sheet_header>
        </.sheet_content>
      </.sheet>
    </div>
    """
  end
end
