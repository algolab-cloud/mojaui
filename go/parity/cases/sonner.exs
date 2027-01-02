defmodule Parity.Cases.Sonner do
  use Parity.Cases
  import MojaUI.Components.Sonner

  def cases do
    assigns = %{flash: %{"error" => "No <b>", "info" => "Yes", "other" => "x", "success" => ""}}

    for position <- ~w(top-start top-center top-end bottom-start bottom-center bottom-end) do
      assigns = %{position: position}
      {"position #{position}", ~H|<.toaster id="t" position={@position} />|}
    end ++
      [
        {"plain", ~H|<.toaster id="t" />|},
        {"flash", ~H|<.toaster id="t" flash={@flash} />|},
        {"own",
         ~H|<.toaster id="t" duration={900} visible={5} label="News" class="w-80" data-x="1" />|}
      ]
  end
end
