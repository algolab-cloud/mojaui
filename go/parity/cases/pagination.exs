defmodule Parity.Cases.Pagination do
  use Parity.Cases
  import MojaUI.Components.Pagination

  def cases do
    assigns = %{}

    [
      {"pages path middle",
       ~H"""
       <.pagination>
         <.pagination_pages page={6} count={12} path={&"?p=#{&1}"} />
       </.pagination>
       """},
      {"pages path end",
       ~H"""
       <.pagination>
         <.pagination_pages page={12} count={12} path={&"?p=#{&1}"} />
       </.pagination>
       """},
      {"pages short count",
       ~H"""
       <.pagination>
         <.pagination_pages page={1} count={3} path={&"?p=#{&1}"} siblings={0} />
       </.pagination>
       """},
      {"custom prev next text and ellipsis label",
       ~H"""
       <.pagination label="Results">
         <.pagination_content>
           <.pagination_item>
             <.pagination_previous href="#prev">Back</.pagination_previous>
           </.pagination_item>
           <.pagination_item><.pagination_ellipsis label="Hidden" /></.pagination_item>
           <.pagination_item>
             <.pagination_next href="#next">Forward</.pagination_next>
           </.pagination_item>
         </.pagination_content>
       </.pagination>
       """}
    ]
  end
end
