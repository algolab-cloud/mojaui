defmodule MojaUI.Examples.SidebarTeams.Rail do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarTeams
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.DataList
  import MojaUI.Components.Stat
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Folded to icons")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, team: "north")}

  @impl true
  def handle_event("team", %{"value" => team}, socket), do: {:noreply, assign(socket, team: team)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "overview")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_teams
        id={"#{@id}-app"}
        items={items()}
        items_title={dgettext("examples", "Workspace")}
        current={@page}
        user={user()}
        teams={teams()}
        team={@team}
        on_team="team"
        target={@myself}
        projects={projects()}
        open={false}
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
        <:team_actions>
          <.dropdown_menu_item>
            <.icon name="plus" />{dgettext("examples", "Add a team")}
          </.dropdown_menu_item>
        </:team_actions>
        <:project_menu>
          <.dropdown_menu_item>
            <.icon name="folder" />{dgettext("examples", "Open")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="archive" />{dgettext("examples", "Archive")}
          </.dropdown_menu_item>
        </:project_menu>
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
      </.sidebar_teams>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp teams do
    [
      %{
        id: "north",
        name: dgettext("examples", "North shop"),
        note: dgettext("examples", "8 people"),
        icon: "building-2"
      },
      %{
        id: "south",
        name: dgettext("examples", "South shop"),
        note: dgettext("examples", "3 people"),
        icon: "shopping-cart"
      },
      %{
        id: "home",
        name: dgettext("examples", "Personal"),
        note: dgettext("examples", "Only you"),
        icon: "user"
      }
    ]
  end

  defp projects do
    [
      %{
        id: "shop",
        label: dgettext("examples", "Main shop"),
        icon: "shopping-cart",
        patch: "?page=shop"
      },
      %{id: "site", label: dgettext("examples", "Website"), icon: "globe", patch: "?page=site"},
      %{
        id: "office",
        label: dgettext("examples", "Office move"),
        icon: "building-2",
        patch: "?page=office"
      }
    ]
  end

  defp items do
    [
      %{
        id: "work",
        label: dgettext("examples", "Work"),
        icon: "layout-dashboard",
        children: [
          %{id: "overview", label: dgettext("examples", "Overview"), patch: "?page=overview"},
          %{id: "orders", label: dgettext("examples", "Orders"), patch: "?page=orders"},
          %{id: "reports", label: dgettext("examples", "Reports"), patch: "?page=reports"}
        ]
      },
      %{
        id: "stock",
        label: dgettext("examples", "Store room"),
        icon: "package",
        children: [
          %{id: "products", label: dgettext("examples", "Products"), patch: "?page=products"},
          %{id: "suppliers", label: dgettext("examples", "Suppliers"), patch: "?page=suppliers"}
        ]
      },
      %{
        id: "messages",
        label: dgettext("examples", "Messages"),
        icon: "mail",
        patch: "?page=messages",
        count: 5
      },
      %{
        id: "setup",
        label: dgettext("examples", "Settings"),
        icon: "settings",
        children: [
          %{id: "general", label: dgettext("examples", "General"), patch: "?page=general"},
          %{id: "members", label: dgettext("examples", "Members"), patch: "?page=members"},
          %{id: "billing", label: dgettext("examples", "Billing"), patch: "?page=billing"}
        ]
      }
    ]
  end
end
