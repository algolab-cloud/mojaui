defmodule MojaUI.Examples.Table.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Columns start at the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-md">
      <.table label="الفواتير">
        <.table_header>
          <.table_row>
            <.table_head>{"الفاتورة"}</.table_head><.table_head class="text-end">
              {"المبلغ"}
            </.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row>
            <.table_cell>1042</.table_cell><.table_cell class="text-end">12,000</.table_cell>
          </.table_row>
          <.table_row>
            <.table_cell>1043</.table_cell><.table_cell class="text-end">18,500</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
