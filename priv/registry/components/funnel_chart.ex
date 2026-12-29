defmodule MojaUI.Components.FunnelChart do
  @moduledoc """
  A funnel of stages, each tapering to the next, drawn on the server in SVG.

  Markup only, no JavaScript. Each stage is a segment that tapers from its own
  share of the first stage to the next stage's, drawn as `layers` nested shapes,
  faint and wide outside, solid inside. Segments sit side by side with a thin
  divider between them, and every stage shows its value, its share of the first
  stage and its name.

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

  ## Narrow boxes

  A number is never cut. The server works out how wide the stages must be for
  their longest value and name, and a container query compares that with the box:
  where the stages are too narrow, on a phone for example, the texts leave the
  drawing and stand in a list under it. The list adds to the height, so `class`
  sets the height of the drawing alone.

  ## Screen readers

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

  attr :animate, :boolean,
    default: false,
    doc: "The funnel is drawn from its first stage when it first shows."

  attr :class, :any, default: nil, doc: "Classes for the drawing, such as its height."
  attr :rest, :global

  def funnel_chart(assigns) do
    segments = segments(assigns.stages, assigns.layers)

    assigns =
      assigns
      |> assign(:segments, segments)
      |> assign(:fits, segments |> needed_width(assigns.gap) |> fits())
      |> assign(:colored?, Enum.any?(segments, & &1.color))

    ~H"""
    <div
      :if={@segments != []}
      id={@id}
      data-slot="funnel-chart"
      class="@container/funnel w-full"
      {@rest}
    >
      <div
        data-slot="funnel-chart-drawing"
        class={
          cn([
            "relative w-full select-none overflow-visible h-48 sm:h-60",
            "[--foot:0px] [--inside:none]",
            elem(@fits, 0),
            @class
          ])
        }
      >
        <div
          role="img"
          aria-label={@label || dgettext("moja_ui", "Funnel chart")}
          class={[
            "absolute inset-0 flex overflow-visible",
            @animate &&
              "animate-reveal rtl:[--reveal-end:-5%] rtl:[--reveal-start:100%]"
          ]}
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
                "absolute inset-x-0 top-0 h-[calc(100%-var(--foot))] w-full overflow-visible",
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
              data-slot="funnel-chart-value"
              class="absolute inset-x-0 top-0 bottom-(--foot) [display:var(--inside)] items-center justify-center px-1 text-center"
              aria-hidden="true"
            >
              <span class="flex flex-col rounded-md border border-border bg-background px-2 py-1 tabular-nums text-foreground shadow-xs">
                <span class="whitespace-nowrap text-sm font-semibold">{segment.display_value}</span>
                <span class="text-[11px] font-medium text-muted-foreground">{segment.share}</span>
              </span>
            </div>
            <div
              class="absolute inset-x-0 bottom-0 h-8 [display:var(--inside)] justify-center px-1 text-center text-xs font-medium text-muted-foreground"
              aria-hidden="true"
            >
              <span class="line-clamp-2 min-w-0 wrap-anywhere">{segment.label}</span>
            </div>
          </div>
        </div>
      </div>
      <ul
        data-slot="funnel-chart-list"
        class={["mt-3 flex flex-col divide-y divide-border text-sm", elem(@fits, 1)]}
        aria-hidden="true"
      >
        <li :for={segment <- @segments} class="flex items-baseline gap-2 py-1.5">
          <span
            :if={@colored?}
            class={["size-2 shrink-0 rounded-xs bg-current", color(segment.color)]}
          ></span>
          <span class="min-w-0 flex-1 wrap-anywhere text-muted-foreground">{segment.label}</span>
          <span class="font-semibold tabular-nums whitespace-nowrap">{segment.display_value}</span>
          <span class="w-11 shrink-0 text-end text-xs tabular-nums whitespace-nowrap text-muted-foreground">
            {segment.share}
          </span>
        </li>
      </ul>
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

  # The width at which the texts fit inside the drawing, in pixels. The digits
  # of a value are about 8.5 px wide and the letters of a name 6.8 px; a name may
  # take two lines, and its longest word one.
  defp needed_width(segments, gap) do
    widest =
      segments
      |> Enum.flat_map(fn segment ->
        word =
          segment.label |> String.split() |> Enum.map(&String.length/1) |> Enum.max(fn -> 0 end)

        [
          String.length(to_string(segment.display_value)) * 8.5 + 26,
          max(word, String.length(segment.label) * 0.6) * 6.8 + 8
        ]
      end)
      |> Enum.max(fn -> 0 end)

    length(segments) * (widest + gap)
  end

  # The first container size that is wide enough: the classes that put the texts
  # inside the drawing from there on, and the class that takes the list away.
  # Literal class names, so Tailwind's scanner sees each one.
  defp fits(width) when width <= 256,
    do: {"@3xs/funnel:[--foot:2rem] @3xs/funnel:[--inside:flex]", "@3xs/funnel:hidden"}

  defp fits(width) when width <= 288,
    do: {"@2xs/funnel:[--foot:2rem] @2xs/funnel:[--inside:flex]", "@2xs/funnel:hidden"}

  defp fits(width) when width <= 320,
    do: {"@xs/funnel:[--foot:2rem] @xs/funnel:[--inside:flex]", "@xs/funnel:hidden"}

  defp fits(width) when width <= 384,
    do: {"@sm/funnel:[--foot:2rem] @sm/funnel:[--inside:flex]", "@sm/funnel:hidden"}

  defp fits(width) when width <= 448,
    do: {"@md/funnel:[--foot:2rem] @md/funnel:[--inside:flex]", "@md/funnel:hidden"}

  defp fits(width) when width <= 512,
    do: {"@lg/funnel:[--foot:2rem] @lg/funnel:[--inside:flex]", "@lg/funnel:hidden"}

  defp fits(width) when width <= 576,
    do: {"@xl/funnel:[--foot:2rem] @xl/funnel:[--inside:flex]", "@xl/funnel:hidden"}

  defp fits(width) when width <= 672,
    do: {"@2xl/funnel:[--foot:2rem] @2xl/funnel:[--inside:flex]", "@2xl/funnel:hidden"}

  defp fits(width) when width <= 768,
    do: {"@3xl/funnel:[--foot:2rem] @3xl/funnel:[--inside:flex]", "@3xl/funnel:hidden"}

  defp fits(width) when width <= 896,
    do: {"@4xl/funnel:[--foot:2rem] @4xl/funnel:[--inside:flex]", "@4xl/funnel:hidden"}

  defp fits(width) when width <= 1024,
    do: {"@5xl/funnel:[--foot:2rem] @5xl/funnel:[--inside:flex]", "@5xl/funnel:hidden"}

  defp fits(width) when width <= 1152,
    do: {"@6xl/funnel:[--foot:2rem] @6xl/funnel:[--inside:flex]", "@6xl/funnel:hidden"}

  defp fits(width) when width <= 1280,
    do: {"@7xl/funnel:[--foot:2rem] @7xl/funnel:[--inside:flex]", "@7xl/funnel:hidden"}

  defp fits(_wider), do: {nil, nil}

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
