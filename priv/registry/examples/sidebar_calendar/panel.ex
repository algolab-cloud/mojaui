defmodule MojaUI.Examples.SidebarCalendar.Panel do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarCalendar
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Sidebar

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Something else in the sidebar")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "invoice-1041.pdf")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_calendar
        id={"#{@id}-app"}
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        breadcrumb={[%{label: @page}]}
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
        <:panel>
          <.sidebar_group>
            <.sidebar_group_label>{dgettext("examples", "Files")}</.sidebar_group_label>
            <.sidebar_menu>
              <.sidebar_menu_item :for={name <- ~w(invoice-1041.pdf price-list.csv shop.jpg)}>
                <.sidebar_menu_button
                  patch={"?page=#{name}"}
                  current={@page == name}
                  class="max-md:h-10"
                >
                  <.icon name="scroll-text" />
                  <span>{name}</span>
                </.sidebar_menu_button>
              </.sidebar_menu_item>
            </.sidebar_menu>
          </.sidebar_group>
        </:panel>
        <p class="text-sm text-muted-foreground">{dgettext("examples", "The page goes here.")}</p>
        <dl class="max-w-md divide-y text-sm">
          <div class="flex justify-between gap-4 py-2">
            <dt class="text-muted-foreground">{dgettext("examples", "Open orders")}</dt>
            <dd class="font-medium tabular-nums">12</dd>
          </div>
          <div class="flex justify-between gap-4 py-2">
            <dt class="text-muted-foreground">{dgettext("examples", "Unread messages")}</dt>
            <dd class="font-medium tabular-nums">5</dd>
          </div>
        </dl>
      </.sidebar_calendar>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}
end
