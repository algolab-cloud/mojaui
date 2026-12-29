defmodule MojaUI.Components.Meter do
  @moduledoc """
  A gauge for a value inside a known range: a round track with a fill.

  Markup only, no JavaScript. It is `role="meter"` with `aria-valuemin`,
  `aria-valuemax` and `aria-valuenow`. Unlike `progress`, a meter shows a level
  (lines in use, storage used), not the progress of a task.

      <.meter value={10} max={16} label="Channels in use" show_text />
      <.meter value={3} max={3} tone="primary" label="Seats" />

  `label` is required: a meter has no text of its own, so it becomes the
  `aria-label`. Rendering without it raises an `ArgumentError`. So does a `value`
  that is not a number: show an empty state when the level is unknown.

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
  attr :value, :any, required: true, doc: "A number, normally from 0 to `max`."
  attr :max, :any, required: true, doc: "The limit. Above 0."

  attr :tone, :string,
    default: "neutral",
    values: ~w(neutral primary),
    doc: "The fill colour while the level is below 80%."

  attr :label, :string,
    default: nil,
    doc: "The accessible name (`aria-label`). Required: a meter has no text of its own."

  attr :valuetext, :string,
    default: nil,
    doc:
      "The level in words for a screen reader (`aria-valuetext`), such as \"80%\". Defaults to `value / max`."

  attr :show_text, :boolean, default: false, doc: "Write `value / max` beside the track."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The height: `sm` is 4 px, `default` 8 px and `lg` 12 px."

  attr :animate, :boolean,
    default: false,
    doc: "The bar fills from nothing when it first shows. A later change always moves."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the root element."

  def meter(assigns) do
    require_label!(assigns)
    max = number!(assigns.max, :max)
    value = number!(assigns.value, :value)
    # The bar stops at the ends of the track; the numbers stay true.
    level = value |> max(0) |> min(max)

    assigns =
      assign(assigns,
        level: level,
        value_text: format(value),
        max_text: format(max),
        pct: Float.round(level / max * 100, 1),
        state: state(level / max)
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
        aria-valuemax={@max}
        aria-valuenow={@level}
        aria-valuetext={@valuetext || "#{@value_text} / #{@max_text}"}
        class={["relative min-w-0 flex-1 overflow-hidden rounded-full bg-muted", height(@size)]}
      >
        <div
          data-slot="meter-fill"
          class={
            cn([
              "absolute inset-y-0 start-0 rounded-full transition-[width,background-color] duration-(--motion-slow) ease-enter",
              @animate && "animate-fill",
              fill(@state, @tone)
            ])
          }
          style={"width: #{@pct}%"}
        />
      </div>
      <span :if={@show_text} class="shrink-0 text-sm tabular-nums text-muted-foreground">
        <span class="text-foreground">{@value_text}</span> / {@max_text}
      </span>
    </div>
    """
  end

  defp height("sm"), do: "h-1"
  defp height("default"), do: "h-2"
  defp height("lg"), do: "h-3"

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

  defp state(ratio) when ratio >= 1, do: "bad"
  defp state(ratio) when ratio >= 0.8, do: "warn"
  defp state(_ratio), do: "ok"

  # A filled status uses destructive or the tone; `warning` is for text and
  # dots only, so the warm state is a lighter destructive.
  defp fill("bad", _tone), do: "bg-destructive"
  defp fill("warn", _tone), do: "bg-destructive/60"
  defp fill(_ok, "primary"), do: "bg-primary"
  defp fill(_ok, _neutral), do: "bg-muted-foreground"

  defp format(n) when is_integer(n) and n < 0, do: "-" <> format(-n)
  defp format(n) when is_integer(n), do: n |> Integer.to_string() |> group()

  defp format(n) when is_float(n) do
    [whole | rest] =
      n |> abs() |> :erlang.float_to_binary([:compact, decimals: 2]) |> String.split(".")

    sign = if n < 0, do: "-", else: ""
    fraction = if rest in [[], ["0"]], do: "", else: "." <> hd(rest)
    sign <> group(whole) <> fraction
  end

  # Thousands are grouped with a comma, as in English and Kiswahili.
  defp group(digits), do: String.replace(digits, ~r/\B(?=(\d{3})+$)/, ",")
end
