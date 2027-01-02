defmodule Parity.Cases.Input do
  use Parity.Cases
  import MojaUI.Components.Input

  def cases do
    looks =
      for variant <- ~w(outline filled underline), size <- ~w(default sm lg) do
        assigns = %{variant: variant, size: size}

        {"#{variant} #{size}",
         ~H|<.input id="i" name="n" value="v" variant={@variant} size={@size} />|}
      end

    assigns = %{}

    looks ++
      [
        {"file", ~H|<.input id="f" name="f" type="file" value="x" />|},
        {"disabled", ~H|<.input id="f" name="f" disabled placeholder="Name" />|}
      ]
  end
end
