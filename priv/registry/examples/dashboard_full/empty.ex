defmodule MojaUI.Examples.DashboardFull.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DashboardFull
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Before the first order")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-200 w-full transform-gpu overflow-hidden rounded-xl border">
      <.dashboard_full
        id={"#{@id}-app"}
        items={items()}
        secondary={secondary()}
        current="overview"
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        stats={[
          %{label: dgettext("examples", "Orders today"), value: 0},
          %{label: dgettext("examples", "Sales"), prefix: "TZS", value: 0},
          %{label: dgettext("examples", "Waiting"), value: 0},
          %{label: dgettext("examples", "New customers"), value: 0}
        ]}
        chart={
          %{
            title: dgettext("examples", "Orders by day"),
            x_label: dgettext("examples", "Day"),
            series: [],
            data: []
          }
        }
        table_title={dgettext("examples", "Orders")}
        rows={[]}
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
        <:table_actions>
          <.button size="sm"><.icon name="plus" />{dgettext("examples", "New order")}</.button>
        </:table_actions><:col label={dgettext("examples", "Order number")}></:col>
        <:col label={dgettext("examples", "Customer")}></:col>
        <:col label={dgettext("examples", "Status")}></:col>
        <:col label={dgettext("examples", "Amount")} align="end"></:col>
      </.dashboard_full>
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
        icon: "shopping-cart",
        patch: "?page=orders",
        count: 12
      },
      %{
        id: "customers",
        label: dgettext("examples", "Customers"),
        icon: "users",
        patch: "?page=customers"
      },
      %{
        id: "products",
        label: dgettext("examples", "Products"),
        icon: "package",
        patch: "?page=products"
      },
      %{
        id: "reports",
        label: dgettext("examples", "Reports"),
        icon: "chart-column",
        patch: "?page=reports"
      }
    ]
  end

  defp secondary do
    [
      %{
        id: "settings",
        label: dgettext("examples", "Settings"),
        icon: "settings",
        patch: "?page=settings"
      },
      %{
        id: "support",
        label: dgettext("examples", "Help"),
        icon: "life-buoy",
        patch: "?page=support"
      }
    ]
  end
end
