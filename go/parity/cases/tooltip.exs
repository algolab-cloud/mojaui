defmodule Parity.Cases.Tooltip do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.Tooltip

  def cases do
    assigns = %{}

    [
      {"default",
       ~H"""
       <.tooltip id="t1">
         <.tooltip_trigger><.button>Save</.button></.tooltip_trigger>
         <.tooltip_content>Save changes</.tooltip_content>
       </.tooltip>
       """},
      {"delay and description",
       ~H"""
       <.tooltip id="t2" delay={300} type="description" class="me-2">
         <.tooltip_trigger class="inline-block"><.button>Info</.button></.tooltip_trigger>
         <.tooltip_content side="bottom" align="start" align_offset={6} side_offset={4}>
           Extra detail
         </.tooltip_content>
       </.tooltip>
       """},
      {"popover no arrow",
       ~H"""
       <.tooltip id="t3" type="label">
         <.tooltip_trigger><.button>More</.button></.tooltip_trigger>
         <.tooltip_content variant="popover" size="lg" arrow={false} class="text-start">
           Longer note
         </.tooltip_content>
       </.tooltip>
       """}
    ]
  end
end
