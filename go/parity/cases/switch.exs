defmodule Parity.Cases.Switch do
  use Parity.Cases
  import MojaUI.Components.Switch

  def cases do
    sizes =
      for size <- ~w(default sm lg),
          checked <- [false, true] do
        assigns = %{size: size, checked: checked}
        state = if checked, do: "on", else: "off"

        {"#{size} #{state}", ~H|<.switch id="sw" name="sw" size={@size} checked={@checked} />|}
      end

    assigns = %{}

    sizes ++
      [
        {"icons lg",
         ~H|<.switch id="sw" name="sw" size="lg" on_icon="check" off_icon="x" checked />|},
        {"no hidden input", ~H|<.switch id="sw" name="sw" hidden_input={false} />|},
        {"value true turns on", ~H|<.switch id="sw" name="sw" value="true" />|},
        {"disabled with hidden", ~H|<.switch id="sw" name="sw" disabled />|}
      ]
  end
end
