defmodule Parity.Cases.DataList do
  use Parity.Cases
  import MojaUI.Components.DataList

  def cases do
    assigns = %{}

    [
      {"plain item",
       ~H"""
       <.data_list>
         <.data_list_item title="Order 1" />
       </.data_list>
       """},
      {"href and body",
       ~H"""
       <.data_list class="max-w-sm">
         <.data_list_item title="Order 2" value="$12" sub="Today" href="/orders/2" class="bg-card">
           <:meta label="Region">North</:meta>
           <:footer_start>Open</:footer_start>
           <:body>
             <p>Inline note</p>
           </:body>
         </.data_list_item>
       </.data_list>
       """},
      {"unframed current",
       ~H"""
       <.data_list framed={false}>
         <.data_list_item title="Order 3" current />
       </.data_list>
       """}
    ]
  end
end
