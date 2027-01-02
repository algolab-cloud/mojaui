defmodule Parity.Cases.Skeleton do
  use Parity.Cases
  import MojaUI.Components.Skeleton

  def cases do
    animations =
      for animation <- ~w(pulse wave none) do
        assigns = %{animation: animation}
        {"animation #{animation}", ~H|<.skeleton animation={@animation} class="h-4 w-32" />|}
      end

    assigns = %{}

    animations ++
      [
        {"circle", ~H|<.skeleton class="size-12 rounded-full" aria-hidden="true" />|},
        {"default", ~H|<.skeleton />|}
      ]
  end
end
