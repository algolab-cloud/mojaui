defmodule MojaUI.Examples.SidebarRaised.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarRaised
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.DataList
  import MojaUI.Components.Stat
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "The page as a sheet of paper")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "overview")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_raised
        id={"#{@id}-app"}
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        groups={groups()}
        secondary={secondary()}
        current={@page}
        user={user()}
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
        <h1 class="text-xl font-semibold tracking-tight">{dgettext("examples", "Overview")}</h1>
        <.stat_band cols={3}>
          <.stat label={dgettext("examples", "Orders today")} value={48} delta="12%" delta_dir="up" />
          <.stat
            label={dgettext("examples", "Waiting")}
            value={7}
            delta="3%"
            delta_dir="down"
            delta_good="down"
          />
          <.stat label={dgettext("examples", "Sales")} prefix="TZS" value="1,284,000" />
        </.stat_band>
        <section class="space-y-1">
          <div class="flex items-center justify-between gap-4">
            <h2 class="text-sm font-medium">{dgettext("examples", "Recent")}</h2>
            <.button variant="ghost" size="sm" class="max-sm:h-10" patch="?page=orders">{dgettext(
              "examples",
              "See all"
            )}</.button>
          </div>
          <.data_list id={"#{@id}-recent"} framed={false}>
            <.data_list_item
              class="px-0"
              title="Asha K."
              value="42,000"
              sub={dgettext("examples", "Paid by phone, 10:42")}
            />
            <.data_list_item
              class="px-0"
              title="Neema J."
              value="96,000"
              sub={dgettext("examples", "Paid in cash, 10:05")}
            />
            <.data_list_item
              class="px-0"
              title="Juma R."
              value="27,000"
              sub={dgettext("examples", "Waiting for payment")}
            />
            <.data_list_item
              class="px-0"
              title="Rehema S."
              value="64,500"
              sub={dgettext("examples", "Paid in cash, 09:20")}
            />
          </.data_list>
        </section>
      </.sidebar_raised>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp secondary do
    [
      %{
        id: "support",
        label: dgettext("examples", "Help"),
        icon: "life-buoy",
        patch: "?page=support"
      },
      %{
        id: "feedback",
        label: dgettext("examples", "Send feedback"),
        icon: "send",
        patch: "?page=feedback"
      }
    ]
  end

  defp groups do
    [
      %{
        id: "work",
        label: dgettext("examples", "Work"),
        items: [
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
            id: "stock",
            label: dgettext("examples", "Store room"),
            icon: "package",
            children: [
              %{id: "products", label: dgettext("examples", "Products"), patch: "?page=products"},
              %{
                id: "suppliers",
                label: dgettext("examples", "Suppliers"),
                patch: "?page=suppliers"
              }
            ]
          },
          %{
            id: "customers",
            label: dgettext("examples", "Customers"),
            icon: "users",
            patch: "?page=customers"
          }
        ]
      },
      %{
        id: "talk",
        label: dgettext("examples", "Talk"),
        items: [
          %{
            id: "calls",
            label: dgettext("examples", "Calls"),
            icon: "phone",
            patch: "?page=calls"
          },
          %{
            id: "messages",
            label: dgettext("examples", "Messages"),
            icon: "mail",
            patch: "?page=messages",
            count: 5
          }
        ]
      }
    ]
  end
end
