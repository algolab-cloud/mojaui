defmodule Parity.Cases.Badge do
  use Parity.Cases
  import MojaUI.Components.Badge

  def cases do
    variants =
      for variant <-
            ~w(default secondary destructive outline ghost link success warning info destructive-soft) do
        assigns = %{variant: variant}
        {"variant #{variant}", ~H|<.badge variant={@variant}>Tag</.badge>|}
      end

    dots =
      for variant <- ~w(default success warning info destructive-soft),
          dot <- ~w(still pulse) do
        assigns = %{variant: variant, dot: dot}
        {"dot #{variant} #{dot}", ~H|<.badge variant={@variant} dot={@dot}>Live</.badge>|}
      end

    assigns = %{}

    variants ++
      dots ++
      [
        {"link hover",
         ~H|<.badge href="/items" variant="outline" hover="grow" class="ms-2" id="b1">Go</.badge>|},
        {"patch link", ~H|<.badge patch="/items?page=2" variant="secondary">Next</.badge>|}
      ]
  end
end
