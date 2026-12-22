defmodule MojaUI.Examples.DashboardSimple.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DashboardSimple
  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  alias MojaUI.TableQuery

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Figures, a chart, a table and a list")

  # The assign is `table`, because the docs page hands every example its URL as
  # `query`.

  @impl true
  def mount(socket) do
    table = TableQuery.new(page_size: 5, sort_keys: ~w(number customer amount))
    {:ok, assign(socket, tick: 0, table: table, search: "")}
  end

  @impl true
  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("filter", %{"orders" => %{"q" => q}}, socket),
    do: {:noreply, assign(socket, search: q)}

  def handle_event("clear", _params, socket), do: {:noreply, assign(socket, search: "")}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-200 w-full transform-gpu overflow-hidden rounded-xl border">
      <.dashboard_simple
        id={"#{@id}-app"}
        items={items()}
        current="overview"
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        stats={stats()}
        chart={chart()}
        rows={found(@search)}
        query={@table}
        on_sort="sort"
        on_page="page"
        filter={to_form(%{"q" => @search}, as: "orders")}
        on_filter="filter"
        on_clear_search="clear"
        recent={recent()}
        target={@myself}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <:account_menu>
          <.dropdown_menu_item patch="?page=settings">
            <.icon name="settings" />{dgettext("examples", "Settings")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="log-out" />{dgettext("examples", "Sign out")}
          </.dropdown_menu_item>
        </:account_menu>
        <:table_actions>
          <.button variant="outline">{dgettext("examples", "Export")}</.button>
        </:table_actions>
        <:col
          :let={o}
          label={dgettext("examples", "Order number")}
          sort_key="number"
          class="font-medium"
        >
          {o.number}
        </:col>
        <:col :let={o} label={dgettext("examples", "Customer")} sort_key="customer">
          {o.customer}
        </:col>
        <:col :let={o} label={dgettext("examples", "Status")}>
          <.badge variant={if o.paid, do: "secondary", else: "outline"}>
            {if o.paid, do: dgettext("examples", "Paid"), else: dgettext("examples", "Pending")}
          </.badge>
        </:col>
        <:col :let={o} label={dgettext("examples", "Amount")} sort_key="amount" align="end">
          {money(o.amount)}
        </:col>
      </.dashboard_simple>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp items do
    [
      %{
        id: "overview",
        label: dgettext("examples", "Overview"),
        icon: "layout-dashboard",
        patch: "?page=overview"
      },
      %{
        id: "orders",
        label: dgettext("examples", "Orders"),
        icon: "list-checks",
        patch: "?page=orders",
        count: 3
      },
      %{
        id: "customers",
        label: dgettext("examples", "Customers"),
        icon: "users",
        patch: "?page=customers"
      },
      %{
        id: "reports",
        label: dgettext("examples", "Reports"),
        icon: "scroll-text",
        patch: "?page=reports"
      },
      %{
        id: "settings",
        label: dgettext("examples", "Settings"),
        icon: "settings",
        patch: "?page=settings"
      }
    ]
  end

  defp stats do
    [
      %{
        label: dgettext("examples", "Orders today"),
        value: 48,
        delta: "12%",
        delta_dir: "up",
        spark: [22, 30, 27, 35, 41, 38, 48]
      },
      %{
        label: dgettext("examples", "Sales"),
        prefix: "TZS",
        value: "1,284,000",
        delta: "8%",
        delta_dir: "up"
      },
      %{
        label: dgettext("examples", "Waiting"),
        value: 7,
        delta: "3%",
        delta_dir: "down",
        delta_good: "down"
      },
      %{
        label: dgettext("examples", "Answer time"),
        value: "3.4",
        unit: dgettext("examples", "min")
      }
    ]
  end

  defp chart do
    %{
      title: dgettext("examples", "Orders by hour"),
      x_label: dgettext("examples", "Hour"),
      every: 2,
      series: [
        %{name: dgettext("examples", "Online"), color: "chart-1"},
        %{name: dgettext("examples", "Counter"), color: "chart-2"}
      ],
      data:
        for(
          {online, counter, hour} <- [
            {2, 1, "08"},
            {4, 2, "09"},
            {6, 3, "10"},
            {5, 4, "11"},
            {7, 3, "12"},
            {4, 2, "13"},
            {3, 3, "14"},
            {6, 2, "15"},
            {5, 1, "16"},
            {2, 1, "17"}
          ],
          do: %{label: hour, values: [online, counter]}
        )
    }
  end

  defp found(search) do
    needle = String.downcase(search)

    Enum.filter(
      orders(),
      &String.contains?(String.downcase(&1.number <> " " <> &1.customer), needle)
    )
  end

  defp orders do
    for {customer, amount, n} <-
          Enum.with_index(
            [
              {"Asha K.", 42_000},
              {"Baraka M.", 18_500},
              {"Neema J.", 96_000},
              {"Juma R.", 27_000},
              {"Rehema S.", 64_500},
              {"Daudi L.", 12_000},
              {"Zuhura A.", 51_000},
              {"Hamisi T.", 33_000}
            ],
            fn {customer, amount}, i -> {customer, amount, 1041 + i} end
          ),
        do: %{id: n, number: "A-#{n}", customer: customer, amount: amount, paid: rem(n, 3) != 0}
  end

  defp recent do
    [
      %{title: "Asha K.", value: "42,000", sub: dgettext("examples", "Paid by phone, 10:42")},
      %{title: "Neema J.", value: "96,000", sub: dgettext("examples", "Paid in cash, 10:05")},
      %{title: "Juma R.", value: "27,000", sub: dgettext("examples", "Waiting for payment")}
    ]
  end

  defp money(amount),
    do: amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")
end
