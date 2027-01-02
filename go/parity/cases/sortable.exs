defmodule Parity.Cases.Sortable do
  use Parity.Cases
  import MojaUI.Components.Sortable

  def cases do
    assigns = %{}

    [
      {"default",
       ~H"""
       <.sortable id="s" label="Items">
         <:item value="a" label="First">First</:item>
         <:item value="b c" label="Second" disabled>Second</:item>
       </.sortable>
       """},
      {"empty",
       ~H"""
       <.sortable id="s" label="Items">
         <:item :for={_ <- []} value="" label=""></:item>
         <:empty>None</:empty>
       </.sortable>
       """},
      {"plain disabled",
       ~H"""
       <.sortable id="s" aria-labelledby="heading" variant="plain" size="sm" disabled>
         <:item value="a" label="A">A</:item>
       </.sortable>
       """},
      {"custom handle",
       ~H"""
       <.sortable id="s" label="Items" handle="custom" indicator="line">
         <:item value="a" label="A">
           <.sortable_handle for="s" label="A">::</.sortable_handle>
           A
         </:item>
       </.sortable>
       """}
    ]
  end
end
