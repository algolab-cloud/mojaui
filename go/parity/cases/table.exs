defmodule Parity.Cases.Table do
  use Parity.Cases
  import MojaUI.Components.Table

  def cases do
    looks =
      for size <- ~w(sm default lg),
          lines <- ~w(rows cells none) do
        assigns = %{size: size, lines: lines}

        {"#{size} #{lines}",
         ~H"""
         <.table size={@size} lines={@lines}>
           <.table_header>
             <.table_row>
               <.table_head scope="col">Name</.table_head>
               <.table_head scope="col" class="text-end">Value</.table_head>
             </.table_row>
           </.table_header>
           <.table_body>
             <.table_row>
               <.table_cell>One</.table_cell>
               <.table_cell class="text-end">1</.table_cell>
             </.table_row>
           </.table_body>
         </.table>
         """}
      end

    assigns = %{}

    looks ++
      [
        {"full options",
         ~H"""
         <.table label="Orders" striped sticky container_class="max-h-40" class="text-xs" data-t="1">
           <.table_caption class="mt-2">Totals</.table_caption>
           <.table_header class="bg-muted">
             <.table_row>
               <.table_head colspan="2">All</.table_head>
             </.table_row>
           </.table_header>
           <.table_body>
             <.table_row data-state="selected" enter>
               <.table_cell colspan="2">Row</.table_cell>
             </.table_row>
           </.table_body>
           <.table_footer class="text-xs">
             <.table_row>
               <.table_cell>Sum</.table_cell>
               <.table_cell>10</.table_cell>
             </.table_row>
           </.table_footer>
         </.table>
         """}
      ]
  end
end
