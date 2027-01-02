defmodule Parity.Cases.Accordion do
  use Parity.Cases
  import MojaUI.Components.Accordion

  def cases do
    assigns = %{}

    [
      {"separate variant",
       ~H"""
       <.accordion :let={a} id="sep" variant="separate" class="max-w-md">
         <.accordion_item {a} value="one" id="sep-one">
           <.accordion_trigger icon="plus">First</.accordion_trigger>
           <.accordion_content class="text-muted-foreground">Body one</.accordion_content>
         </.accordion_item>
         <.accordion_item {a} value="two" id="sep-two" open={true}>
           <.accordion_trigger icon="none">Second</.accordion_trigger>
           <.accordion_content>Body two</.accordion_content>
         </.accordion_item>
       </.accordion>
       """},
      {"standalone item",
       ~H"""
       <.accordion_item value="solo" id="solo-item" open={false}>
         <.accordion_trigger>Solo</.accordion_trigger>
         <.accordion_content>Solo body</.accordion_content>
       </.accordion_item>
       """}
    ]
  end
end
