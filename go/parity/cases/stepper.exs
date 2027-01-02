defmodule Parity.Cases.Stepper do
  use Parity.Cases
  import MojaUI.Components.Stepper

  def cases do
    assigns = %{}

    [
      {"all done",
       ~H"""
       <.stepper value={4}>
         <:step label="One" />
         <:step label="Two" />
       </.stepper>
       """},
      {"explicit done and error without link",
       ~H"""
       <.stepper value={1} class="max-w-lg">
         <:step label="One" />
         <:step label="Two" done={true} />
         <:step label="Three" error />
       </.stepper>
       """}
    ]
  end
end
