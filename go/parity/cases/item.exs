defmodule Parity.Cases.Item do
  use Parity.Cases
  import MojaUI.Components.Item

  def cases do
    assigns = %{}

    [
      {"header footer image",
       ~H"""
       <.item_group class="gap-2">
         <.item variant="outline" hover="lift">
           <.item_header><span>Header</span></.item_header>
           <.item_media variant="image"><img src="/logo.png" alt="Logo" /></.item_media>
           <.item_content>
             <.item_title>Title</.item_title>
             <.item_description>Details</.item_description>
           </.item_content>
           <.item_footer><span>Footer</span></.item_footer>
         </.item>
         <.item_separator />
       </.item_group>
       """},
      {"hover and patch",
       ~H"""
       <.item variant="muted" size="sm" hover="nudge" patch="/next">
         <.item_content>
           <.item_title>Next</.item_title>
         </.item_content>
       </.item>
       """}
    ]
  end
end
