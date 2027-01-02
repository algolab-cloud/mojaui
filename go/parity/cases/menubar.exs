defmodule Parity.Cases.Menubar do
  use Parity.Cases
  import MojaUI.Components.Menubar

  def cases do
    assigns = %{}

    [
      {"links, group, label and placement",
       ~H"""
       <.menubar id="mb" on_open_change="toggled" remount_on={["v1"]}>
         <.menubar_menu>
           <.menubar_trigger class="px-3">Menu</.menubar_trigger>
           <.menubar_content side="top" align="end" side_offset={4} align_offset={0} class="w-48">
             <.menubar_group class="py-1">
               <.menubar_label inset>Section</.menubar_label>
               <.menubar_item navigate="/home" value="home">Home</.menubar_item>
               <.menubar_item patch="/next" inset>Next</.menubar_item>
               <.menubar_item href="/file.txt" variant="destructive" disabled>Delete</.menubar_item>
             </.menubar_group>
             <.menubar_separator />
             <.menubar_sub>
               <.menubar_sub_trigger inset disabled>More</.menubar_sub_trigger>
               <.menubar_sub_content side_offset={4}>
                 <.menubar_item>Sub</.menubar_item>
               </.menubar_sub_content>
             </.menubar_sub>
           </.menubar_content>
         </.menubar_menu>
       </.menubar>
       """},
      {"checkbox and radio disabled",
       ~H"""
       <.menubar
         id="mb-opts"
         label="Options"
         {menubar_state(checked: %{"a" => true}, values: %{"g" => "one"})}
       >
         <.menubar_menu>
           <.menubar_trigger>View</.menubar_trigger>
           <.menubar_content>
             <.menubar_checkbox_item value="a" checked disabled on_change="chg">
               Check A
             </.menubar_checkbox_item>
             <.menubar_radio_group name="g" value="one" on_change="rad">
               <.menubar_radio_item value="one">One</.menubar_radio_item>
               <.menubar_radio_item value="two" disabled>Two</.menubar_radio_item>
             </.menubar_radio_group>
           </.menubar_content>
         </.menubar_menu>
       </.menubar>
       """}
    ]
  end
end
