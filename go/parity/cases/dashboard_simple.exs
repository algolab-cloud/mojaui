defmodule Parity.Cases.DashboardSimple do
  use Parity.Cases
  import MojaUI.Components.{DashboardSimple, Button}

  def cases do
    items = [
      %{id: "home", label: "Home", icon: "layout-dashboard", href: "/home"},
      %{id: "orders", label: "Orders", icon: "list-checks", patch: "?page=orders", count: 2}
    ]

    rows = [
      %{id: 1, name: "A-1", total: "100"},
      %{id: 2, name: "A-2", total: "200"}
    ]

    chart = %{
      title: "Sales",
      x_label: "Day",
      note: "TZS",
      every: 2,
      series: [%{name: "Online", color: "chart-1"}],
      data: [%{label: "Mon", values: [10]}, %{label: "Tue", values: [20]}]
    }

    recent = [
      %{title: "A-1", value: "100", sub: "Today", href: "/orders/1"},
      %{title: "A-2", patch: "?order=2"}
    ]

    assigns = %{
      items: items,
      rows: rows,
      chart: chart,
      recent: recent,
      filter: to_form(%{"q" => "A-1"}, as: "f")
    }

    [
      {"minimal without optional parts",
       ~H"""
       <.dashboard_simple id="ds1" items={@items} current="home">
         <p>Extra</p>
       </.dashboard_simple>
       """},
      {"custom titles, filters slot, search with clear, recent links, and inner block",
       ~H"""
       <.dashboard_simple
         id="ds2"
         items={@items}
         current="home"
         title="Shop overview"
         table_title="Latest orders"
         recent_title="Activity"
         search_label="Find order"
         chart={@chart}
         rows={@rows}
         filter={@filter}
         on_filter="filter"
         on_clear_search="clear"
         recent={@recent}
         cookie={false}
         shortcut={false}
       >
         <:filters><.button size="sm" variant="outline">Today</.button></:filters>
         <:table_actions><.button size="sm">New</.button></:table_actions>
         <:col :let={r} label="Order" class="font-medium">{r.name}</:col>
         <:col :let={r} label="Total" align="end">{r.total}</:col>
         <p>Footer note</p>
       </.dashboard_simple>
       """},
      {"table error state with retry and no recent",
       ~H"""
       <.dashboard_simple
         id="ds3"
         items={@items}
         current="home"
         rows={[]}
         error="Could not load"
         on_retry="retry"
       >
         <:col :let={r} label="Order">{r.name}</:col>
       </.dashboard_simple>
       """},
      {"loading without stats or chart",
       ~H"""
       <.dashboard_simple id="ds4" items={@items} current="home" loading recent={[]}>
         <:col :let={r} label="Order">{r.name}</:col>
       </.dashboard_simple>
       """}
    ]
  end
end
