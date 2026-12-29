defmodule MojaUI.Components.TimeChart do
  @moduledoc """
  A stacked-column chart over time, drawn on the server in HTML.

  Markup only, no JavaScript. Each entry of `data` is
  `%{label: "09", values: [3, 2, 1]}`, one value per entry of `series`. A series
  is `%{name: "Staff", color: "chart-1"}`; `color` is `"chart-1"` to
  `"chart-5"`, `"primary"`, `"success"` or `"destructive"`, and `hatch: true`
  draws it as diagonal stripes, so it stays apart from its neighbours without
  colour.

      <.time_chart
        id="calls-by-hour"
        title="Today's calls by hour"
        x_label="Hour"
        every={2}
        series={[%{name: "Staff", color: "chart-1"}, %{name: "AI", color: "chart-3"}]}
        data={[%{label: "08", values: [2, 1]}, %{label: "09", values: [3, 2]}]}
        cap={%{value: 16, label: "16 channels"}}
      />

  Open by default; `framed` draws a border. Columns are thin, only the top
  segment of a stack is rounded (4 px), and segments are separated by a 2 px gap
  of the surface colour. The y axis rounds the largest stack up to four equal
  steps. `cap` draws a dashed limit line with its label. A column shows its
  numbers in a native tooltip when hovered.

  `animate` lets the columns grow from the axis when the chart first shows; a later
  change of a value always moves. `values` says how the numbers are read:
  `title` (the browser's own tooltip), `hover`, a small panel over the column with a
  line for each series and the total, or `totals`, the total written on every
  column, for a chart with few of them. All three are for the eye: the table has the
  same numbers.

  `hover="dim"` lets the other columns step back while the pointer is on one.

  Values are amounts from zero up. `nil` is missing: nothing is drawn and the
  tooltip and the table show a dash. A value below zero cannot be stacked, so it
  is not drawn either, but its number is shown.

  `x_label` is required (it names the first column of the table below) and
  rendering without it raises an `ArgumentError`. The plot itself is
  `aria-hidden`: a visually hidden table carries the same numbers for screen
  readers, with `title` as its caption. Visible text comes from the caller
  (`title`, series names, `note`, `cap.label`), so the caller translates it.

  ## Keyboard

  Pattern: none

  No keys of its own. Nothing here is focusable.
  """
  use MojaUI.Component

  @moja_ui_name "time_chart"
  @hovers ~w(none dim)

  attr :id, :string, default: nil
  attr :title, :string, required: true, doc: "The heading, also the caption of the hidden table."

  attr :title_tag, :string,
    default: "h3",
    values: ~w(h2 h3 h4),
    doc: "The heading's level: one below the heading the chart stands under."

  attr :series, :list, required: true, doc: "`%{name, color, hatch?}` for each stacked series."
  attr :data, :list, required: true, doc: "`%{label, values}` for each column."

  attr :x_label, :string,
    default: nil,
    doc: "The first column heading of the hidden table. Required."

  attr :max, :any, default: nil, doc: "Raises the y axis to at least this value."
  attr :cap, :map, default: nil, doc: "`%{value, label}` for the dashed limit line."
  attr :every, :integer, default: 1, doc: "Show every n-th x label."
  attr :height, :integer, default: 170, doc: "The plot height in pixels."
  attr :note, :string, default: nil, doc: "Text beside the heading, such as the unit."
  attr :framed, :boolean, default: false, doc: "Draw a border around the chart."

  attr :values, :string,
    default: "title",
    values: ~w(title hover totals),
    doc: "How the numbers of a column show: a native tooltip, a panel on hover, or its total."

  attr :animate, :boolean,
    default: false,
    doc: "The columns grow when the chart first shows. A later change always moves."

  attr :hover, :string,
    default: "none",
    values: @hovers,
    doc: "`dim`: the other columns step back while the pointer is on one."

  attr :class, :any, default: nil
  attr :rest, :global

  def time_chart(assigns) do
    require_x_label!(assigns)
    totals = Enum.map(assigns.data, &column_total/1)
    cap = if assigns.cap, do: assigns.cap.value, else: 0
    top = Enum.max([assigns.max || 0, cap, 1 | totals])
    y_max = axis_max(top)

    assigns =
      assigns
      |> assign(:y_max, y_max)
      |> assign(:last, length(assigns.data) - 1)
      |> assign(:ticks, Enum.map(0..4, &(div(y_max, 4) * &1)))

    ~H"""
    <div
      id={@id}
      data-slot="time-chart"
      data-hover={hover(@hover)}
      class={
        cn([
          "relative min-w-0",
          @framed && "overflow-hidden rounded-xl border border-border p-4",
          @class
        ])
      }
      {@rest}
    >
      <div class="mb-3 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
        <div class="me-auto flex flex-wrap items-baseline gap-x-2">
          <.dynamic_tag tag_name={@title_tag} class="text-sm font-medium text-foreground">
            {@title}
          </.dynamic_tag>
          <span :if={@note} data-slot="time-chart-note">{@note}</span>
        </div>
        <span
          :for={s <- @series}
          data-slot="time-chart-legend"
          class="inline-flex items-center gap-1.5"
        >
          <i class="inline-block size-2 shrink-0 rounded-full" style={swatch_style(s)}></i>{s.name}
        </span>
      </div>

      <div
        aria-hidden="true"
        class="relative grid grid-cols-[auto_1fr] gap-x-2"
        style={"height: #{@height}px"}
      >
        <div class="-mt-[5px] flex flex-col-reverse justify-between pb-[13px] text-end text-[10px] leading-[10px] tabular-nums text-muted-foreground">
          <span :for={t <- @ticks}>{format(t)}</span>
        </div>
        <div
          class="relative flex items-end gap-[3px] pb-[18px]"
          style="background: linear-gradient(var(--border) 1px, transparent 1px) 0 0 / 100% 25% content-box"
        >
          <div
            :for={{col, i} <- Enum.with_index(@data)}
            data-slot="time-chart-col"
            title={@values != "hover" && column_title(col, @series)}
            class="group/col relative flex h-full min-w-0 flex-1 flex-col-reverse rounded-xs hover:bg-foreground/5"
          >
            <span
              :for={{seg, index, top?} <- segments(col, @series, @y_max)}
              data-slot="time-chart-segment"
              class={
                cn([
                  "block min-h-0 border-background transition-[height] duration-(--motion-slow) ease-enter",
                  index > 0 && "border-t-2",
                  top? && "rounded-t-xs",
                  @hover == "dim" && "transition-[height,opacity]",
                  # The height is written inline, so its start has to outrank it.
                  @animate && "starting:h-0!",
                  !seg.hatch && bg_class(seg.color)
                ])
              }
              style={segment_style(seg)}
            ></span>
            <span
              :if={@values == "totals" and column_total(col) > 0}
              data-slot="time-chart-total"
              class="pointer-events-none absolute start-1/2 -translate-x-1/2 pb-0.5 text-[10px] leading-3 tabular-nums rtl:translate-x-1/2"
              style={"bottom: #{ratio(column_total(col), @y_max) * 100}%"}
            >
              {format(column_total(col))}
            </span>
            <span
              :if={@values == "hover"}
              data-slot="time-chart-panel"
              class={[
                "pointer-events-none invisible absolute top-0 z-10 grid w-max gap-0.5 rounded-md border bg-popover p-2 text-xs text-popover-foreground opacity-0 shadow-md",
                "transition-opacity duration-(--motion-fast) group-hover/col:visible group-hover/col:opacity-100",
                panel_side(i, @last)
              ]}
            >
              <span class="font-medium">{col.label}</span>
              <span
                :for={{s, v} <- Enum.reverse(pairs(@series, col))}
                class="flex items-center gap-1.5"
              >
                <i class="inline-block size-2 shrink-0 rounded-full" style={swatch_style(s)}></i>
                <span class="text-muted-foreground">{s.name}</span>
                <span class="ms-auto ps-3 tabular-nums">{format(v)}</span>
              </span>
              <span :if={length(@series) > 1} class="mt-0.5 border-t pt-1 text-end tabular-nums">
                {format(column_total(col))}
              </span>
            </span>
            <em
              :if={label_shown?(i, @every)}
              class="absolute -bottom-[17px] start-1/2 -translate-x-1/2 whitespace-nowrap text-[10px] not-italic tabular-nums text-muted-foreground rtl:translate-x-1/2"
            >
              {col.label}
            </em>
          </div>
          <div
            :if={@cap}
            data-slot="time-chart-cap"
            class="pointer-events-none absolute inset-x-0"
            style={"bottom: calc(18px + (100% - 18px) * #{ratio(@cap.value, @y_max)})"}
          >
            <svg class="block h-[2px] w-full overflow-visible" aria-hidden="true">
              <line
                x1="1"
                x2="100%"
                y1="1"
                y2="1"
                stroke="var(--destructive)"
                stroke-width="1.5"
                stroke-linecap="round"
                stroke-dasharray="3 6"
              />
            </svg>
            <span class="absolute end-0 -top-4 text-[10px] text-destructive">{@cap.label}</span>
          </div>
        </div>
      </div>

      <div class="sr-only" data-slot="time-chart-table">
        <table>
          <caption>{@title}</caption>
          <thead>
            <tr>
              <th scope="col">{@x_label}</th>
              <th :for={s <- @series} scope="col">{s.name}</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={col <- @data}>
              <th scope="row">{col.label}</th>
              <td :for={{_s, v} <- pairs(@series, col)}>{format(v)}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
    """
  end

  defp require_x_label!(%{x_label: label}) when label in [nil, ""] do
    raise ArgumentError,
          "<.time_chart> needs an `x_label`, the heading of the first column of its table " <>
            "for screen readers (for example \"Hour\"). Add x_label={dgettext(\"moja_ui\", \"…\")}."
  end

  defp require_x_label!(_assigns), do: :ok

  defp hover("none"), do: nil
  defp hover(hover) when hover in @hovers, do: hover

  defp hover(hover) do
    raise ArgumentError,
          "<.time_chart> has no hover #{inspect(hover)}; use one of #{inspect(@hovers)}"
  end

  @doc false
  # The largest stack raised to the next step, so the axis has four equal whole-number steps.
  def axis_max(top) do
    # Steps of 1, 2, 5, 10, 20, 25, 50 and so on.
    1
    |> Stream.iterate(&(&1 * 10))
    |> Stream.flat_map(&[&1, &1 * 2, div(&1 * 5, 2), &1 * 5])
    |> Enum.find(&(&1 * 4 >= top))
    |> Kernel.*(4)
  end

  # Each series with its value in this column; a value left out is missing.
  defp pairs(series, col), do: Enum.with_index(series, &{&1, Enum.at(col.values, &2)})

  # Non-zero segments bottom to top, with their index and whether they are the top one.
  defp segments(col, series, y_max) do
    segs =
      series
      |> pairs(col)
      |> Enum.filter(fn {_s, v} -> is_number(v) and v > 0 end)
      |> Enum.map(fn {s, v} ->
        %{color: s.color, hatch: Map.get(s, :hatch, false), pct: ratio(v, y_max) * 100}
      end)

    last = length(segs) - 1
    segs |> Enum.with_index() |> Enum.map(fn {seg, i} -> {seg, i, i == last} end)
  end

  defp column_total(col), do: col.values |> Enum.filter(&(is_number(&1) and &1 > 0)) |> Enum.sum()

  # Beside its column, on the side with room, so it covers neither the column nor the edge.
  defp panel_side(index, last) when index * 2 <= last, do: "start-full ms-1"
  defp panel_side(_index, _last), do: "end-full me-1"

  defp ratio(value, y_max), do: Float.round(value / y_max, 4)

  defp label_shown?(_i, every) when every <= 1, do: true
  defp label_shown?(i, every), do: rem(i, every) == 0

  defp column_title(col, series) do
    parts =
      series |> pairs(col) |> Enum.map_join(", ", fn {s, v} -> "#{s.name} #{format(v)}" end)

    "#{col.label}: #{parts}"
  end

  defp format(nil), do: "—"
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

  # `in srgb`: Firefox draws a repeating gradient of oklch colours in the wrong places.
  defp segment_style(%{hatch: true} = seg) do
    "height: #{seg.pct}%; background: repeating-linear-gradient(135deg in srgb, #{var(seg.color)} 0 2px, transparent 2px 5px)"
  end

  defp segment_style(seg), do: "height: #{seg.pct}%"

  defp swatch_style(%{hatch: true} = s) do
    "background: repeating-linear-gradient(135deg in srgb, #{var(s.color)} 0 2px, transparent 2px 5px)"
  end

  defp swatch_style(s), do: "background: #{var(s.color)}"

  # Only the known token names reach a style attribute.
  defp var(color)
       when color in ~w(primary success destructive chart-1 chart-2 chart-3 chart-4 chart-5),
       do: "var(--#{color})"

  defp var(_other), do: "var(--chart-1)"

  # Literal class names, so Tailwind's scanner sees each one.
  defp bg_class("primary"), do: "bg-primary"
  defp bg_class("chart-2"), do: "bg-chart-2"
  defp bg_class("chart-3"), do: "bg-chart-3"
  defp bg_class("chart-4"), do: "bg-chart-4"
  defp bg_class("chart-5"), do: "bg-chart-5"
  defp bg_class("success"), do: "bg-success"
  defp bg_class("destructive"), do: "bg-destructive"
  defp bg_class(_other), do: "bg-chart-1"
end
