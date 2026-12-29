defmodule MojaUI.Components.BarList do
  @moduledoc """
  A ranked list of horizontal bars: a label, a track with a fill, the value and its share.

  Markup only, no JavaScript. Open by default (no frame); `framed` draws a
  border around it. The tracks are `rounded-full`, the figures are in tabular
  numbers, and the widest bar is the largest value.

      <.bar_list
        id="who-answered"
        title="Who answered today"
        note="Calls"
        items={[
          %{label: "Neema Mushi", value: 3},
          %{label: "AI assistant", value: 5, tone: "primary", display: "5 calls"}
        ]}
      />

  Each item is a map with `:label` and `:value` (a number), and optionally
  `:display` (the value as text, such as "TZS 1.2M") and `:tone` (`"chart-1"`
  to `"chart-5"`, or `"primary"`). The share is the value's part of the sum of
  all values above zero. A `nil` value is missing: it shows a dash, not a zero.
  A value below zero keeps its number but has no bar and no share. With no items, `empty` is shown in place of the list.

  `hover="dim"` lets the other bars step back while the pointer is on a row. The words stay
  as they are.

  `title` is the heading and also the list's accessible name. The bars are
  decorative: the value and the share are in the text beside them.

  ## Keyboard

  Pattern: none

  No keys of its own. Nothing here is focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "bar_list"
  @hovers ~w(none dim)

  attr :id, :string, default: nil
  attr :title, :string, required: true, doc: "The heading, also the list's accessible name."
  attr :note, :string, default: nil, doc: "Text at the end of the heading, such as the unit."

  attr :items, :list,
    required: true,
    doc: "Maps of `:label`, `:value`, and optionally `:display` and `:tone`."

  attr :show_share, :boolean, default: true, doc: "Show each row's share of the total."
  attr :framed, :boolean, default: false, doc: "Draw a border around the list."

  attr :empty, :string,
    default: nil,
    doc: "Shown when there are no items. Defaults to \"No data\"."

  attr :class, :any, default: nil

  attr :animate, :boolean,
    default: false,
    doc: "The bars fill from nothing when the list first shows. A later change always moves."

  attr :hover, :string,
    default: "none",
    values: @hovers,
    doc: "`dim`: the other bars step back while the pointer is on a row."

  attr :rest, :global

  def bar_list(assigns) do
    values = Enum.map(assigns.items, &to_number(&1.value))
    positive = Enum.filter(values, &(is_number(&1) and &1 > 0))
    top = Enum.max([0 | positive])
    sum = Enum.sum(positive)

    rows =
      assigns.items
      |> Enum.zip(values)
      |> Enum.map(fn {item, value} ->
        %{
          label: item.label,
          display: Map.get(item, :display) || format(value),
          tone: Map.get(item, :tone),
          width: if(value in positive, do: Float.round(value / top * 100, 2), else: 0),
          share: share(value, sum)
        }
      end)

    assigns = assign(assigns, :rows, rows)

    ~H"""
    <div
      id={@id}
      data-slot="bar-list"
      data-hover={hover(@hover)}
      class={
        cn(["min-w-0", @framed && "overflow-hidden rounded-xl border border-border p-4", @class])
      }
      {@rest}
    >
      <div class="mb-3 flex flex-wrap items-baseline gap-x-4 gap-y-1">
        <h3 class="me-auto text-sm font-medium text-foreground">{@title}</h3>
        <span :if={@note} class="text-xs text-muted-foreground">{@note}</span>
      </div>
      <p
        :if={@rows == []}
        data-slot="bar-list-empty"
        class="py-6 text-center text-sm text-muted-foreground"
      >
        {@empty || dgettext("moja_ui", "No data")}
      </p>
      <ul :if={@rows != []} aria-label={@title} class={["grid gap-3", columns(@show_share)]}>
        <li
          :for={row <- @rows}
          data-slot="bar-list-item"
          class={[
            "grid items-center gap-x-3 gap-y-1 text-sm sm:col-span-full",
            if(@show_share, do: "grid-cols-[1fr_auto_auto]", else: "grid-cols-[1fr_auto]"),
            columns(@show_share),
            "sm:supports-[grid-template-columns:subgrid]:grid-cols-subgrid"
          ]}
        >
          <span class="truncate">{row.label}</span>
          <span
            aria-hidden="true"
            data-slot="bar-list-track"
            class="relative order-last col-span-full h-2 min-w-0 overflow-hidden rounded-full bg-muted sm:order-none sm:col-span-1"
          >
            <i
              data-slot="bar-list-fill"
              class={[
                "absolute inset-y-0 start-0 rounded-full duration-(--motion-slow) ease-enter",
                if(@hover == "dim", do: "transition-[width,opacity]", else: "transition-[width]"),
                @animate && "animate-fill",
                fill(row.tone)
              ]}
              style={"width: #{row.width}%"}
            ></i>
          </span>
          <span class="text-end tabular-nums">{row.display}</span>
          <span
            :if={@show_share}
            data-slot="bar-list-share"
            class="w-9 text-end text-xs tabular-nums text-muted-foreground"
          >
            {row.share}
          </span>
        </li>
      </ul>
    </div>
    """
  end

  defp hover("none"), do: nil
  defp hover(hover) when hover in @hovers, do: hover

  defp hover(hover) do
    raise ArgumentError,
          "<.bar_list> has no hover #{inspect(hover)}; use one of #{inspect(@hovers)}"
  end

  # The list holds the columns and each row takes them over (subgrid), so every
  # bar starts and ends at the same place. A browser without subgrid lays out
  # each row on its own with the same columns.
  defp columns(true), do: "sm:grid-cols-[minmax(90px,1fr)_2fr_auto_auto]"
  defp columns(false), do: "sm:grid-cols-[minmax(90px,1fr)_2fr_auto]"

  # Literal class names, so Tailwind's scanner sees each one.
  defp fill("primary"), do: "bg-primary"
  defp fill("chart-2"), do: "bg-chart-2"
  defp fill("chart-3"), do: "bg-chart-3"
  defp fill("chart-4"), do: "bg-chart-4"
  defp fill("chart-5"), do: "bg-chart-5"
  defp fill(_default), do: "bg-chart-1"

  defp to_number(n) when is_number(n), do: n
  defp to_number(n) when is_struct(n), do: n |> to_string() |> to_number()

  defp to_number(s) when is_binary(s) do
    case Float.parse(s) do
      {n, _} -> n
      :error -> nil
    end
  end

  defp to_number(_), do: nil

  defp share(value, _sum) when is_nil(value) or value < 0, do: "—"
  defp share(value, _sum) when value == 0, do: "0%"

  defp share(value, sum) do
    share = value / sum * 100
    if share < 1, do: "<1%", else: "#{round(share)}%"
  end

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
