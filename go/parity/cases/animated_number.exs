defmodule Parity.Cases.AnimatedNumber do
  use Parity.Cases
  import MojaUI.Components.AnimatedNumber

  def cases do
    assigns = %{}

    [
      {"integer", ~H|<.animated_number id="n1" value={12_345} />|},
      {"negative", ~H|<.animated_number id="n2" value={-42} />|},
      {"text", ~H|<.animated_number id="n3" value="98.4%" class="text-lg" />|},
      {"nil", ~H|<.animated_number id="n4" value={nil} />|}
    ]
  end
end
