defmodule MojaUI.Examples.DataList.Open do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataList

  def title, do: dgettext("examples", "Open, without a box")

  def description,
    do: dgettext("examples", "The same list without a frame.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="max-w-md p-6">
      <.data_list id="list-open" framed={false}>
        <.data_list_item
          title="INV-1042"
          value="TZS 120,000"
          sub={dgettext("examples", "2 Dec")}
          patch="?id=1042"
        >
          <:meta label={dgettext("examples", "Customer")}>{"Asha"}</:meta>
        </.data_list_item>
        <.data_list_item title="INV-1041" value="TZS 45,000" sub={dgettext("examples", "1 Dec")}>
          <:meta label={dgettext("examples", "Customer")}>{"Juma"}</:meta>
        </.data_list_item>
      </.data_list>
    </div>
    """
  end
end
