defmodule MojaUI.Components.CellChart do
  @moduledoc """
  Very small charts for the cells of a table: a line, a bar, a ring, a change, a score and a heat.

  Markup only, no JavaScript. Each is a function of its own, because each needs
  other numbers. All of them write the number as text, on the screen or for a
  screen reader, so a shape or a colour never says it alone:

      <:col :let={c} label="Visits"><.cell_line points={c.visits} label="Visits, last 7 days" /></:col>
      <:col :let={c} label="Spent"><.cell_bar value={c.spent} max={c.budget} target={c.plan} /></:col>
      <:col :let={c} label="Done"><.cell_ring value={c.done} max={100} /></:col>
      <:col :let={c} label="Change"><.cell_change value={c.change} /></:col>
      <:col :let={c} label="Quality"><.cell_score value={c.quality} /></:col>
      <:col :let={c} label="Orders"><.cell_heat value={c.orders} max={@most} /></:col>

    * `cell_line` is the course of a value: a thin line that ends in a dot, with
      the last number beside it. It is the `sparkline` of `stat`.
    * `cell_bar` is a part of a whole. With `target` it is a bullet: a mark stands
      where the value should be, and the words say whether it is reached.
    * `cell_ring` is the same part as a ring, for a narrow column.
    * `cell_change` is a rise or a fall, with an arrow and a sign.
    * `cell_score` is a mark out of a few dots.
    * `cell_heat` is a number on a ground that is stronger the larger it is. Give
      every cell of the column the same `max`.

  `display` is the number as you write it (`"TZS 1.2M"`). Without it a whole
  number has its thousands grouped and a part of a whole is a percentage.

  A `nil` value is missing: it shows a dash and no shape, not a zero.

  In a table these charts have no movement at first show; a bar and a ring move to
  a later value.

  ## Keyboard

  Pattern: none

  No keys of its own. Nothing here is focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Stat, only: [sparkline: 1]

  @moja_ui_name "cell_chart"

  @tones ~w(chart-1 chart-2 chart-3 chart-4 chart-5 primary success destructive muted)

  @doc "The course of a value: a thin line, and the last number."
  attr :points, :list, required: true, doc: "Numbers, with `nil` for a missing one."

  attr :label, :string,
    required: true,
    doc: "What the line shows, for a screen reader: \"Visits, last 7 days\"."

  attr :display, :string, default: nil, doc: "The last number as text."
  attr :show_value, :boolean, default: true, doc: "Writes the last number beside the line."
  attr :width, :integer, default: 72, doc: "The width of the line in px."
  attr :tone, :string, default: "chart-1", values: @tones
  attr :class, :any, default: nil
  attr :rest, :global

  def cell_line(assigns) do
    last = assigns.points |> Enum.reject(&is_nil/1) |> List.last()
    assigns = assign(assigns, last: last, text: assigns.display || format(last))

    ~H"""
    <span
      data-slot="cell-line"
      class={cn(["inline-flex items-center gap-2 align-middle", @class])}
      {@rest}
    >
      <span class="sr-only">{@label}:</span>
      <.sparkline points={@points} width={@width} height={20} class={["shrink-0", text(@tone)]} />
      <span class={["tabular-nums", !@show_value && "sr-only"]}>{@text}</span>
    </span>
    """
  end

  @doc "A part of a whole as a bar; with `target`, a bullet with a mark."
  attr :value, :any, required: true
  attr :max, :any, required: true, doc: "The whole, above 0."
  attr :target, :any, default: nil, doc: "Where the value should be: a mark on the bar."

  attr :good, :string,
    default: "over",
    values: ~w(over under),
    doc: "Which side of `target` is good: reaching it (`over`) or staying below it (`under`)."

  attr :display, :string, default: nil, doc: "The number as text. Defaults to the percentage."
  attr :tone, :string, default: "chart-1", values: @tones
  attr :class, :any, default: nil
  attr :rest, :global

  def cell_bar(assigns) do
    reached = assigns.target && assigns.value && number(assigns.value) >= number(assigns.target)

    assigns =
      assign(assigns,
        share: share(assigns.value, assigns.max),
        mark: share(assigns.target, assigns.max),
        reached: reached,
        good_news: reached == (assigns.good == "over"),
        text: assigns.display || percent(assigns.value, assigns.max)
      )

    ~H"""
    <span
      data-slot="cell-bar"
      data-target={@mark && @share && if(@reached, do: "reached", else: "below")}
      class={cn(["inline-flex w-full min-w-28 items-center gap-2 align-middle", @class])}
      {@rest}
    >
      <span
        :if={@share}
        aria-hidden="true"
        data-slot="cell-bar-track"
        class="relative h-2 min-w-12 flex-1"
      >
        <span class="absolute inset-0 overflow-hidden rounded-full bg-muted">
          <span
            class={[
              "absolute inset-y-0 start-0 rounded-full transition-[width] duration-(--motion-slow) ease-enter",
              if(@mark && !@good_news, do: "bg-muted-foreground", else: fill(@tone))
            ]}
            style={"width:#{@share}%"}
          ></span>
        </span>
        <span
          :if={@mark}
          data-slot="cell-bar-target"
          class="absolute -inset-y-1 w-0.5 -translate-x-1/2 bg-foreground outline-2 outline-background rtl:translate-x-1/2"
          style={"inset-inline-start:#{@mark}%"}
        ></span>
      </span>
      <span class="shrink-0 text-end tabular-nums">{@text}</span>
      <span :if={@mark && @share} class="sr-only">{target_text(@reached, @target)}</span>
    </span>
    """
  end

  @doc "A part of a whole as a ring."
  attr :value, :any, required: true
  attr :max, :any, default: 100, doc: "The whole, above 0."
  attr :display, :string, default: nil, doc: "The number as text. Defaults to the percentage."
  attr :tone, :string, default: "chart-1", values: @tones
  attr :class, :any, default: nil
  attr :rest, :global

  def cell_ring(assigns) do
    assigns =
      assign(assigns,
        share: share(assigns.value, assigns.max),
        text: assigns.display || percent(assigns.value, assigns.max)
      )

    ~H"""
    <span
      data-slot="cell-ring"
      class={cn(["inline-flex items-center gap-2 align-middle", @class])}
      {@rest}
    >
      <svg
        :if={@share}
        aria-hidden="true"
        viewBox="0 0 20 20"
        class="size-5 shrink-0 -rotate-90 rtl:-scale-y-100"
        fill="none"
        stroke-width="3"
      >
        <circle cx="10" cy="10" r="8" class="stroke-muted" />
        <circle
          :if={@share > 0}
          cx="10"
          cy="10"
          r="8"
          pathLength="100"
          stroke="currentColor"
          stroke-dasharray={"#{@share} 100"}
          class={["transition-[stroke-dasharray] duration-(--motion-slow) ease-enter", text(@tone)]}
        />
      </svg>
      <span class="tabular-nums">{@text}</span>
    </span>
    """
  end

  @doc "A rise or a fall, with an arrow and a sign."
  attr :value, :any, required: true, doc: "The change. Below zero is a fall."
  attr :unit, :string, default: "%", doc: "Written after the number."
  attr :display, :string, default: nil, doc: "The change as text, with its sign."

  attr :good, :string,
    default: "up",
    values: ~w(up down),
    doc: "Which direction is good news, so the change gets the right colour."

  attr :class, :any, default: nil
  attr :rest, :global

  def cell_change(assigns) do
    number = number(assigns.value)

    way =
      cond do
        number == nil -> nil
        number > 0 -> "up"
        number < 0 -> "down"
        true -> "flat"
      end

    assigns = assign(assigns, way: way, text: assigns.display || signed(number, assigns.unit))

    ~H"""
    <span
      data-slot="cell-change"
      data-way={@way}
      class={
        cn([
          "inline-flex items-center gap-1 align-middle tabular-nums",
          change_color(@way, @good),
          @class
        ])
      }
      {@rest}
    >
      <.icon :if={@way == "up"} name="arrow-up" class="size-3.5" />
      <.icon :if={@way == "down"} name="arrow-down" class="size-3.5" />
      <.icon :if={@way == "flat"} name="minus" class="size-3.5" />
      <span :if={@way in ~w(up down)} class="sr-only">{way_text(@way)}</span>
      {@text}
    </span>
    """
  end

  @doc "A mark out of a few dots."
  attr :value, :any, required: true
  attr :max, :integer, default: 5, doc: "How many dots."
  attr :tone, :string, default: "primary", values: @tones
  attr :class, :any, default: nil
  attr :rest, :global

  def cell_score(assigns) do
    number = number(assigns.value)
    assigns = assign(assigns, number: number, level: number && round(number))

    ~H"""
    <span
      data-slot="cell-score"
      class={cn(["inline-flex items-center gap-1 align-middle", @class])}
      {@rest}
    >
      <span :if={@number == nil}>—</span>
      <span
        :for={dot <- 1..@max}
        :if={@number != nil}
        aria-hidden="true"
        data-on={dot <= @level}
        class={[
          "size-2 rounded-full",
          if(dot <= @level, do: fill(@tone), else: "border border-muted-foreground")
        ]}
      ></span>
      <span :if={@number != nil} class="sr-only">
        {dgettext("moja_ui", "%{value} out of %{max}", value: format(@number), max: @max)}
      </span>
    </span>
    """
  end

  @doc "A number on a ground that is stronger the larger the number is."
  attr :value, :any, required: true
  attr :max, :any, required: true, doc: "The largest value of the column. The strongest ground."
  attr :min, :any, default: 0, doc: "The value with no ground."
  attr :display, :string, default: nil, doc: "The number as text."

  attr :tone, :string,
    default: "chart-1",
    values: @tones -- ["muted"],
    doc: "The colour of the ground. At its strongest it is a tint, so the text stays readable."

  attr :class, :any, default: nil
  attr :rest, :global

  def cell_heat(assigns) do
    {min, max} = {number(assigns.min), number(assigns.max)}
    number = number(assigns.value)

    part =
      if number && max > min,
        do: ((number - min) / (max - min)) |> max(0.0) |> min(1.0),
        else: 0.0

    assigns = assign(assigns, heat: round(part * 35), text: assigns.display || format(number))

    ~H"""
    <span
      data-slot="cell-heat"
      data-heat={@heat}
      style={"--heat:#{@heat}%"}
      class={
        cn([
          "inline-block min-w-14 rounded-sm px-2 py-1 text-end align-middle tabular-nums text-foreground",
          heat(@tone),
          @class
        ])
      }
      {@rest}
    >
      {@text}
    </span>
    """
  end

  # Literal class names, so Tailwind's scanner sees each one.
  defp fill("chart-1"), do: "bg-chart-1"
  defp fill("chart-2"), do: "bg-chart-2"
  defp fill("chart-3"), do: "bg-chart-3"
  defp fill("chart-4"), do: "bg-chart-4"
  defp fill("chart-5"), do: "bg-chart-5"
  defp fill("primary"), do: "bg-primary"
  defp fill("success"), do: "bg-success"
  defp fill("destructive"), do: "bg-destructive"
  defp fill("muted"), do: "bg-muted-foreground"

  defp text("chart-1"), do: "text-chart-1"
  defp text("chart-2"), do: "text-chart-2"
  defp text("chart-3"), do: "text-chart-3"
  defp text("chart-4"), do: "text-chart-4"
  defp text("chart-5"), do: "text-chart-5"
  defp text("primary"), do: "text-primary"
  defp text("success"), do: "text-success"
  defp text("destructive"), do: "text-destructive"
  defp text("muted"), do: "text-muted-foreground"

  defp heat("chart-1"), do: "bg-[color-mix(in_oklab,var(--chart-1)_var(--heat),transparent)]"
  defp heat("chart-2"), do: "bg-[color-mix(in_oklab,var(--chart-2)_var(--heat),transparent)]"
  defp heat("chart-3"), do: "bg-[color-mix(in_oklab,var(--chart-3)_var(--heat),transparent)]"
  defp heat("chart-4"), do: "bg-[color-mix(in_oklab,var(--chart-4)_var(--heat),transparent)]"
  defp heat("chart-5"), do: "bg-[color-mix(in_oklab,var(--chart-5)_var(--heat),transparent)]"
  defp heat("primary"), do: "bg-[color-mix(in_oklab,var(--primary)_var(--heat),transparent)]"
  defp heat("success"), do: "bg-[color-mix(in_oklab,var(--success)_var(--heat),transparent)]"

  defp heat("destructive"),
    do: "bg-[color-mix(in_oklab,var(--destructive)_var(--heat),transparent)]"

  defp change_color(way, way) when way in ~w(up down), do: "text-success"
  defp change_color(way, _good) when way in ~w(up down), do: "text-destructive"
  defp change_color(_way, _good), do: "text-muted-foreground"

  defp way_text("up"), do: dgettext("moja_ui", "Up")
  defp way_text("down"), do: dgettext("moja_ui", "Down")

  defp target_text(true, target),
    do: dgettext("moja_ui", "The target of %{target} is reached", target: format(target))

  defp target_text(_below, target),
    do: dgettext("moja_ui", "Below the target of %{target}", target: format(target))

  # The part of the whole in percent, held to the track; `nil` for a missing value.
  defp share(nil, _max), do: nil

  defp share(value, max) do
    case number(max) do
      max when is_number(max) and max > 0 ->
        (number(value) / max * 100) |> max(0) |> min(100) |> Kernel./(1) |> Float.round(1)

      _ ->
        raise ArgumentError, "a cell chart needs a `max` above 0, not #{inspect(max)}"
    end
  end

  # The words tell the true part, also when it is more than the whole.
  defp percent(nil, _max), do: "—"
  defp percent(value, max), do: "#{round(number(value) / number(max) * 100)}%"

  defp signed(nil, _unit), do: "—"
  defp signed(number, unit) when number > 0, do: "+" <> format(number) <> unit
  # the minus sign is as wide as the plus
  defp signed(number, unit) when number < 0, do: "−" <> format(-number) <> unit
  defp signed(number, unit), do: format(number) <> unit

  defp number(nil), do: nil
  defp number(value) when is_number(value), do: value

  defp number(value) do
    case value |> to_string() |> Float.parse() do
      {number, _rest} -> number
      :error -> nil
    end
  end

  defp format(nil), do: "—"
  defp format(value) when not is_number(value), do: value |> number() |> format()
  defp format(value) when value < 0, do: "-" <> format(-value)

  # Thousands are grouped with a comma, as in English and Kiswahili.
  defp format(value) when is_integer(value),
    do: value |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")

  # Rounded before it is split, so 9.96 is 10 and not 9.10.
  defp format(value) when is_float(value) do
    [whole | rest] = value |> Float.round(1) |> Float.to_string() |> String.split(".")
    fraction = if rest == ["0"], do: "", else: "." <> hd(rest)
    format(String.to_integer(whole)) <> fraction
  end
end
