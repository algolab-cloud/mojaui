defmodule Parity.Cases.Button do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def cases do
    looks =
      for variant <- ~w(default destructive outline secondary ghost link),
          size <- ~w(default xs sm lg) do
        assigns = %{variant: variant, size: size}
        {"#{variant} #{size}", ~H|<.button variant={@variant} size={@size}>Save</.button>|}
      end

    squares =
      for size <- ~w(icon icon-xs icon-sm icon-lg) do
        assigns = %{size: size}
        {size, ~H|<.button size={@size} label="Close"><.icon name="x" /></.button>|}
      end

    states =
      for state <- ~w(idle loading success error) do
        assigns = %{state: state}
        {"state #{state}", ~H|<.button state={@state}>Save</.button>|}
      end

    assigns = %{}

    looks ++
      squares ++
      states ++
      [
        {"loading", ~H|<.button loading>Save</.button>|},
        {"disabled submit", ~H|<.button type="submit" disabled>Save</.button>|},
        {"link to", ~H|<.button href="/payments" hover="nudge">View</.button>|},
        {"link disabled", ~H|<.button href="/payments" disabled>View</.button>|},
        {"class wins", ~H|<.button class="h-12 w-(--anchor-width) px-1 bg-muted">Save</.button>|}
      ]
  end
end
