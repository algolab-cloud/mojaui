defmodule Parity.Cases.Collapsible do
  use Parity.Cases
  import MojaUI.Components.Collapsible

  def cases do
    assigns = %{}

    [
      {"closed",
       ~H"""
       <.collapsible id="c1">
         <.collapsible_trigger>More</.collapsible_trigger>
         <.collapsible_content>Body</.collapsible_content>
       </.collapsible>
       """},
      {"open",
       ~H"""
       <.collapsible id="c2" open class="gap-2">
         <.collapsible_trigger label="Details" class="font-medium">More</.collapsible_trigger>
         <.collapsible_content class="mt-2">Body</.collapsible_content>
       </.collapsible>
       """},
      {"no id",
       ~H"""
       <.collapsible>
         <.collapsible_trigger>More</.collapsible_trigger>
         <.collapsible_content>Body</.collapsible_content>
       </.collapsible>
       """},
      {"server owned closed",
       ~H"""
       <.collapsible :let={c} id="c3" open={false} on_open_change="toggle">
         <.collapsible_trigger {c}>More</.collapsible_trigger>
         <.collapsible_content>Body</.collapsible_content>
       </.collapsible>
       """},
      {"server owned open",
       ~H"""
       <.collapsible :let={c} id="c4" open={true} on_open_change="toggle">
         <.collapsible_trigger {c}>More</.collapsible_trigger>
         <.collapsible_content>Body</.collapsible_content>
       </.collapsible>
       """}
    ]
  end
end
