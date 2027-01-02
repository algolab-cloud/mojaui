defmodule Parity.Cases.ListState do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.ListState

  def cases do
    assigns = %{}

    [
      {"empty default",
       ~H"""
       <.list_empty />
       """},
      {"empty sm with action",
       ~H"""
       <.list_empty
         size="sm"
         icon="search"
         title="No matches"
         description="Try another query."
         class="border"
       >
         <:action>
           <.button variant="outline" size="sm">Reset</.button>
         </:action>
       </.list_empty>
       """},
      {"error without retry",
       ~H"""
       <.list_error />
       """},
      {"error with message and retry",
       ~H"""
       <.list_error message="Network down" on_retry="reload" class="border" />
       """},
      {"skeleton default",
       ~H"""
       <.list_skeleton />
       """},
      {"skeleton custom",
       ~H"""
       <.list_skeleton rows={2} cols={3} label="Fetching" class="border" />
       """}
    ]
  end
end
