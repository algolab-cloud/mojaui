defmodule MojaUI.Examples.Chart.Select do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect

  # Orders by month, and in each month by shop.
  @orders [
    [42, 31, 58, 19],
    [51, 28, 62, 24],
    [47, 35, 66, 22],
    [63, 33, 71, 30],
    [70, 41, 69, 36],
    [78, 38, 84, 45]
  ]

  def title, do: dgettext("examples", "A press shows more")
  def description, do: dgettext("examples", "Orders by month: press a bar, or choose the month")

  @impl true
  def mount(socket), do: {:ok, assign(socket, month: 5)}

  # From the chart, with the number of the bar.
  @impl true
  def handle_event("bar", %{"index" => index}, socket) when index in 0..5,
    do: {:noreply, assign(socket, month: index)}

  # From the list, for the keyboard: a chart has no keys.
  def handle_event("month", %{"month" => month}, socket) when month in ~w(0 1 2 3 4 5),
    do: {:noreply, assign(socket, month: String.to_integer(month))}

  @impl true
  def render(assigns) do
    months = [
      dgettext("examples", "Jan"),
      dgettext("examples", "Feb"),
      dgettext("examples", "Mar"),
      dgettext("examples", "Apr"),
      dgettext("examples", "May"),
      dgettext("examples", "Jun")
    ]

    shops = [
      dgettext("examples", "North"),
      dgettext("examples", "South"),
      dgettext("examples", "East"),
      dgettext("examples", "West")
    ]

    totals = Enum.map(@orders, &Enum.sum/1)
    chosen = Enum.at(@orders, assigns.month)

    assigns =
      assign(assigns,
        months: Enum.with_index(months),
        name: Enum.at(months, assigns.month),
        total: Enum.at(totals, assigns.month),
        shops: Enum.zip(shops, chosen),
        headers: [dgettext("examples", "Month"), dgettext("examples", "Orders")],
        rows: Enum.zip_with([months, totals], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 12, bottom: 6},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Orders"),
              type: "bar",
              cursor: "pointer",
              barCategoryGap: "28%",
              itemStyle: %{borderRadius: [6, 6, 0, 0]},
              data:
                Enum.with_index(totals, fn total, index ->
                  %{value: total, fill: if(index == assigns.month, do: "solid", else: "outline")}
                end)
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full p-6">
      <.card>
        <.card_header>
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
        </.card_header>
        <.card_content class="grid gap-8 md:grid-cols-[minmax(0,1fr)_16rem]">
          <.chart
            id={"#{@id}-chart"}
            class="h-64"
            label={dgettext("examples", "Orders by month")}
            headers={@headers}
            rows={@rows}
            options={@options}
            on_select="bar"
            target={@myself}
          />
          <div class="flex flex-col gap-4">
            <form id={"#{@id}-form"} phx-change="month" phx-target={@myself} class="grid gap-1.5">
              <.label for={"#{@id}-month"} class="text-xs">{dgettext("examples", "Month")}</.label>
              <.native_select
                id={"#{@id}-month"}
                name="month"
                size="sm"
                value={@month}
                options={@months}
                wrapper_class="w-full"
              />
            </form>
            <div id={"#{@id}-list"} aria-live="polite">
              <p class="text-2xl font-semibold tabular-nums">{@total}</p>
              <p class="text-sm text-muted-foreground">
                {dgettext("examples", "orders in %{month}", month: @name)}
              </p>
              <dl class="mt-3 divide-y text-sm">
                <div :for={{shop, orders} <- @shops} class="flex justify-between py-2">
                  <dt>{shop}</dt>
                  <dd class="tabular-nums">{orders}</dd>
                </div>
              </dl>
            </div>
          </div>
        </.card_content>
      </.card>
    </div>
    """
  end
end
