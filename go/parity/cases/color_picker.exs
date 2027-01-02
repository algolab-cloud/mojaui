defmodule Parity.Cases.ColorPicker do
  use Parity.Cases
  import MojaUI.Components.ColorPicker

  def cases do
    assigns = %{}

    [
      {"empty popover", ~H|<.color_picker id="cp" name="c" />|},
      {"value swatch", ~H|<.color_picker
  id="cp"
  name="c"
  value="#2f7fb8"
  trigger="swatch"
  side="top"
  align="end"
  label="Accent"
  on_change="pick"
/>|},
      {"inline alpha contrast", ~H|<.color_picker
  id="cp"
  name="c"
  value="rgb(47 127 184 / 90%)"
  variant="inline"
  size="lg"
  format="rgb"
  alpha
  contrast="#ffffff"
  label="Text"
/>|},
      {"swatches only", ~H|<.color_picker
  id="cp"
  value="oklch(0.62 0.13 150)"
  variant="inline"
  size="sm"
  parts={[]}
  swatches={["#dc4c3e", {"Leaf", "oklch(0.62 0.13 150)"}]}
  class="w-auto"
  label="Label"
/>|},
      {"disabled invalid", ~H|<.color_picker
  id="cp"
  name="c"
  value="hsl(210 60% 45%)"
  formats={~w(hex hsl)}
  disabled
  placeholder="Pick"
  aria-invalid="true"
  aria-describedby="cp-desc"
/>|}
    ]
  end
end
