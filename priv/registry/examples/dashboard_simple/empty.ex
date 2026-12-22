defmodule MojaUI.Examples.DashboardSimple.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DashboardSimple
  import MojaUI.Components.Badge
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Nothing yet")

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
        chart={chart()}
        stats={[
          %{label: dgettext("examples", "Orders today"), value: 0},
          %{label: dgettext("examples", "Waiting"), value: 0}
        ]}
        recent={[]}
        shortcut={false}
        cookie={false}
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

  defp chart do
    %{
      title: dgettext("examples", "Orders by hour"),
      x_label: dgettext("examples", "Hour"),
      every: 2,
      series: [
        %{name: dgettext("examples", "Online"), color: "chart-1"},
        %{name: dgettext("examples", "Counter"), color: "chart-2"}
      ],
      data: []
    }
  end

  defp money(amount),
    do: amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")
end
