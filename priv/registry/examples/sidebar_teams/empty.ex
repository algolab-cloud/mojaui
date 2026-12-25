defmodule MojaUI.Examples.SidebarTeams.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarTeams
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button
  import MojaUI.Components.Empty

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "One team, no projects")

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
        teams={[
          %{
            id: "north",
            name: dgettext("examples", "North shop"),
            note: dgettext("examples", "8 people")
          }
        ]}
        projects={[]}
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

        <.empty class="m-auto">
          <.empty_header>
            <.empty_media variant="icon"><.icon name="folder" /></.empty_media>
            <.empty_title>{dgettext("examples", "No projects yet")}</.empty_title>
            <.empty_description>
              {dgettext("examples", "A project keeps orders, notes and people together.")}
            </.empty_description>
          </.empty_header>
          <.empty_content>
            <.button size="sm">{dgettext("examples", "Add a project")}</.button>
          </.empty_content>
        </.empty>
      </.sidebar_teams>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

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
