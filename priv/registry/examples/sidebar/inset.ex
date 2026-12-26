defmodule MojaUI.Examples.Sidebar.Inset do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Sidebar

  def title, do: dgettext("examples", "Inset")

  def description,
    do: dgettext("examples", "The page sits as a rounded card inside the sidebar's colour.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-[28rem] w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_provider class="h-full min-h-0">
        <.sidebar
          :let={sb}
          id={"#{@id}-bar"}
          cookie={false}
          shortcut={false}
          variant="inset"
          collapsible="icon"
          label={dgettext("examples", "Menu")}
          class="absolute h-full"
        >
          <.sidebar_content>
            <.sidebar_group>
              <.sidebar_group_label>{dgettext("examples", "Work")}</.sidebar_group_label>
              <.sidebar_menu>
                <.sidebar_menu_item :for={
                  {icon, label, current} <- [
                    {"layout-dashboard", dgettext("examples", "Overview"), true},
                    {"phone", dgettext("examples", "Calls"), false},
                    {"list-checks", dgettext("examples", "Tasks"), false},
                    {"contact", dgettext("examples", "Contacts"), false}
                  ]
                }>
                  <.sidebar_menu_button
                    href="#menu"
                    current={current}
                    tooltip={label}
                    id={"#{@id}-#{icon}" <> sb.suffix}
                  >
                    <.icon name={icon} />
                    <span>{label}</span>
                  </.sidebar_menu_button>
                </.sidebar_menu_item>
              </.sidebar_menu>
            </.sidebar_group>
            <.sidebar_group>
              <.sidebar_group_label>{dgettext("examples", "Setup")}</.sidebar_group_label>
              <.sidebar_menu>
                <.sidebar_menu_item :for={
                  {icon, label, current} <- [
                    {"users", dgettext("examples", "Team"), false},
                    {"settings", dgettext("examples", "Settings"), false}
                  ]
                }>
                  <.sidebar_menu_button
                    href="#menu"
                    current={current}
                    tooltip={label}
                    id={"#{@id}-#{icon}" <> sb.suffix}
                  >
                    <.icon name={icon} />
                    <span>{label}</span>
                  </.sidebar_menu_button>
                </.sidebar_menu_item>
              </.sidebar_menu>
            </.sidebar_group>
          </.sidebar_content>
        </.sidebar>
        <.sidebar_inset tag="div">
          <header class="flex h-12 items-center gap-2 border-b px-3">
            <.sidebar_trigger for={"#{@id}-bar"} />
            <span class="text-sm font-medium">{dgettext("examples", "Overview")}</span>
          </header>
          <div class="grid flex-1 content-start gap-3 p-4">
            <div class="h-24 rounded-xl bg-muted/50"></div>
            <div class="h-40 rounded-xl bg-muted/50"></div>
          </div>
        </.sidebar_inset>
      </.sidebar_provider>
    </div>
    """
  end
end
