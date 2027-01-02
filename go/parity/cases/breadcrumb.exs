defmodule Parity.Cases.Breadcrumb do
  use Parity.Cases
  import MojaUI.Components.Breadcrumb

  def cases do
    assigns = %{}

    [
      {"patch and ellipsis",
       ~H"""
       <.breadcrumb label="Path" class="mb-2">
         <.breadcrumb_list>
           <.breadcrumb_item><.breadcrumb_link patch="/home">Home</.breadcrumb_link></.breadcrumb_item>
           <.breadcrumb_separator variant="dot" />
           <.breadcrumb_item><.breadcrumb_ellipsis /></.breadcrumb_item>
           <.breadcrumb_separator variant="arrow" />
           <.breadcrumb_item>
             <.breadcrumb_page>Current</.breadcrumb_page>
           </.breadcrumb_item>
         </.breadcrumb_list>
       </.breadcrumb>
       """},
      {"trail custom",
       ~H"""
       <.breadcrumb_trail
         id="tr"
         max={2}
         expand_label="All levels"
         items={[
           %{label: "One", href: "#1"},
           %{label: "Two", patch: "/2"},
           %{label: "Three"}
         ]}
       />
       """}
    ]
  end
end
