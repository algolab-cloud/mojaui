defmodule Parity.Cases.DropdownMenu do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenu

  def cases do
    assigns = %{}

    [
      {"closed and open",
       ~H"""
       <.dropdown_menu id="dm" open on_open_change="toggled" class="me-2">
         <.dropdown_menu_trigger class="ms-1">
           <.button variant="outline">Open</.button>
         </.dropdown_menu_trigger>
         <.dropdown_menu_content side="top" align="end" side_offset={8} align_offset={-4} class="w-48">
           <.dropdown_menu_group class="py-1">
             <.dropdown_menu_label inset>Account</.dropdown_menu_label>
             <.dropdown_menu_item inset on_select="pick" value="profile">
               Profile
               <.dropdown_menu_shortcut>⌘P</.dropdown_menu_shortcut>
             </.dropdown_menu_item>
             <.dropdown_menu_item disabled>Disabled</.dropdown_menu_item>
           </.dropdown_menu_group>
           <.dropdown_menu_separator />
           <.dropdown_menu_item variant="destructive" on_select="del" value="rm">
             Delete
           </.dropdown_menu_item>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """},
      {"icon trigger disabled",
       ~H"""
       <.dropdown_menu id="dm-icon">
         <.dropdown_menu_trigger label="Actions" disabled class="size-8" />
         <.dropdown_menu_content>
           <.dropdown_menu_item>One</.dropdown_menu_item>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """},
      {"link items",
       ~H"""
       <.dropdown_menu id="dm-links" remount_on={["a", "b"]}>
         <.dropdown_menu_trigger label="Links" />
         <.dropdown_menu_content>
           <.dropdown_menu_item navigate="/home" value="home">Home</.dropdown_menu_item>
           <.dropdown_menu_item patch="/items?p=2" inset>Next</.dropdown_menu_item>
           <.dropdown_menu_item href="/file.txt" variant="destructive" disabled>
             Download
           </.dropdown_menu_item>
         </.dropdown_menu_content>
       </.dropdown_menu>
       """}
    ]
  end
end
