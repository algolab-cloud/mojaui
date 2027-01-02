defmodule Parity.Cases.Bubble do
  use Parity.Cases
  import MojaUI.Components.Bubble

  def cases do
    variants =
      for variant <- ~w(default secondary muted tinted outline ghost destructive) do
        assigns = %{variant: variant}

        {"variant #{variant}", ~H|<.bubble variant={@variant}>
  <.bubble_content>Hi</.bubble_content>
</.bubble>|}
      end

    reactions =
      for side <- ~w(top bottom), align <- ~w(start end) do
        assigns = %{side: side, align: align}

        {"reactions #{side} #{align}",
         ~H"""
         <.bubble id="b1">
           <.bubble_content>Hi</.bubble_content>
           <.bubble_reactions side={@side} align={@align}>👍</.bubble_reactions>
         </.bubble>
         """}
      end

    assigns = %{}

    variants ++
      reactions ++
      [
        {"button", ~H|<.bubble>
  <.bubble_content type="button" class="font-medium">Reply</.bubble_content>
</.bubble>|},
        {"link", ~H|<.bubble>
  <.bubble_content href="/docs">Open</.bubble_content>
</.bubble>|},
        {"group",
         ~H"""
         <.bubble_group id="g1" class="gap-3">
           <.bubble align="end">
             <.bubble_content>One</.bubble_content>
           </.bubble>
         </.bubble_group>
         """}
      ]
  end
end
