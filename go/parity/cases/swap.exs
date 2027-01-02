defmodule Parity.Cases.Swap do
  use Parity.Cases
  import MojaUI.Components.Swap

  def cases do
    effects =
      for effect <- ~w(fade scale slide), align <- ~w(start center end) do
        assigns = %{effect: effect, align: align}

        {"#{effect} #{align}",
         ~H"""
         <.swap value="b" effect={@effect} align={@align}>
           <:item value="a">First</:item>
           <:item value="b" class="font-bold">Second</:item>
           <:item value="c">Third</:item>
         </.swap>
         """}
      end

    effects
  end
end
