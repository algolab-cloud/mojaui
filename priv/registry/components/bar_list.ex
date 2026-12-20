defmodule MojaUI.Components.BarList do
  @moduledoc """
  A ranked list of horizontal bars: a label, a track with a fill, the value and its share.

  Class A: markup only, no JavaScript. Open by default (no frame); `framed`
  draws a border around it. The tracks are `rounded-full`, the figures are in
  tabular numbers, and the widest bar is the largest value.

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
  all values. With no items, `empty` is shown in place of the list.

  `title` is the heading and also the list's accessible name. The bars are
  decorative: the value and the share are in the text beside them.

  ## Keyboard

  Pattern: none

  No keys of its own. Nothing here is focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "bar_list"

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
  attr :rest, :global

  def bar_list(assigns) do
    values = Enum.map(assigns.items, &to_number(&1.value))
    top = Enum.max([0 | values])
    sum = Enum.sum(values)

    rows =
      assigns.items
      |> Enum.zip(values)
      |> Enum.map(fn {item, value} ->
        %{
          label: item.label,
          display: Map.get(item, :display) || format(value),
          tone: Map.get(item, :tone),
          width: if(top > 0, do: Float.round(value / top * 100, 2), else: 0),
          share: if(sum > 0, do: round(value / sum * 100), else: 0)
        }
      end)

    assigns = assign(assigns, :rows, rows)

    ~H"""
    <div
      id={@id}
      data-slot="bar-list"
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
      <ul :if={@rows != []} aria-label={@title} class="grid gap-3">
        <li
          :for={row <- @rows}
          data-slot="bar-list-item"
          class={[
            "grid items-center gap-x-3 gap-y-1 text-sm",
            if(@show_share,
              do: "grid-cols-[1fr_auto_auto] sm:grid-cols-[minmax(90px,1fr)_2fr_auto_auto]",
              else: "grid-cols-[1fr_auto] sm:grid-cols-[minmax(90px,1fr)_2fr_auto]"
            )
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
              class={["absolute inset-y-0 start-0 rounded-full", fill(row.tone)]}
              style={"width: #{row.width}%"}
            ></i>
          </span>
          <span class="text-end tabular-nums">{row.display}</span>
          <span
            :if={@show_share}
            data-slot="bar-list-share"
            class="w-9 text-end text-xs tabular-nums text-muted-foreground"
          >
            {row.share}%
          </span>
        </li>
      </ul>
    </div>
    """
  end

  # Literal class names, so Tailwind's scanner sees each one.
  defp fill("primary"), do: "bg-primary"
  defp fill("chart-1"), do: "bg-chart-1"
  defp fill("chart-3"), do: "bg-chart-3"
  defp fill("chart-4"), do: "bg-chart-4"
  defp fill("chart-5"), do: "bg-chart-5"
  defp fill(_default), do: "bg-chart-2"

  defp to_number(n) when is_number(n), do: n
  defp to_number(n) when is_struct(n), do: n |> to_string() |> to_number()

  defp to_number(s) when is_binary(s) do
    case Float.parse(s) do
      {n, _} -> n
      :error -> 0
    end
  end

  defp to_number(_), do: 0

  defp format(n) when is_float(n) and n == trunc(n), do: Integer.to_string(trunc(n))
  defp format(n) when is_float(n), do: :erlang.float_to_binary(n, decimals: 1)
  defp format(n), do: to_string(n)
end
