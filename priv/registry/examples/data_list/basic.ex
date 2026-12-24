defmodule MojaUI.Examples.DataList.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataList

  def title, do: dgettext("examples", "Stacked records")

  def description,
    do: dgettext("examples", "Records as stacked rows, with details and a footer on each.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="max-w-md p-6">
      <.data_list id="list-boxed">
        <.data_list_item
          title="INV-1042"
          value="TZS 120,000"
          sub={dgettext("examples", "2 Dec")}
          patch="?id=1042"
          current
        >
          <:meta label={dgettext("examples", "Customer")}>{"Asha"}</:meta>
          <:meta label={dgettext("examples", "Channel")}>{"M-Pesa"}</:meta>
          <:footer_start>{dgettext("examples", "Paid")}</:footer_start>
          <:footer_end>10:42</:footer_end>
        </.data_list_item>
        <.data_list_item
          title="INV-1041"
          value="TZS 45,000"
          sub={dgettext("examples", "1 Dec")}
          patch="?id=1041"
        >
          <:meta label={dgettext("examples", "Customer")}>{"Juma"}</:meta>
          <:footer_end>16:05</:footer_end>
        </.data_list_item>
      </.data_list>
    </div>
    """
  end
end
