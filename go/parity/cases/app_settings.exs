defmodule Parity.Cases.AppSettings do
  use Parity.Cases
  import MojaUI.Components.{AppSettings, Button}

  def cases do
    assigns = %{
      sections: [
        %{id: "general", label: "General", icon: "settings", href: "/settings/general"},
        %{id: "security", label: "Security", patch: "?section=security"}
      ]
    }

    [
      {"default with actions and save bar",
       ~H"""
       <.app_settings
         id="as"
         sections={@sections}
         section="general"
         title="Workspace"
         description="Manage preferences"
         class="mt-2"
       >
         <:actions><.button size="sm">Reset</.button></:actions>
         <.settings_group title="General" description="Basic options">
           <.setting label="Name" description="Shown everywhere" for="ws-name" stacked>
             <input id="ws-name" />
           </.setting>
           <.setting label="Active">
             <span>Yes</span>
           </.setting>
         </.settings_group>
         <.settings_group title="Danger" danger>
           <.setting label="Remove"><.button variant="destructive" size="sm">Remove</.button></.setting>
         </.settings_group>
         <.save_bar form="ws-form" text="Unsaved edits" on_discard="discard" loading />
       </.app_settings>
       """},
      {"loading state",
       ~H"""
       <.app_settings id="as" sections={@sections} section="security" loading>
         <span>Hidden</span>
       </.app_settings>
       """},
      {"save bar default text no discard", ~H|<.save_bar />|}
    ]
  end
end
