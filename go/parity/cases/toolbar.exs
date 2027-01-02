defmodule Parity.Cases.Toolbar do
  use Parity.Cases
  import MojaUI.Components.Toolbar
  import MojaUI.Components.Input

  def cases do
    assigns = %{}

    [
      {"active with search clear",
       ~H"""
       <.toolbar
         for={Phoenix.Component.to_form(%{}, as: :f)}
         id="tb"
         phx-change="filter"
         active
         on_clear="clear"
         clear_label="Reset"
       >
         <.toolbar_search
           id="tb-q"
           name="q"
           value="arusha"
           label="Search"
           on_clear="clear_q"
           clear_label="Empty"
         />
       </.toolbar>
       """},
      {"more count",
       ~H"""
       <.toolbar for={Phoenix.Component.to_form(%{}, as: :f)} id="tbm" more_count={2}>
         <.toolbar_search name="q" label="Search" />
         <:more>
           <.input id="tb-tag" name="tag" />
         </:more>
       </.toolbar>
       """}
    ]
  end
end
