defmodule Parity.Cases.ContextMenu do
  use Parity.Cases
  import MojaUI.Components.ContextMenu

  def cases do
    assigns = %{}

    [
      {"disabled trigger and placement",
       ~H"""
       <.context_menu id="cm" on_open_change="toggled" remount_on={["x"]} class="inline-block">
         <.context_menu_trigger disabled tabindex="-1" class="p-4">Area</.context_menu_trigger>
         <.context_menu_content side="top" align="end" side_offset={6} align_offset={-2} class="w-48">
           <.context_menu_group class="py-1">
             <.context_menu_label inset>Heading</.context_menu_label>
             <.context_menu_item navigate="/home" value="home">Home</.context_menu_item>
             <.context_menu_item patch="/next" inset>Next</.context_menu_item>
             <.context_menu_item href="/file.txt" disabled variant="destructive">
               File
             </.context_menu_item>
           </.context_menu_group>
           <.context_menu_separator />
           <.context_menu_sub>
             <.context_menu_sub_trigger disabled>More</.context_menu_sub_trigger>
             <.context_menu_sub_content side_offset={4}>
               <.context_menu_item>Inner</.context_menu_item>
             </.context_menu_sub_content>
           </.context_menu_sub>
         </.context_menu_content>
       </.context_menu>
       """},
      {"checkbox and radio disabled",
       ~H"""
       <.context_menu id="cm-opts" {context_menu_state(checked: %{"a" => true}, values: %{"g" => "one"})}>
         <.context_menu_trigger>Open</.context_menu_trigger>
         <.context_menu_content>
           <.context_menu_checkbox_item value="a" checked disabled on_change="chg">
             Check A
           </.context_menu_checkbox_item>
           <.context_menu_radio_group name="g" value="one" on_change="rad">
             <.context_menu_radio_item value="one">One</.context_menu_radio_item>
             <.context_menu_radio_item value="two" disabled>Two</.context_menu_radio_item>
           </.context_menu_radio_group>
         </.context_menu_content>
       </.context_menu>
       """}
    ]
  end
end
