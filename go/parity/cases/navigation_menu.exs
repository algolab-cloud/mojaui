defmodule Parity.Cases.NavigationMenu do
  use Parity.Cases
  import MojaUI.Components.NavigationMenu

  def cases do
    assigns = %{}

    [
      {"default label, delays, disabled trigger and follow hover",
       ~H"""
       <.navigation_menu
         id="nm"
         value="docs"
         open_on_hover={false}
         delay={100}
         close_delay={150}
         class="mx-auto"
       >
         <.navigation_menu_list for="nm">
           <.navigation_menu_item for="nm" value="docs">
             <.navigation_menu_trigger for="nm" value="docs" disabled>Docs</.navigation_menu_trigger>
             <.navigation_menu_content for="nm" value="docs" side_offset={10} class="w-64">
               <.navigation_menu_link
                 for="nm"
                 id="nm-custom"
                 navigate="/docs/start"
                 current
                 close_on_select
               >
                 Start
               </.navigation_menu_link>
             </.navigation_menu_content>
           </.navigation_menu_item>
         </.navigation_menu_list>
         <.navigation_menu_indicator for="nm" follow_hover />
       </.navigation_menu>
       """},
      {"viewport without remount",
       ~H"""
       <.navigation_menu id="nm-vp" viewport label="Main nav">
         <.navigation_menu_list for="nm-vp">
           <.navigation_menu_item for="nm-vp" value="one">
             <.navigation_menu_link for="nm-vp" href="/one" class={navigation_menu_trigger_style()}>
               One
             </.navigation_menu_link>
           </.navigation_menu_item>
         </.navigation_menu_list>
       </.navigation_menu>
       """}
    ]
  end
end
