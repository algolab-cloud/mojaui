defmodule Parity.Cases.MessageScroller do
  use Parity.Cases
  import MojaUI.Components.MessageScroller

  def cases do
    assigns = %{}

    [
      {"defaults",
       ~H"""
       <.message_scroller id="ms-1" class="h-64">
         <.message_scroller_viewport>
           <.message_scroller_content id="ms-1-list">
             <.message_scroller_item id="i1">First</.message_scroller_item>
             <.message_scroller_item id="i2" scroll_anchor>Second</.message_scroller_item>
           </.message_scroller_content>
         </.message_scroller_viewport>
         <.message_scroller_button />
       </.message_scroller>
       """},
      {"options and start button",
       ~H"""
       <.message_scroller id="ms-2" auto_scroll={false} threshold={80} anchor_turns>
         <.message_scroller_viewport class="bg-muted">
           <.message_scroller_content announce={false} class="gap-4">
             <.message_scroller_item class="p-2">Item</.message_scroller_item>
           </.message_scroller_content>
         </.message_scroller_viewport>
         <.message_scroller_button direction="start" variant="outline" size="icon" label="Top" />
       </.message_scroller>
       """}
    ]
  end
end
