defmodule Parity.Cases.Meter do
  use Parity.Cases
  import MojaUI.Components.Meter

  def cases do
    looks =
      for size <- ~w(sm default lg),
          tone <- ~w(neutral primary) do
        assigns = %{size: size, tone: tone}

        {"#{size} #{tone}",
         ~H|<.meter value={5} max={10} size={@size} tone={@tone} label="Usage" />|}
      end

    assigns = %{}

    looks ++
      [
        {"warn state", ~H|<.meter value={8} max={10} tone="primary" label="Warn" show_text />|},
        {"bad state over max", ~H|<.meter
  id="m1"
  value={1250}
  max={1000}
  label="Over"
  show_text
  animate
  class="max-w-xs"
  data-m="1"
/>|},
        {"negative and valuetext",
         ~H|<.meter value={-2.5} max={10} label="Low" valuetext="Empty" show_text />|},
        {"large grouped", ~H|<.meter value={12345.67} max={20000} label="Bytes" show_text />|}
      ]
  end
end
