defmodule Parity.Cases.Slider do
  use Parity.Cases
  import MojaUI.Components.{Field, Slider}

  def cases do
    tones =
      for tone <- ~w(primary neutral success destructive) do
        assigns = %{tone: tone}
        {"tone #{tone}", ~H|<.slider id="s" name="s" value={40} tone={@tone} aria-label="S" />|}
      end

    sizes =
      for size <- ~w(sm default lg) do
        assigns = %{size: size}

        {"size #{size}",
         ~H|<.slider id="s" name="s" value={40} size={@size} bubble="active" aria-label="S" />|}
      end

    assigns = %{}

    tones ++
      sizes ++
      [
        {"plain", ~H|<.slider id="s" name="s" value={50} aria-label="S" />|},
        {"plain empty value", ~H|<.slider id="s" name="s" aria-label="S" />|},
        {"plain disabled",
         ~H|<.slider id="s" name="s" value={20} disabled class="max-w-xs" aria-label="S" />|},
        {"vertical marks bubble", ~H|<.slider
  id="s"
  name="s"
  value={50}
  orientation="vertical"
  marks={[{0, "0"}, {100, "100"}]}
  bubble="always"
  suffix="%"
  aria-label="S"
/>|},
        {"two handles unsorted",
         ~H|<.slider id="s" name="s" value={[80, 20]} min_distance={10} aria-label="S" />|},
        {"three handles default labels",
         ~H|<.slider id="s" name="s" value={[10, 50, 90]} aria-label="S" />|},
        {"with an error",
         ~H"""
         <.field :let={c} id="s" name="s" label="Range" value={[20, 60]} errors={["Bad"]}>
           <.slider {c} />
         </.field>
         """}
      ]
  end
end
