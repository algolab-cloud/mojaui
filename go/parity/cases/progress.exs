defmodule Parity.Cases.Progress do
  use Parity.Cases
  import MojaUI.Components.Progress

  def cases do
    looks =
      for size <- ~w(sm default lg),
          tone <- ~w(primary neutral success destructive) do
        assigns = %{size: size, tone: tone}

        {"#{size} #{tone}",
         ~H|<.progress value={45} size={@size} tone={@tone} label="Progress" />|}
      end

    assigns = %{}

    looks ++
      [
        {"indeterminate", ~H|<.progress value={nil} label="Loading" animate />|},
        {"complete animated",
         ~H|<.progress value={100} label="Done" animate class="max-w-xs" id="p1" />|},
        {"clamped below", ~H|<.progress value={-5} label="Low" />|},
        {"clamped above", ~H|<.progress value={150} max={100} label="High" />|},
        {"custom max fractional", ~H|<.progress value={1} max={3} label="Third" />|}
      ]
  end
end
