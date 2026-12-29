defmodule MojaUI.Components.Stat do
  @moduledoc """
  A figure with a label, an optional change, a note and a small inline graph.

  Markup only, no JavaScript. A stat is open by default: no frame, no card, just
  the label, the number and, if you pass `spark`, a thin graph beside it.
  `stat_band` lays several stats in a row; `framed` draws a border and thin
  dividers around them when a screen wants the boxed look.

      <.stat_band id="overview" cols={4}>
        <.stat label="Calls today" value="128" delta="12%" delta_dir="up"
          spark={[12, 18, 15, 22, 30, 28]} spark_label="Calls, last six days" />
        <.stat label="Missed" value="9" delta="3%" delta_dir="down" delta_good="down" />
        <.stat label="Lines busy" value="12" of="16" />
      </.stat_band>

  The figure is set in tabular numbers. `prefix` and `unit` are set small
  before and after the number (`TZS` and `%`); `of` is a limit ("12 of 16").

  The change is coloured by whether it is good news: `delta_dir` says where the
  number went and `delta_good` which way is good (a falling missed-call count is
  good). Colour is never the only signal: an arrow icon is drawn, and screen
  readers hear "Up 12%" or `delta_label`.

  `sparkline` is also public. It is a thin line (optionally with a faint area)
  over the numbers, scaled to its own range, ending in a dot. It takes its
  colour from `currentColor`. It is decorative unless you give it a `label`,
  which makes it an image with that name. A `nil` point is missing: the line
  breaks there, it does not fall to zero.

  With `animate` and an `id` the digits roll to a new value and the graph is drawn
  from its start when it first shows.

  `hover="grow"` lets the figure grow a little while the pointer is on the stat, or the
  keyboard focus is on its link. The stat itself stays.

  A stat is a `dt` and `dd` pair, so always put it in a `stat_band`, which is
  the `dl`.

  ## Keyboard

  Pattern: none

  No keys of its own. Nothing here is focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.AnimatedNumber, only: [animated_number: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "stat"
  @hovers ~w(none grow)

  attr :id, :string, default: nil
  attr :cols, :integer, default: 4, values: [2, 3, 4, 5, 6], doc: "Columns from the md width up."
  attr :framed, :boolean, default: false, doc: "Draw a border and thin dividers around the stats."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def stat_band(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="stat-band"
      data-framed={to_string(@framed)}
      class={
        cn([
          "min-w-0",
          @framed && "overflow-hidden rounded-xl border border-border bg-card",
          @class
        ])
      }
      {@rest}
    >
      <dl class={
        cn([
          "grid grid-cols-1 min-[30rem]:grid-cols-2",
          band_cols(@cols),
          @framed && "-ms-px -mt-px",
          !@framed && "gap-x-8 gap-y-6"
        ])
      }>
        {render_slot(@inner_block)}
      </dl>
    </div>
    """
  end

  # Literal class names, so Tailwind's scanner sees each one.
  defp band_cols(2), do: "sm:grid-cols-2"
  defp band_cols(3), do: "sm:grid-cols-3"
  defp band_cols(4), do: "md:grid-cols-4"
  defp band_cols(5), do: "md:grid-cols-3 xl:grid-cols-5"
  defp band_cols(6), do: "md:grid-cols-3 xl:grid-cols-6"

  attr :id, :string, default: nil
  attr :label, :string, required: true

  attr :value, :any,
    required: true,
    doc: "A display string or a number (thousands are grouped). `nil` shows a dash."

  attr :prefix, :string, default: nil, doc: "Set small before the number, such as a currency."
  attr :unit, :string, default: nil, doc: "Set small after the number, such as `%` or `ms`."
  attr :of, :string, default: nil, doc: "A limit, set small after the number (\"of 16\")."
  attr :of_label, :string, default: nil, doc: "The word before the limit. Defaults to \"of\"."
  attr :note, :string, default: nil, doc: "One quiet line that puts the number in context."
  attr :delta, :string, default: nil, doc: "A change such as `12%`. The arrow is drawn for you."
  attr :delta_dir, :string, default: "flat", values: ~w(up down flat)

  attr :delta_good, :string,
    default: "up",
    values: ~w(up down),
    doc: "Which direction is good news, so the change gets the right colour."

  attr :delta_label, :string,
    default: nil,
    doc: "The change in words for screen readers. Defaults to \"Up 12%\" or \"Down 12%\"."

  attr :spark, :list, default: nil, doc: "Numbers for a small graph beside the figure."
  attr :spark_label, :string, default: nil, doc: "Names the graph for screen readers."

  attr :tone, :string,
    default: "default",
    values: ~w(default accent alert muted),
    doc: "`accent` colours the one figure that matters, `alert` marks a problem."

  attr :animate, :boolean,
    default: false,
    doc:
      "The digits roll when the value changes, and the graph is drawn when it first shows. Needs an `id`."

  attr :hover, :string,
    default: "none",
    values: @hovers,
    doc: "`grow`: the figure grows a little under the pointer."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :action, doc: "A small link under the figure."

  def stat(%{animate: true, id: nil}),
    do: raise(ArgumentError, "<.stat animate> needs an `id`, so its digits can keep their place")

  def stat(assigns) do
    assigns =
      assign(assigns,
        spark?: is_list(assigns.spark) and Enum.count(assigns.spark, &to_float/1) > 1,
        delta_text: delta_text(assigns)
      )

    ~H"""
    <div
      id={@id}
      data-slot="stat"
      data-hover={hover(@hover)}
      class={
        cn([
          "flex min-w-0 flex-col gap-1.5 [[data-framed=true]_&]:border-s [[data-framed=true]_&]:border-t [[data-framed=true]_&]:border-border [[data-framed=true]_&]:px-4 [[data-framed=true]_&]:py-3.5",
          @class
        ])
      }
      {@rest}
    >
      <dt class="flex min-w-0 items-center justify-between gap-2 text-sm text-muted-foreground">
        <span class="min-w-0 truncate">{@label}</span>
        <span
          :if={@delta}
          data-stat-delta={@delta_dir}
          class={
            cn([
              "inline-flex shrink-0 items-center gap-0.5 text-xs font-medium tabular-nums",
              delta_color(@delta_dir, @delta_good)
            ])
          }
        >
          <span class="sr-only">{@delta_text}</span>
          <.icon :if={@delta_dir == "up"} name="arrow-up" class="size-3" aria-hidden="true" />
          <.icon :if={@delta_dir == "down"} name="arrow-down" class="size-3" aria-hidden="true" />
          <.icon :if={@delta_dir == "flat"} name="minus" class="size-3" aria-hidden="true" />
          <span aria-hidden="true">{@delta}</span>
        </span>
      </dt>
      <dd class="flex min-w-0 items-end justify-between gap-3">
        <%!-- Rolling digits cannot end in an ellipsis: cut, they would read as another
              number. So they keep their width, and the graph gives way. --%>
        <span class={[
          "flex items-baseline gap-1 whitespace-nowrap",
          if(@animate, do: "shrink-0", else: "min-w-0")
        ]}>
          <span :if={@prefix} class="text-sm font-medium text-muted-foreground">{@prefix}</span>
          <span
            data-stat-value
            class={
              cn([
                !@animate && "truncate",
                "text-3xl font-semibold leading-none tracking-tight tabular-nums",
                @tone == "default" && "text-foreground",
                @tone == "accent" && "text-primary",
                @tone == "alert" && "text-destructive",
                @tone == "muted" && "text-muted-foreground"
              ])
            }
          >
            <.animated_number :if={@animate} id={"#{@id}-value"} value={display(@value)} />
            {if !@animate, do: display(@value)}
          </span>
          <span :if={@unit} class="text-sm font-medium text-muted-foreground">{@unit}</span>
          <span :if={@of} data-stat-of class="text-sm font-medium text-muted-foreground">
            {@of_label || dgettext("moja_ui", "of")} {@of}
          </span>
        </span>
        <.sparkline
          :if={@spark?}
          points={@spark}
          width={80}
          height={32}
          label={@spark_label}
          class={["text-chart-1", if(@animate, do: "min-w-0 shrink animate-reveal", else: "shrink-0")]}
        />
      </dd>
      <dd :if={@note} class="min-w-0 text-xs leading-snug text-muted-foreground">{@note}</dd>
      <dd :if={@action != []} class="text-xs font-medium">{render_slot(@action)}</dd>
    </div>
    """
  end

  defp hover("none"), do: nil
  defp hover(hover) when hover in @hovers, do: hover

  defp hover(hover) do
    raise ArgumentError, "<.stat> has no hover #{inspect(hover)}; use one of #{inspect(@hovers)}"
  end

  defp display(nil), do: "—"
  defp display(value) when is_integer(value) and value < 0, do: "-" <> display(-value)

  # Thousands are grouped with a comma, as in English and Kiswahili.
  defp display(value) when is_integer(value),
    do: value |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")

  defp display(value), do: value

  defp delta_text(%{delta: nil}), do: nil
  defp delta_text(%{delta_label: label}) when is_binary(label), do: label

  defp delta_text(%{delta: delta, delta_dir: "up"}),
    do: dgettext("moja_ui", "Up %{change}", change: delta)

  defp delta_text(%{delta: delta, delta_dir: "down"}),
    do: dgettext("moja_ui", "Down %{change}", change: delta)

  defp delta_text(%{delta: delta}), do: dgettext("moja_ui", "No change, %{change}", change: delta)

  defp delta_color("flat", _good), do: "text-muted-foreground"
  defp delta_color(dir, dir), do: "text-success"
  defp delta_color(_dir, _good), do: "text-destructive"

  attr :points, :list, required: true, doc: "Numbers, with `nil` for a missing one."
  attr :width, :integer, default: 120
  attr :height, :integer, default: 32
  attr :area, :boolean, default: true, doc: "Fill faintly under the line."

  attr :label, :string,
    default: nil,
    doc: "Gives the graph a name. Without it the graph is decorative."

  attr :class, :any, default: nil
  attr :rest, :global

  def sparkline(assigns) do
    values = Enum.map(assigns.points, &to_float/1)
    numbers = Enum.reject(values, &is_nil/1)
    {min, max} = Enum.min_max(numbers, fn -> {0.0, 0.0} end)
    step = assigns.width / max(length(values) - 1, 1)
    pad = 3

    # All points equal: a level line through the middle.
    level = fn v -> if max == min, do: 0.5, else: (v - min) / (max - min) end

    # One run of points per unbroken stretch of numbers.
    runs =
      values
      |> Enum.with_index()
      |> Enum.chunk_by(fn {v, _i} -> is_nil(v) end)
      |> Enum.reject(fn [{v, _i} | _] -> is_nil(v) end)
      |> Enum.map(fn run ->
        Enum.map(run, fn {v, i} ->
          {Float.round(i * step, 2),
           Float.round(pad + (assigns.height - 2 * pad) * (1 - level.(v)), 2)}
        end)
      end)

    assigns = assign(assigns, runs: runs, last: runs |> List.last([]) |> List.last())

    ~H"""
    <svg
      :if={@last}
      data-slot="sparkline"
      viewBox={"-3 0 #{@width + 6} #{@height}"}
      width={@width + 6}
      height={@height}
      role={@label && "img"}
      aria-label={@label}
      aria-hidden={if @label, do: nil, else: "true"}
      class={cn(["block overflow-visible", @class])}
      {@rest}
    >
      <polygon
        :for={run <- @runs}
        :if={@area}
        points={area_points(run, @height)}
        fill="currentColor"
        fill-opacity="0.12"
      />
      <polyline
        :for={run <- @runs}
        points={line_points(run)}
        fill="none"
        stroke="currentColor"
        stroke-width="2"
        stroke-linejoin="round"
        stroke-linecap="round"
        vector-effect="non-scaling-stroke"
      />
      <circle cx={elem(@last, 0)} cy={elem(@last, 1)} r="2.5" fill="currentColor" />
    </svg>
    """
  end

  # A single point is drawn twice, so its round cap shows as a dot.
  defp line_points([point]), do: line_points([point, point])
  defp line_points(run), do: Enum.map_join(run, " ", fn {x, y} -> "#{x},#{y}" end)

  defp area_points(run, height) do
    {first_x, _} = hd(run)
    {last_x, _} = List.last(run)
    "#{first_x},#{height} #{line_points(run)} #{last_x},#{height}"
  end

  # `nil` when there is no number to draw.
  defp to_float(nil), do: nil
  defp to_float(n) when is_number(n), do: n * 1.0
  defp to_float(n) when is_struct(n), do: n |> to_string() |> to_float()

  defp to_float(n) when is_binary(n) do
    case Float.parse(n) do
      {f, _} -> f
      :error -> nil
    end
  end

  defp to_float(_), do: nil
end
