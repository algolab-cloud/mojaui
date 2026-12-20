defmodule MojaUI.Components.Meter do
  @moduledoc """
  A gauge for a value inside a known range: a round track with a fill.

  Class A: markup only, no JavaScript. It is `role="meter"` with
  `aria-valuemin`, `aria-valuemax` and `aria-valuenow`. Unlike `progress`, a
  meter shows a level (lines in use, storage used), not the progress of a task.

      <.meter value={10} max={16} label="Channels in use" show_text />
      <.meter value={3} max={3} tone="primary" label="Seats" />

  `label` is required: a meter has no text of its own, so it becomes the
  `aria-label`. Rendering without it raises an `ArgumentError`.

  The fill turns warm from 80% of the limit (`data-state="warn"`) and
  `destructive` at 100% (`data-state="bad"`), whatever its resting `tone`.
  The state is also on the element, and `show_text` writes the numbers beside
  the track, so colour is never the only signal. The track and fill are
  `rounded-full`, the numbers are in tabular figures, and the fill starts at the
  start edge, so it fills from the right in `dir="rtl"`.

  ## Keyboard

  Pattern: Meter

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "meter"

  attr :id, :string, default: nil
  attr :value, :any, required: true, doc: "A number from 0 to `max`."
  attr :max, :any, required: true, doc: "The limit. Above 0."

  attr :tone, :string,
    default: "neutral",
    values: ~w(neutral primary),
    doc: "The fill colour while the level is below 80%."

  attr :label, :string,
    default: nil,
    doc: "The accessible name (`aria-label`). Required: a meter has no text of its own."

  attr :show_text, :boolean, default: false, doc: "Write `value / max` beside the track."
  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the root: `aria-valuetext`, `aria-describedby`."

  def meter(assigns) do
    require_label!(assigns)
    max = number!(assigns.max, :max)
    value = assigns.value |> number!(:value) |> max(0) |> min(max)
    pct = Float.round(value / max * 100, 1)

    assigns =
      assign(assigns,
        value_text: format(value),
        max_text: format(max),
        pct: pct,
        state: state(pct)
      )

    ~H"""
    <div
      id={@id}
      data-slot="meter"
      data-state={@state}
      class={cn(["flex items-center gap-3", @class])}
      {@rest}
    >
      <div
        role="meter"
        aria-label={@label}
        aria-valuemin="0"
        aria-valuemax={@max_text}
        aria-valuenow={@value_text}
        class="relative h-2 min-w-0 flex-1 overflow-hidden rounded-full bg-muted"
      >
        <div
          data-slot="meter-fill"
          class={
            cn([
              "absolute inset-y-0 start-0 rounded-full transition-all motion-reduce:transition-none",
              fill(@state, @tone)
            ])
          }
          style={"width: #{format(@pct)}%"}
        />
      </div>
      <span :if={@show_text} class="shrink-0 text-sm tabular-nums text-muted-foreground">
        <span class="text-foreground">{@value_text}</span> / {@max_text}
      </span>
    </div>
    """
  end

  defp require_label!(%{label: label}) when label in [nil, ""] do
    raise ArgumentError,
          "<.meter> has no visible text, so it needs a `label` (its accessible name). " <>
            "Add label={dgettext(\"moja_ui\", \"…\")}."
  end

  defp require_label!(_assigns), do: :ok

  defp number!(value, :max) when is_number(value) and value > 0, do: value
  defp number!(value, :value) when is_number(value), do: value

  defp number!(value, name) do
    raise ArgumentError,
          "<.meter #{name}=#{inspect(value)}> must be a number" <>
            if(name == :max, do: " above 0", else: "") <> "."
  end

  defp state(pct) when pct >= 100, do: "bad"
  defp state(pct) when pct >= 80, do: "warn"
  defp state(_pct), do: "ok"

  # A filled status uses destructive or the tone; `warning` is for text and
  # dots only, so the warm state is a lighter destructive.
  defp fill("bad", _tone), do: "bg-destructive"
  defp fill("warn", _tone), do: "bg-destructive/60"
  defp fill(_ok, "primary"), do: "bg-primary"
  defp fill(_ok, _neutral), do: "bg-chart-2"

  defp format(number) when is_integer(number), do: Integer.to_string(number)

  defp format(number) when is_float(number) do
    if number == Float.round(number, 0),
      do: number |> trunc() |> Integer.to_string(),
      else: Float.to_string(number)
  end
end
