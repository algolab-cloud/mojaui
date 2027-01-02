defmodule Parity.Cases.Card do
  use Parity.Cases
  import MojaUI.Components.Card

  def cases do
    looks =
      for variant <- ~w(default outline muted frame), size <- ~w(default sm) do
        assigns = %{variant: variant, size: size}
        {"#{variant} #{size}", ~H|<.card variant={@variant} size={@size}>Body</.card>|}
      end

    tones =
      for tone <- ~w(primary success destructive) do
        assigns = %{tone: tone}
        {"tone #{tone}", ~H|<.card tone={@tone}>Body</.card>|}
      end

    assigns = %{}

    looks ++
      tones ++
      [
        {"hover", ~H|<.card hover="lift" animate>Body</.card>|},
        {"light", ~H|<.card id="lit" hover="light" size="sm">Body</.card>|},
        {"interactive",
         ~H"""
         <.card interactive class="w-96 p-2">
           <.card_header class="border-b">
             <.card_title href="/orders/1042">Order</.card_title>
             <.card_description>Two items</.card_description>
             <.card_action>x</.card_action>
           </.card_header>
           <.card_content class="p-0">Body</.card_content>
           <.card_footer class="gap-2 border-t">Foot</.card_footer>
         </.card>
         """}
      ]
  end
end
