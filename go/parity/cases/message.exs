defmodule Parity.Cases.Message do
  use Parity.Cases
  import MojaUI.Components.Message

  def cases do
    assigns = %{}

    [
      {"start and end",
       ~H"""
       <.message_group id="mg" class="gap-3">
         <.message id="m1">
           <.message_avatar><span>A</span></.message_avatar>
           <.message_content>
             <.message_header>Amara</.message_header>
             <p>Hello</p>
             <.message_footer>09:41</.message_footer>
           </.message_content>
         </.message>
         <.message id="m2" align="end">
           <.message_content>
             <p>Hi</p>
           </.message_content>
         </.message>
       </.message_group>
       """},
      {"animate with id",
       ~H"""
       <.message id="m-new" animate class="mt-1">
         <.message_content>
           <p>Arrived</p>
         </.message_content>
       </.message>
       """}
    ]
  end
end
