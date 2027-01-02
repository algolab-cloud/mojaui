defmodule Parity.Cases.PromptInput do
  use Parity.Cases
  import MojaUI.Components.PromptInput

  def cases do
    assigns = %{}

    [
      {"defaults",
       ~H"""
       <.prompt_input id="pi-1" on_submit="ask" />
       """},
      {"header tools and options",
       ~H"""
       <.prompt_input
         id="pi-2"
         name="question"
         value="Draft"
         rows={4}
         allow_empty
         on_submit="ask"
         on_change="change"
         send_label="Ask"
         class="bg-muted"
       >
         <:header><span>file.txt</span></:header>
         <:tools><span>tool</span></:tools>
       </.prompt_input>
       """},
      {"busy stop and disabled",
       ~H"""
       <div>
         <.prompt_input id="pi-stop" on_submit="ask" on_stop="stop" busy stop_label="Halt" />
         <.prompt_input id="pi-wait" on_submit="ask" busy />
         <.prompt_input id="pi-off" on_submit="ask" disabled />
       </div>
       """}
    ]
  end
end
