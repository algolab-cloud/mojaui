defmodule Parity.Cases.Toggle do
  use Parity.Cases
  import MojaUI.Components.Toggle

  def cases do
    looks =
      for variant <- ~w(default outline),
          size <- ~w(default sm lg),
          pressed <- [false, true] do
        assigns = %{variant: variant, size: size, pressed: pressed}
        state = if pressed, do: "on", else: "off"

        {"#{variant} #{size} #{state}",
         ~H|<.toggle id="t" variant={@variant} size={@size} pressed={@pressed}>Bold</.toggle>|}
      end

    assigns = %{}

    looks ++
      [
        {"server owned on",
         ~H|<.toggle id="t" value="bold" pressed on_change="pick" class="px-4">Bold</.toggle>|},
        {"server owned off",
         ~H|<.toggle id="t" value="bold" on_change="pick" disabled>Bold</.toggle>|}
      ]
  end
end
