defmodule MojaUIDocsWeb.ShowcaseDashboard do
  @moduledoc """
  A shop's dashboard: figures, a chart, a table and a list, all worked out from
  one list of made-up orders, so they agree with each other for any period. The
  page that is shown (`?view=orders`) is in the address.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Avatar
  import MojaUI.Components.Badge
  import MojaUI.Components.Chart
  import MojaUI.Components.DataTable
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Segmented
  import MojaUI.Components.SidebarSimple
  import MojaUI.Components.Stat
  import MojaUI.Components.Toolbar

  alias MojaUI.TableQuery

  @today ~D[2026-11-30]
  @days %{"7" => 7, "30" => 30, "90" => 90}
  @views ~w(overview orders customers)
  @customers [
    "Asha K.",
    "Baraka M.",
    "Neema J.",
    "Juma R.",
    "Rehema S.",
    "Daudi L.",
    "Zuhura A.",
    "Hamisi T.",
    "Upendo W.",
    "Salim B."
  ]

  @impl true
  def mount(socket) do
    table =
      TableQuery.new(
        page_size: 8,
        sort_by: "number",
        sort_dir: "desc",
        sort_keys: ~w(number date customer amount)
      )

    {:ok, assign(socket, range: "30", search: "", state: "all", table: table, orders: orders())}
  end

  @impl true
  def update(assigns, socket) do
    view = if assigns[:view] in @views, do: assigns.view, else: "overview"
    {:ok, assign(socket, id: assigns.id, view: view)}
  end

  @impl true
  def handle_event("range", %{"value" => range}, socket) when is_map_key(@days, range),
    do: {:noreply, socket |> assign(range: range) |> first_page()}

  def handle_event("state", %{"value" => state}, socket) when state in ~w(all paid waiting),
    do: {:noreply, socket |> assign(state: state) |> first_page()}

  def handle_event("search", %{"orders" => %{"q" => q}}, socket),
    do: {:noreply, socket |> assign(search: q) |> first_page()}

  def handle_event("clear", _params, socket),
    do: {:noreply, socket |> assign(search: "") |> first_page()}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  defp first_page(socket), do: update(socket, :table, &TableQuery.paginate(&1, 1))

  @impl true
  def render(assigns) do
    days = @days[assigns.range]
    now = between(assigns.orders, Date.add(@today, 1 - days), @today)
    before = between(assigns.orders, Date.add(@today, 1 - 2 * days), Date.add(@today, -days))

    assigns =
      assign(assigns,
        days: days,
        stats: stats(now, before),
        now: now,
        found: found(now, assigns.search, assigns.state),
        best: now |> customers() |> Enum.take(6)
      )

    ~H"""
    <div
      id={@id}
      class="relative h-230 transform-gpu overflow-hidden rounded-xl border bg-background shadow-sm"
    >
      <.sidebar_simple
        id={"#{@id}-app"}
        items={menu(length(@now))}
        current={@view}
        brand={dgettext("pages", "Corner shop")}
        brand_note={dgettext("pages", "Main branch")}
        user={%{name: "Alex Morgan", email: "alex@example.com"}}
        cookie={false}
        shortcut={false}
        target={@myself}
        page_tag="div"
        class="h-full min-h-0 **:data-[slot=sidebar-inset]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <:account_menu>
          <.dropdown_menu_item patch="/examples/sign-in">
            <.icon name="log-out" />{dgettext("pages", "Sign out")}
          </.dropdown_menu_item>
        </:account_menu>

        <div class="flex flex-wrap items-center justify-between gap-3">
          <h2 class="text-xl font-semibold tracking-tight">{heading(@view)}</h2>
          <.range_buttons
            items={[
              %{value: "7", label: dgettext("pages", "7 d")},
              %{value: "30", label: dgettext("pages", "30 d")},
              %{value: "90", label: dgettext("pages", "90 d")}
            ]}
            value={@range}
            label={dgettext("pages", "Period")}
            on_change="range"
            target={@myself}
          />
        </div>

        <div :if={@view == "overview"} class="flex min-w-0 flex-col gap-8">
          <.stat_band id={"#{@id}-stats"}>
            <.stat :for={stat <- @stats} {stat} />
          </.stat_band>
          <section aria-labelledby={"#{@id}-sales"} class="min-w-0">
            <h3 id={"#{@id}-sales"} class="text-sm font-medium">
              {dgettext("pages", "Sales by day, in thousands")}
            </h3>
            <.chart
              id={"#{@id}-chart"}
              class="mt-3 h-64"
              label={dgettext("pages", "Sales by day, in thousands")}
              {chart(@now, @days)}
            />
          </section>
        </div>

        <div class={[
          "grid min-w-0 gap-8",
          @view == "overview" && "xl:grid-cols-[minmax(0,1fr)_17rem]"
        ]}>
          <section
            :if={@view != "customers"}
            aria-labelledby={"#{@id}-orders-title"}
            class="min-w-0 space-y-3"
          >
            <h3 id={"#{@id}-orders-title"} class="text-sm font-medium">
              {dgettext("pages", "Orders")}
            </h3>
            <.toolbar
              for={to_form(%{"q" => @search}, as: "orders")}
              id={"#{@id}-toolbar"}
              phx-change="search"
              phx-submit="search"
              phx-target={@myself}
            >
              <.toolbar_search
                name="orders[q]"
                value={@search}
                label={dgettext("pages", "Search orders")}
                placeholder={dgettext("pages", "Search orders")}
                on_clear="clear"
                target={@myself}
                phx-debounce="150"
                class="w-full sm:w-64"
              />
              <:actions>
                <.segmented_tabs
                  items={[
                    %{value: "all", label: dgettext("pages", "All")},
                    %{value: "paid", label: dgettext("pages", "Paid")},
                    %{value: "waiting", label: dgettext("pages", "Waiting")}
                  ]}
                  value={@state}
                  label={dgettext("pages", "Which orders")}
                  on_change="state"
                  target={@myself}
                />
              </:actions>
            </.toolbar>
            <.data_table
              id={"#{@id}-orders"}
              label={dgettext("pages", "Orders")}
              rows={@found}
              query={@table}
              on_sort="sort"
              on_page="page"
              target={@myself}
            >
              <:col
                :let={order}
                label={dgettext("pages", "Order")}
                sort_key="number"
                mobile="title"
                class="font-medium"
              >
                {"A-#{order.number}"}
              </:col>
              <:col :let={order} label={dgettext("pages", "Date")} sort_key="date">
                {Calendar.strftime(order.date, "%d/%m/%Y")}
              </:col>
              <:col :let={order} label={dgettext("pages", "Customer")} sort_key="customer">
                {order.customer}
              </:col>
              <:col :let={order} label={dgettext("pages", "Payment")}>
                <.badge variant={if order.paid, do: "secondary", else: "outline"}>
                  {if order.paid, do: dgettext("pages", "Paid"), else: dgettext("pages", "Waiting")}
                </.badge>
              </:col>
              <:col
                :let={order}
                label={dgettext("pages", "Amount, TZS")}
                sort_key="amount"
                align="end"
              >
                {thousands(order.amount)}
              </:col>
              <:empty
                title={dgettext("pages", "No orders found")}
                description={dgettext("pages", "Try another word, or a longer period.")}
              />
            </.data_table>
          </section>

          <section
            :if={@view != "orders"}
            aria-labelledby={"#{@id}-best"}
            class={["min-w-0", @view == "customers" && "max-w-2xl"]}
          >
            <h3 id={"#{@id}-best"} class="text-sm font-medium">
              {dgettext("pages", "Best customers")}
            </h3>
            <ol class="mt-2 divide-y">
              <li
                :for={
                  {name, count, total} <- if(@view == "customers", do: customers(@now), else: @best)
                }
                class="flex items-center gap-3 py-3"
              >
                <.avatar class="size-8">
                  <.avatar_fallback class="text-xs">{initials(name)}</.avatar_fallback>
                </.avatar>
                <span class="grid min-w-0 flex-1">
                  <span class="truncate text-sm font-medium">{name}</span>
                  <span class="text-xs text-muted-foreground">
                    {dgettext("pages", "Orders: %{count}", count: count)}
                  </span>
                </span>
                <span class="text-sm tabular-nums">{thousands(total)}</span>
              </li>
            </ol>
          </section>
        </div>
      </.sidebar_simple>
    </div>
    """
  end

  defp heading("overview"), do: dgettext("pages", "Overview")
  defp heading("orders"), do: dgettext("pages", "Orders")
  defp heading("customers"), do: dgettext("pages", "Customers")

  defp menu(count) do
    [
      %{
        id: "overview",
        label: dgettext("pages", "Overview"),
        icon: "layout-dashboard",
        patch: "/examples/dashboard"
      },
      %{
        id: "orders",
        label: dgettext("pages", "Orders"),
        icon: "list-checks",
        patch: "/examples/dashboard?view=orders",
        count: count
      },
      %{
        id: "customers",
        label: dgettext("pages", "Customers"),
        icon: "users",
        patch: "/examples/dashboard?view=customers"
      }
    ]
  end

  defp stats(now, before) do
    {paid, _waiting} = Enum.split_with(now, & &1.paid)
    waiting = &Enum.count(&1, fn order -> not order.paid end)

    [
      %{
        label: dgettext("pages", "Sales"),
        prefix: "TZS",
        value: thousands(total(now))
      }
      |> change(total(now), total(before), "up"),
      %{label: dgettext("pages", "Orders"), value: length(now)}
      |> change(length(now), length(before), "up"),
      %{label: dgettext("pages", "Average order"), prefix: "TZS", value: thousands(average(now))}
      |> change(average(now), average(before), "up"),
      %{
        label: dgettext("pages", "Waiting for payment"),
        value: waiting.(now),
        note: dgettext("pages", "%{count} are paid", count: length(paid))
      }
      |> change(waiting.(now), waiting.(before), "down")
    ]
  end

  defp change(stat, _now, 0, _good), do: stat

  defp change(stat, now, before, good) do
    percent = round((now - before) / before * 100)
    direction = if percent > 0, do: "up", else: if(percent < 0, do: "down", else: "flat")
    Map.merge(stat, %{delta: "#{abs(percent)}%", delta_dir: direction, delta_good: good})
  end

  defp chart(orders, days) do
    sums = Enum.group_by(orders, &{&1.date, &1.paid}, & &1.amount)
    dates = Date.range(Date.add(@today, 1 - days), @today)
    labels = Enum.map(dates, &Calendar.strftime(&1, "%d/%m"))
    sum = fn paid -> Enum.map(dates, &div(Enum.sum(sums[{&1, paid}] || []), 1000)) end
    {paid, waiting} = {sum.(true), sum.(false)}

    series = fn name, data ->
      %{
        name: name,
        type: "bar",
        stack: "sales",
        data: data,
        barMaxWidth: 28,
        barCategoryGap: "25%"
      }
    end

    %{
      headers: [
        dgettext("pages", "Date"),
        dgettext("pages", "Paid"),
        dgettext("pages", "Waiting")
      ],
      rows: Enum.zip_with([labels, paid, waiting], & &1),
      options: %{
        tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
        legend: %{bottom: 0},
        grid: %{left: 12, right: 8, top: 12, bottom: 32},
        xAxis: %{
          type: "category",
          data: labels,
          axisLine: %{show: false},
          axisLabel: %{hideOverlap: true}
        },
        yAxis: %{type: "value", splitNumber: 3},
        series: [
          series.(dgettext("pages", "Paid"), paid),
          series.(dgettext("pages", "Waiting"), waiting)
        ]
      }
    }
  end

  defp customers(orders) do
    orders
    |> Enum.group_by(& &1.customer)
    |> Enum.map(fn {name, list} -> {name, length(list), total(list)} end)
    |> Enum.sort_by(&elem(&1, 2), :desc)
  end

  defp found(orders, search, state) do
    needle = search |> String.trim() |> String.downcase()

    Enum.filter(orders, fn order ->
      (state == "all" or order.paid == (state == "paid")) and
        String.contains?(String.downcase("a-#{order.number} #{order.customer}"), needle)
    end)
  end

  defp between(orders, from, to) do
    Enum.filter(
      orders,
      &(Date.compare(&1.date, from) != :lt and Date.compare(&1.date, to) != :gt)
    )
  end

  defp total(orders), do: orders |> Enum.map(& &1.amount) |> Enum.sum()
  defp average([]), do: 0
  defp average(orders), do: div(total(orders), length(orders))

  # Made-up orders of the last 180 days: the same ones at each visit, a little
  # more each month. Only new orders wait for their money.
  defp orders do
    for {date, day} <- Enum.with_index(Date.range(Date.add(@today, -179), @today)),
        n <- 1..(1 + :erlang.phash2({day, :count}, 4) + div(day, 70))//1 do
      %{
        date: date,
        customer: Enum.at(@customers, :erlang.phash2({day, n, :who}, length(@customers))),
        amount: 6_000 + 500 * :erlang.phash2({day, n, :amount}, 150),
        paid: :erlang.phash2({day, n, :paid}, 100) < 97 - div(day, 6)
      }
    end
    |> Enum.with_index(1001)
    |> Enum.map(fn {order, number} -> Map.merge(order, %{id: number, number: number}) end)
  end

  defp thousands(number),
    do: number |> to_string() |> String.replace(~r/\B(?=(\d{3})+\z)/, ",")

  defp initials(name), do: name |> String.split() |> Enum.map_join(&String.first/1)
end
