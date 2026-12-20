defmodule MojaUI.Components.FunnelChart do
  @moduledoc """
  A funnel of stages, each tapering to the next, drawn on the server in SVG.

  Class A: markup only, no JavaScript. Each stage is a segment that tapers from
  its own share of the first stage to the next stage's, drawn as `layers` nested
  shapes, faint and wide outside, solid inside. Segments sit side by side with a
  thin divider between them, and every stage shows its value, its share of the
  first stage and its name.

      <.funnel_chart
        id="collection-funnel"
        label="From bills issued to paid"
        stages={[
          %{label: "Issued", value: 120},
          %{label: "Opened", value: 96},
          %{label: "Paid", value: 90, color: "chart-3"}
        ]}
      />

  A stage is a map with `:label` and `:value`, and optionally `:display_value`
  (the value as text) and `:color` (`"chart-1"` to `"chart-5"`). The funnel
  is read as a share of its first stage, so a first stage of zero or an empty
  list draws nothing: show an empty state instead. A later stage that is `nil`
  shows a dash. A stage larger than the first keeps its true share and is drawn
  at full height.

  The drawing is a single image to a screen reader (`label`, which falls back
  to "Funnel chart"), and a visually hidden table lists each stage with its
  value and share, so nothing depends on the shape. The shapes are stretched to
  the box with `preserveAspectRatio="none"`; give it a height with `class`.

  ## Keyboard

  Pattern: none

  No keys of its own. Nothing here is focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "funnel_chart"

  # The funnel fills 88% of the box height at full width, and the curves pull
  # their control points to 55% of the segment width.
  @view 100
  @centre 50.0
  @half_height 44
  @curve 55.0

  attr :id, :string, required: true

  attr :stages, :list,
    required: true,
    doc: "Maps of `:label` and `:value`, and optionally `:display_value` and `:color`."

  attr :layers, :integer, default: 3, doc: "How many nested shapes make one stage."
  attr :gap, :integer, default: 4, doc: "Pixels between stages."
  attr :label, :string, default: nil, doc: "The chart's name. Defaults to \"Funnel chart\"."
  attr :class, :any, default: nil
  attr :rest, :global

  def funnel_chart(assigns) do
    assigns = assign(assigns, :segments, segments(assigns.stages, assigns.layers))

    ~H"""
    <div
      :if={@segments != []}
      id={@id}
      data-slot="funnel-chart"
      class={cn(["relative w-full select-none overflow-visible h-48 sm:h-60", @class])}
      {@rest}
    >
      <div
        role="img"
        aria-label={@label || dgettext("moja_ui", "Funnel chart")}
        class="absolute inset-0 flex overflow-visible"
        style={"gap: #{@gap}px"}
      >
        <div
          :for={segment <- @segments}
          data-funnel-stage={segment.index}
          class={[
            "relative min-w-0 flex-1 overflow-visible",
            rem(segment.index, 2) == 0 && "bg-muted/40"
          ]}
        >
          <svg
            class={[
              "absolute inset-x-0 top-0 bottom-8 h-[calc(100%-2rem)] w-full overflow-visible",
              color(segment.color)
            ]}
            viewBox="0 0 100 100"
            preserveAspectRatio="none"
            aria-hidden="true"
          >
            <path
              :for={ring <- segment.rings}
              d={ring.d}
              fill="currentColor"
              fill-opacity={ring.opacity}
            />
          </svg>
          <span
            :if={segment.index < length(@segments) - 1}
            class="absolute inset-y-0 w-px bg-border"
            style={"inset-inline-end: -#{@gap / 2 + 0.5}px"}
            aria-hidden="true"
          ></span>
          <div
            class="absolute inset-x-0 top-0 bottom-8 flex items-center justify-center px-1 text-center"
            aria-hidden="true"
          >
            <span class="flex max-w-full flex-col rounded-md border border-border bg-background px-2 py-1 tabular-nums text-foreground shadow-xs">
              <span class="truncate text-sm font-semibold">{segment.display_value}</span>
              <span class="text-[11px] font-medium text-muted-foreground">{segment.share}</span>
            </span>
          </div>
          <span
            class="absolute inset-x-0 bottom-0 line-clamp-2 h-8 px-1 text-center wrap-anywhere text-xs font-medium text-muted-foreground"
            aria-hidden="true"
          >
            {segment.label}
          </span>
        </div>
      </div>
      <div class="sr-only" data-slot="funnel-chart-table">
        <table>
          <caption>{@label || dgettext("moja_ui", "Funnel chart")}</caption>
          <thead>
            <tr>
              <th scope="col">{dgettext("moja_ui", "Stage")}</th>
              <th scope="col">{dgettext("moja_ui", "Value")}</th>
              <th scope="col">{dgettext("moja_ui", "Share of the first stage")}</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={segment <- @segments}>
              <th scope="row">{segment.label}</th>
              <td>{segment.display_value}</td>
              <td>{segment.share}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
    """
  end

  # Literal class names, so Tailwind's scanner sees each one.
  defp color("chart-2"), do: "text-chart-2"
  defp color("chart-3"), do: "text-chart-3"
  defp color("chart-4"), do: "text-chart-4"
  defp color("chart-5"), do: "text-chart-5"
  defp color(_default), do: "text-chart-1"

  defp segments([], _layers), do: []
  defp segments([%{value: max} | _], _layers) when not is_number(max) or max <= 0, do: []

  defp segments([%{value: max} | _] = stages, layers) do
    norms = Enum.map(stages, &norm(&1.value, max))
    last = length(stages) - 1

    stages
    |> Enum.with_index()
    |> Enum.map(fn {stage, index} ->
      norm_start = Enum.at(norms, index)
      norm_end = Enum.at(norms, min(index + 1, last))

      %{
        index: index,
        label: stage.label,
        color: Map.get(stage, :color),
        display_value: Map.get(stage, :display_value) || format(stage.value),
        share: share(stage.value, max),
        rings: rings(norm_start, norm_end, layers)
      }
    end)
  end

  # A stage is drawn between nothing and the full height.
  defp norm(value, max) when is_number(value), do: (value / max) |> max(0.0) |> min(1.0)
  defp norm(_missing, _max), do: 0.0

  defp share(value, max) when is_number(value) do
    share = value / max * 100
    if share > 0 and share < 1, do: "<1%", else: "#{round(share)}%"
  end

  defp share(_missing, _max), do: "—"

  # Rings run outermost first: each step inward shrinks and gains opacity, so
  # the innermost ring reads as the solid body of the funnel.
  defp rings(norm_start, norm_end, layers) do
    for ring <- 0..(layers - 1) do
      %{
        d: segment_path(norm_start, norm_end, 1 - ring / layers * 0.35),
        opacity: Float.round(0.18 + ring / max(layers - 1, 1) * 0.65, 3)
      }
    end
  end

  defp segment_path(norm_start, norm_end, scale) do
    start_height = norm_start * @half_height * scale
    end_height = norm_end * @half_height * scale

    top_start = round2(@centre - start_height)
    top_end = round2(@centre - end_height)
    bottom_start = round2(@centre + start_height)
    bottom_end = round2(@centre + end_height)
    far = round2(@view - @curve)

    "M 0 #{top_start} C #{@curve} #{top_start}, #{far} #{top_end}, #{@view} #{top_end} " <>
      "L #{@view} #{bottom_end} C #{far} #{bottom_end}, #{@curve} #{bottom_start}, 0 #{bottom_start} Z"
  end

  defp round2(value), do: Float.round(value * 1.0, 2)

  defp format(nil), do: "—"
  defp format(n) when is_integer(n) and n < 0, do: "-" <> format(-n)
  defp format(n) when is_integer(n), do: n |> Integer.to_string() |> group()

  defp format(n) when is_float(n) do
    [whole | rest] =
      n |> abs() |> :erlang.float_to_binary([:compact, decimals: 1]) |> String.split(".")

    sign = if n < 0, do: "-", else: ""
    fraction = if rest in [[], ["0"]], do: "", else: "." <> hd(rest)
    sign <> group(whole) <> fraction
  end

  # Thousands are grouped with a comma, as in English and Kiswahili.
  defp group(digits), do: String.replace(digits, ~r/\B(?=(\d{3})+$)/, ",")
end
