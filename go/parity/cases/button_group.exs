defmodule Parity.Cases.ButtonGroup do
  use Parity.Cases
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button

  def cases do
    assigns = %{}

    [
      {"horizontal",
       ~H"""
       <.button_group label="Actions" class="mt-2">
         <.button_group_text>Unit</.button_group_text>
         <.button variant="outline">Go</.button>
       </.button_group>
       """},
      {"vertical with separator",
       ~H"""
       <.button_group orientation="vertical">
         <.button variant="secondary">Up</.button>
         <.button_group_separator orientation="horizontal" />
         <.button variant="secondary">Down</.button>
       </.button_group>
       """}
    ]
  end
end
