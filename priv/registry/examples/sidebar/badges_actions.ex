defmodule MojaUI.Examples.Sidebar.BadgesActions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Sidebar

  def title, do: dgettext("examples", "Badges and actions")

  def description,
    do: dgettext("examples", "A count or a small button at the end of a menu row.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-[28rem] w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_provider class="h-full min-h-0">
        <.sidebar
          id={"#{@id}-bar"}
          cookie={false}
          shortcut={false}
          collapsible="icon"
          label={dgettext("examples", "Menu")}
          class="absolute h-full"
        >
          <.sidebar_content>
            <.sidebar_group>
              <.sidebar_group_label>{dgettext("examples", "Inbox")}</.sidebar_group_label>
              <.sidebar_menu>
                <.sidebar_menu_item :for={
                  {icon, label, count} <- [
                    {"inbox", dgettext("examples", "Messages"), "12"},
                    {"phone", dgettext("examples", "Missed calls"), "3"}
                  ]
                }>
                  <.sidebar_menu_button href="#menu">
                    <.icon name={icon} /><span>{label}</span>
                  </.sidebar_menu_button>
                  <.sidebar_menu_badge>{count}</.sidebar_menu_badge>
                </.sidebar_menu_item>
                <.sidebar_menu_item>
                  <.sidebar_menu_button href="#menu">
                    <.icon name="list-checks" /><span>{dgettext("examples", "Tasks")}</span>
                  </.sidebar_menu_button>
                  <.sidebar_menu_action label={dgettext("examples", "Add a task")}>
                    <.icon name="plus" />
                  </.sidebar_menu_action>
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
