defmodule Parity.Cases.DropdownMenuExtras do
  use Parity.Cases
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras

  def cases do
    assigns = %{}

    [
      {"checkbox items",
       ~H"""
       <.dropdown_menu id="m">
         <.dropdown_menu_trigger label="View" />
         <.dropdown_menu_content>
           <.dropdown_menu_checkbox_item value="a" checked on_change="t">A</.dropdown_menu_checkbox_item>
           <.dropdown_menu_checkbox_item value="b" disabled class="font-bold">
             B
           </.dropdown_menu_checkbox_item>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """},
      {"radio group",
       ~H"""
       <.dropdown_menu id="m">
         <.dropdown_menu_trigger label="Theme" />
         <.dropdown_menu_content>
           <.dropdown_menu_radio_group name="theme" value="dark" on_change="pick" class="gap-1">
             <.dropdown_menu_radio_item value="light">Light</.dropdown_menu_radio_item>
             <.dropdown_menu_radio_item value="dark" disabled>Dark</.dropdown_menu_radio_item>
           </.dropdown_menu_radio_group>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """},
      {"sub menu",
       ~H"""
       <.dropdown_menu id="m">
         <.dropdown_menu_trigger label="More" />
         <.dropdown_menu_content>
           <.dropdown_menu_sub>
             <.dropdown_menu_sub_trigger inset>More</.dropdown_menu_sub_trigger>
             <.dropdown_menu_sub_content side_offset={4} class="w-48">
               <.dropdown_menu_item value="x">X</.dropdown_menu_item>
             </.dropdown_menu_sub_content>
           </.dropdown_menu_sub>
           <.dropdown_menu_sub>
             <.dropdown_menu_sub_trigger disabled>Off</.dropdown_menu_sub_trigger>
             <.dropdown_menu_sub_content>
               <.dropdown_menu_item value="y">Y</.dropdown_menu_item>
             </.dropdown_menu_sub_content>
           </.dropdown_menu_sub>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """},
      {"state attrs",
       ~H"""
       <.dropdown_menu
         id="m"
         {dropdown_menu_state(checked: %{"a" => true}, values: %{"theme" => "dark"})}
       >
         <.dropdown_menu_trigger label="State" />
         <.dropdown_menu_content>
           <.dropdown_menu_checkbox_item value="a">A</.dropdown_menu_checkbox_item>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """}
    ]
  end
end
