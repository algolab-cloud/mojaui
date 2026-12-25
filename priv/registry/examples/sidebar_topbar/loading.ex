defmodule MojaUI.Examples.SidebarTopbar.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarTopbar
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Skeleton

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While the menu loads")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "overview")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_topbar
        id={"#{@id}-app"}
        brand={dgettext("examples", "Workspace")}
        items={[]}
        secondary={secondary()}
        current={@page}
        user={user()}
        loading
        breadcrumb={[%{label: dgettext("examples", "Overview")}]}
        shortcut={false}
        cookie={false}
        class="h-full min-h-0 [&>div]:overflow-hidden [&_[data-slot=sidebar-inset]]:overflow-auto"
        sidebar_class="absolute h-[calc(100%-var(--header-height))]!"
      >
        <:account_menu>
          <.dropdown_menu_item patch="?page=settings">
            <.icon name="settings" />{dgettext("examples", "Settings")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="log-out" />{dgettext("examples", "Sign out")}
          </.dropdown_menu_item>
        </:account_menu>
        <div aria-hidden="true" class="grid gap-6">
          <.skeleton class="h-7 w-40" />
          <div class="grid gap-6 md:grid-cols-3">
            <.skeleton :for={_ <- 1..3} class="h-16" />
          </div>
          <.skeleton class="h-64" />
        </div>
      </.sidebar_topbar>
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
end
