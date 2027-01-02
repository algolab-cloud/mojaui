defmodule Parity.Cases.Stat do
  use Parity.Cases
  import MojaUI.Components.Stat

  def cases do
    assigns = %{}

    [
      {"tones and values",
       ~H"""
       <.stat_band cols={5}>
         <.stat label="None" value={nil} tone="muted" hover="grow" />
         <.stat
           label="Grouped"
           value={1_234_567}
           of="2M"
           of_label="out of"
           delta="4%"
           delta_dir="up"
           delta_label="Up four percent"
         >
           <:action><a href="#details">See all</a></:action>
         </.stat>
         <.stat label="Negative" value={-4200} tone="alert" />
       </.stat_band>
       """},
      {"cols and framed",
       ~H"""
       <.stat_band id="b" cols={6} framed class="mt-2">
         <.stat label="One" value="1" tone="accent" note="Today" />
       </.stat_band>
       """},
      {"sparkline gaps",
       ~H|<.sparkline points={[1, 4, nil, 3, nil, 5]} width={100} height={24} />|},
      {"sparkline flat", ~H|<.sparkline points={[5, 5, 5]} area={false} label="Flat" />|}
    ]
  end
end
