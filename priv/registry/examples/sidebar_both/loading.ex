defmodule MojaUI.Examples.SidebarBoth.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarBoth
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Skeleton

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While both sides load")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, day: "2026-10-16")}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "plan")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_both
        id={"#{@id}-app"}
        brand={dgettext("examples", "Notes")}
        brand_icon="file"
        items={[]}
        current={@page}
        day={@day}
        events={[]}
        user={user()}
        loading
        breadcrumb={[%{label: dgettext("examples", "Notes")}]}
        shortcut={false}
        cookie={false}
        planner_cookie={false}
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
        <div aria-hidden="true" class="grid gap-6">
          <.skeleton class="h-7 w-40" />
          <div class="grid gap-6 md:grid-cols-3">
            <.skeleton :for={_ <- 1..3} class="h-16" />
          </div>
          <.skeleton class="h-64" />
        </div>
      </.sidebar_both>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}
end
