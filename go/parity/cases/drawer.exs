defmodule Parity.Cases.Drawer do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.Drawer

  def cases do
    assigns = %{}

    [
      {"closed default",
       ~H"""
       <.drawer id="dr1" class="me-2">
         <.drawer_trigger for="dr1" variant="outline">Open</.drawer_trigger>
         <.drawer_content for="dr1">
           <.drawer_header>
             <.drawer_title for="dr1">Title</.drawer_title>
             <.drawer_description for="dr1">Desc</.drawer_description>
           </.drawer_header>
           <.drawer_footer>
             <.drawer_close for="dr1"><.button variant="outline">Close</.button></.drawer_close>
           </.drawer_footer>
         </.drawer_content>
       </.drawer>
       """},
      {"non-dismissible with close and lg",
       ~H"""
       <.drawer id="dr2" open side="end" dismissible={false}>
         <.drawer_trigger for="dr2" size="icon" label="Open">x</.drawer_trigger>
         <.drawer_content for="dr2" size="lg" handle="none" show_close close_label="Dismiss">
           <.drawer_title for="dr2">T</.drawer_title>
         </.drawer_content>
       </.drawer>
       """},
      {"snap points with custom handle label",
       ~H"""
       <.drawer id="dr3" snap_points={[0.5, 1]} snap_point="0.5">
         <.drawer_trigger for="dr3">Snap</.drawer_trigger>
         <.drawer_content for="dr3" size="full" handle="button" handle_label="Resize">
           <.drawer_title for="dr3">Snaps</.drawer_title>
         </.drawer_content>
       </.drawer>
       """}
    ]
  end
end
