defmodule Parity.Cases.DashboardFull do
  use Parity.Cases
  import MojaUI.Components.{DashboardFull, Button}

  def cases do
    items = [
      %{id: "home", label: "Home", icon: "layout-dashboard", href: "/home"}
    ]

    secondary = [
      %{id: "settings", label: "Settings", icon: "settings", href: "/settings"}
    ]

    rows = [
      %{id: 1, name: "A-1", total: "100"},
      %{id: 2, name: "A-2", total: "200"}
    ]

    chart = %{
      title: "Orders",
      note: "Daily",
      x_label: "Day",
      series: [%{name: "Online", color: "chart-1"}],
      data: [%{label: "01/07", values: [12]}, %{label: "02/07", values: [18]}]
    }

    assigns = %{
      items: items,
      secondary: secondary,
      rows: rows,
      chart: chart,
      detail: hd(rows),
      filter: to_form(%{"q" => "none"}, as: "f")
    }

    [
      {"minimal without optional parts",
       ~H"""
       <.dashboard_full id="df1" items={@items} current="home">
         <p>Extra</p>
       </.dashboard_full>
       """},
      {"single-series chart, hidden column, and open detail sheet",
       ~H"""
       <.dashboard_full
         id="df2"
         items={@items}
         secondary={@secondary}
         current="settings"
         title="Sales"
         chart={@chart}
         rows={@rows}
         hidden={["total"]}
         on_column="col"
         on_row="open"
         detail={@detail}
         detail_open={true}
         on_detail_open_change="detail"
         detail_title="Order A-1"
         detail_note="Edit below"
         cookie={false}
         shortcut={false}
       >
         <:col :let={r} label="Order">{r.name}</:col>
         <:col :let={r} key="total" label="Total" align="end">{r.total}</:col>
         <:detail_body :let={r}>
           <p>Body {r.name}</p>
         </:detail_body>
         <:detail_footer :let={r}><.button size="sm">Save {r.name}</.button></:detail_footer>
       </.dashboard_full>
       """},
      {"filtered empty table shows filter empty title",
       ~H"""
       <.dashboard_full
         id="df3"
         items={@items}
         current="home"
         rows={[]}
         filter={@filter}
         on_filter="filter"
         on_clear_search="clear"
       >
         <:col :let={r} label="Order">{r.name}</:col>
       </.dashboard_full>
       """},
      {"error state with retry",
       ~H"""
       <.dashboard_full id="df4" items={@items} current="home" rows={[]} error="Offline" on_retry="retry">
         <:col :let={r} label="Order">{r.name}</:col>
       </.dashboard_full>
       """}
    ]
  end
end
