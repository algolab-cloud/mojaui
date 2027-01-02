defmodule Parity.Cases.InputGroup do
  use Parity.Cases
  import MojaUI.Components.InputGroup
  import MojaUI.Components.Icon

  def cases do
    assigns = %{}

    [
      {"block start",
       ~H"""
       <.input_group class="max-w-md">
         <.input_group_addon align="block-start" class="border-b">
           <.input_group_text>Note</.input_group_text>
         </.input_group_addon>
         <.input_group_textarea id="ig-note" name="note" />
       </.input_group>
       """},
      {"button sizes",
       ~H"""
       <.input_group>
         <.input_group_input id="ig-q" type="search" />
         <.input_group_addon align="inline-end">
           <.input_group_button size="icon-sm" label="Clear">
             <.icon name="x" />
           </.input_group_button>
         </.input_group_addon>
       </.input_group>
       """}
    ]
  end
end
