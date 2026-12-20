defmodule MojaUI.Components.TimeChart do
  @moduledoc """
  A stacked-column chart over time, drawn on the server in HTML.

  Class A: markup only, no JavaScript. Each entry of `data` is
  `%{label: "09", values: [3, 2, 1]}`, one value per entry of `series`. A series
  is `%{name: "Staff", color: "chart-2"}`; `color` is `"chart-1"` to `"chart-5"`,
  `"primary"`, `"success"` or `"destructive"`, and `hatch: true` draws it as
  diagonal stripes, so it stays apart from its neighbours without colour.

      <.time_chart
        id="calls-by-hour"
        title="Today's calls by hour"
        x_label="Hour"
        every={2}
        series={[%{name: "Staff", color: "chart-2"}, %{name: "AI", color: "chart-4"}]}
        data={[%{label: "08", values: [2, 1]}, %{label: "09", values: [3, 2]}]}
        cap={%{value: 16, label: "16 channels"}}
      />

  Open by default; `framed` draws a border. Columns are thin, only the top
  segment of a stack is rounded (4 px), and segments are separated by a 2 px gap
  of the surface colour. The y axis rounds the largest stack up to four equal
  steps. `cap` draws a dashed limit line with its label. A column shows its
  numbers in a native tooltip when hovered.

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

  attr :id, :string, default: nil
  attr :title, :string, required: true, doc: "The heading, also the caption of the hidden table."
  attr :series, :list, required: true, doc: "`%{name, color, hatch?}` for each stacked series."
  attr :data, :list, required: true, doc: "`%{label, values}` for each column."

  attr :x_label, :string,
    default: nil,
    doc: "The first column heading of the hidden table. Required."

  attr :max, :any, default: nil, doc: "Raises the y axis to at least this value."
  attr :cap, :map, default: nil, doc: "`%{value, label}` for the dashed limit line."
  attr :every, :integer, default: 1, doc: "Show every n-th x label."
  attr :height, :integer, default: 170, doc: "The plot height in pixels."
  attr :note, :string, default: nil, doc: "Text at the end of the heading."
  attr :framed, :boolean, default: false, doc: "Draw a border around the chart."
  attr :class, :any, default: nil
  attr :rest, :global

  def time_chart(assigns) do
    require_x_label!(assigns)
    totals = Enum.map(assigns.data, &column_total/1)
    top = Enum.max([assigns.max || 0, Enum.max(totals, fn -> 0 end), 1])
    y_max = axis_max(top)

    assigns =
      assigns
      |> assign(:y_max, y_max)
      |> assign(:ticks, Enum.map(0..4, &(div(y_max, 4) * &1)))

    ~H"""
    <div
      id={@id}
      data-slot="time-chart"
      class={
        cn(["min-w-0", @framed && "overflow-hidden rounded-xl border border-border p-4", @class])
      }
      {@rest}
    >
      <div class="mb-3 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
        <h3 class="me-auto text-sm font-medium text-foreground">{@title}</h3>
        <span
          :for={s <- @series}
          data-slot="time-chart-legend"
          class="inline-flex items-center gap-1.5"
        >
          <i class="inline-block size-2 shrink-0 rounded-full" style={swatch_style(s)}></i>{s.name}
        </span>
        <span :if={@note}>{@note}</span>
      </div>

      <div
        aria-hidden="true"
        class="relative grid grid-cols-[2rem_1fr]"
        style={"height: #{@height}px"}
      >
        <div class="flex flex-col-reverse justify-between pb-[18px] text-[10px] tabular-nums text-muted-foreground">
          <span :for={t <- @ticks}>{t}</span>
        </div>
        <div
          class="relative flex items-end gap-[3px] pb-[18px]"
          style="background: repeating-linear-gradient(to top, transparent 0, transparent calc(25% - 1px), var(--border) calc(25% - 1px), var(--border) 25%) content-box"
        >
          <div
            :for={{col, i} <- Enum.with_index(@data)}
            data-slot="time-chart-col"
            title={column_title(col, @series)}
            class="relative flex h-full min-w-0 flex-1 flex-col-reverse rounded-xs hover:bg-foreground/5"
          >
            <span
              :for={{seg, index, top?} <- segments(col, @series, @y_max)}
              data-slot="time-chart-segment"
              class={
                cn([
                  "block min-h-0 border-background",
                  index > 0 && "border-t-2",
                  top? && "rounded-t-xs",
                  !seg.hatch && bg_class(seg.color)
                ])
              }
              style={segment_style(seg)}
            ></span>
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

      <table class="sr-only" data-slot="time-chart-table">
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
            <td :for={v <- col.values}>{v}</td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  defp require_x_label!(%{x_label: label}) when label in [nil, ""] do
    raise ArgumentError,
          "<.time_chart> needs an `x_label`, the heading of the first column of its table " <>
            "for screen readers (for example \"Hour\"). Add x_label={dgettext(\"moja_ui\", \"…\")}."
  end

  defp require_x_label!(_assigns), do: :ok

  @doc false
  # The largest stack raised to the next step, so the axis has four equal whole-number steps.
  def axis_max(top) do
    step =
      cond do
        top <= 4 -> 1
        top <= 8 -> 2
        top <= 20 -> 5
        top <= 40 -> 10
        top <= 100 -> 25
        top <= 400 -> 100
        true -> 250
      end

    case ceil(top / (step * 4)) * step * 4 do
      0 -> 4
      n -> n
    end
  end

  # Non-zero segments bottom to top, with their index and whether they are the top one.
  defp segments(col, series, y_max) do
    segs =
      series
      |> Enum.zip(col.values)
      |> Enum.reject(fn {_s, v} -> v in [0, nil] end)
      |> Enum.map(fn {s, v} ->
        %{color: s.color, hatch: Map.get(s, :hatch, false), pct: ratio(v, y_max) * 100}
      end)

    last = length(segs) - 1
    segs |> Enum.with_index() |> Enum.map(fn {seg, i} -> {seg, i, i == last} end)
  end

  defp column_total(col), do: col.values |> Enum.reject(&is_nil/1) |> Enum.sum()

  defp ratio(value, y_max), do: Float.round(value / y_max, 4)

  defp label_shown?(_i, every) when every <= 1, do: true
  defp label_shown?(i, every), do: rem(i, every) == 0

  defp column_title(col, series) do
    parts =
      series |> Enum.zip(col.values) |> Enum.map_join(", ", fn {s, v} -> "#{s.name} #{v}" end)

    "#{col.label}: #{parts}"
  end

  defp segment_style(%{hatch: true} = seg) do
    "height: #{seg.pct}%; background: repeating-linear-gradient(135deg, #{var(seg.color)} 0 2px, transparent 2px 5px)"
  end

  defp segment_style(seg), do: "height: #{seg.pct}%"

  defp swatch_style(%{hatch: true} = s) do
    "background: repeating-linear-gradient(135deg, #{var(s.color)} 0 2px, transparent 2px 5px)"
  end

  defp swatch_style(s), do: "background: #{var(s.color)}"

  # Only the known token names reach a style attribute.
  defp var(color)
       when color in ~w(primary success destructive chart-1 chart-2 chart-3 chart-4 chart-5),
       do: "var(--#{color})"

  defp var(_other), do: "var(--chart-2)"

  # Literal class names, so Tailwind's scanner sees each one.
  defp bg_class("primary"), do: "bg-primary"
  defp bg_class("chart-1"), do: "bg-chart-1"
  defp bg_class("chart-3"), do: "bg-chart-3"
  defp bg_class("chart-4"), do: "bg-chart-4"
  defp bg_class("chart-5"), do: "bg-chart-5"
  defp bg_class("success"), do: "bg-success"
  defp bg_class("destructive"), do: "bg-destructive"
  defp bg_class(_other), do: "bg-chart-2"
end
