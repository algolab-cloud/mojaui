defmodule Parity.Cases.Sidebar do
  use Parity.Cases
  import MojaUI.Components.Icon
  import MojaUI.Components.Sidebar

  def cases do
    assigns = %{}

    [
      {"static collapsible none",
       ~H"""
       <.sidebar_provider>
         <.sidebar id="sb" collapsible="none">
           <.sidebar_header>Header</.sidebar_header>
           <.sidebar_content>
             <.sidebar_group>
               <.sidebar_group_label>Nav</.sidebar_group_label>
               <.sidebar_group_action label="Add"><.icon name="plus" /></.sidebar_group_action>
               <.sidebar_group_content>
                 <.sidebar_menu>
                   <.sidebar_menu_item>
                     <.sidebar_menu_button href="/home" current>Home</.sidebar_menu_button>
                   </.sidebar_menu_item>
                 </.sidebar_menu>
               </.sidebar_group_content>
             </.sidebar_group>
           </.sidebar_content>
           <.sidebar_footer>Footer</.sidebar_footer>
         </.sidebar>
         <.sidebar_inset>Body</.sidebar_inset>
       </.sidebar_provider>
       """},
      {"collapsed end floating",
       ~H"""
       <.sidebar_provider style="--sidebar-width: 14rem;">
         <.sidebar
           id="sb"
           side="end"
           variant="floating"
           collapsible="icon"
           open={false}
           cookie="nav_open"
           shortcut="k"
           on_open_change="toggled"
         >
           <.sidebar_content>
             <.sidebar_group>
               <.sidebar_menu>
                 <.sidebar_menu_item>
                   <.sidebar_menu_button variant="outline" size="sm">Action</.sidebar_menu_button>
                   <.sidebar_menu_action label="More" show_on_hover>
                     <.icon name="ellipsis" />
                   </.sidebar_menu_action>
                 </.sidebar_menu_item>
                 <.sidebar_menu_item>
                   <.sidebar_menu_button size="lg" href="/team">Team</.sidebar_menu_button>
                   <.sidebar_menu_badge>9</.sidebar_menu_badge>
                 </.sidebar_menu_item>
                 <.sidebar_menu_item>
                   <.sidebar_menu_skeleton />
                 </.sidebar_menu_item>
               </.sidebar_menu>
               <.sidebar_menu_sub>
                 <.sidebar_menu_sub_item>
                   <.sidebar_menu_sub_button size="sm" patch="?sub=1" current>Sub</.sidebar_menu_sub_button>
                 </.sidebar_menu_sub_item>
               </.sidebar_menu_sub>
             </.sidebar_group>
           </.sidebar_content>
           <.sidebar_rail />
         </.sidebar>
         <.sidebar_inset tag="div"><.sidebar_trigger for="sb" /></.sidebar_inset>
       </.sidebar_provider>
       """}
    ]
  end
end
