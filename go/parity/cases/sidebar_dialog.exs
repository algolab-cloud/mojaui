defmodule Parity.Cases.SidebarDialog do
  use Parity.Cases
  import MojaUI.Components.{SidebarDialog, Button}

  def cases do
    assigns = %{
      sections: [
        %{id: "general", label: "General", icon: "settings"},
        %{id: "sound", label: "Sound", icon: "play"}
      ]
    }

    [
      {"open with trigger, description, and footer",
       ~H"""
       <.sidebar_dialog
         id="sd"
         title="Prefs"
         description="Change prefs"
         sections={@sections}
         section="general"
         on_section="sec"
         open
         on_open_change="chg"
       >
         <:trigger variant="default">Open</:trigger>
         <p>Fields</p>
         <:footer><.button size="sm">Save</.button></:footer>
       </.sidebar_dialog>
       """},
      {"loading without trigger or footer",
       ~H"""
       <.sidebar_dialog
         id="sd2"
         title="Prefs"
         sections={@sections}
         section="sound"
         loading
         class="sm:max-w-3xl"
       >
         <p>Hidden</p>
       </.sidebar_dialog>
       """}
    ]
  end
end
