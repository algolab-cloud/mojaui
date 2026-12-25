defmodule MojaUI.Examples.DataList.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataList
  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Titles start on the right and values end on the left.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-md p-6">
      <.data_list id="data-list-rtl">
        <.data_list_item
          title={dgettext("examples", "Neema Kileo")}
          value="2:14"
          sub={dgettext("examples", "10 minutes ago")}
        >
          <:meta label={dgettext("examples", "Branch")}>{dgettext("examples", "Central")}</:meta>
          <:footer_start>
            <.badge variant="secondary">{dgettext("examples", "Answered")}</.badge>
          </:footer_start>
          <:footer_end>09:12</:footer_end>
        </.data_list_item>
        <.data_list_item
          title="+255 700 000 000"
          value="0:00"
          sub={dgettext("examples", "1 hour ago")}
        >
          <:meta label={dgettext("examples", "Branch")}>{dgettext("examples", "North")}</:meta>
          <:footer_start>
            <.badge variant="destructive">{dgettext("examples", "Missed")}</.badge>
          </:footer_start>
          <:footer_end>08:20</:footer_end>
        </.data_list_item>
      </.data_list>
    </div>
    """
  end
end
