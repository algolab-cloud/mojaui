defmodule Parity.Cases.HoverCard do
  use Parity.Cases
  import MojaUI.Components.HoverCard

  def cases do
    assigns = %{}

    [
      {"default",
       ~H"""
       <.hover_card id="hc1">
         <.hover_card_trigger><a href="#a">@user</a></.hover_card_trigger>
         <.hover_card_content>Preview</.hover_card_content>
       </.hover_card>
       """},
      {"open with delays and offsets",
       ~H"""
       <.hover_card id="hc2" open delay={200} close_delay={100} class="me-2">
         <.hover_card_trigger class="inline-block"><a href="#b">@user</a></.hover_card_trigger>
         <.hover_card_content
           side="top"
           align="end"
           side_offset={8}
           align_offset={-4}
           size="lg"
           class="text-start"
         >
           Details
         </.hover_card_content>
       </.hover_card>
       """},
      {"small size",
       ~H"""
       <.hover_card id="hc3" delay={0} close_delay={0}>
         <.hover_card_trigger><a href="#c">@user</a></.hover_card_trigger>
         <.hover_card_content size="sm">Short</.hover_card_content>
       </.hover_card>
       """}
    ]
  end
end
