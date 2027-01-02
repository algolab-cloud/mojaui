defmodule Parity.Cases.Alert do
  use Parity.Cases
  import MojaUI.Components.{Alert, Icon}

  def cases do
    variants =
      for variant <- ~w(default destructive success warning info) do
        assigns = %{variant: variant}

        {"variant #{variant}",
         ~H"""
         <.alert variant={@variant}>
           <:icon><.icon name="info" /></:icon>
           <.alert_title>Title</.alert_title>
           <.alert_description>Description</.alert_description>
         </.alert>
         """}
      end

    assigns = %{}

    variants ++
      [
        {"no icon and custom role",
         ~H"""
         <.alert id="a1" role="region" class="mt-4" data-test="ok">
           <.alert_title class="line-clamp-none">Saved</.alert_title>
           <.alert_description class="text-xs">All done.</.alert_description>
         </.alert>
         """},
        {"dismissible with event",
         ~H"""
         <.alert id="a2" variant="warning" dismissible on_dismiss="dismiss_alert" animate>
           <.alert_title>Watch out</.alert_title>
         </.alert>
         """}
      ]
  end
end
