defmodule MojaUI.Examples.Sidebar.Skeleton do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sidebar

  def title, do: dgettext("examples", "Loading")

  def description,
    do: dgettext("examples", "Placeholder rows while the menu comes from the server.")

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
              <.sidebar_group_label>{dgettext("examples", "Loading")}</.sidebar_group_label>
              <.sidebar_menu>
                <.sidebar_menu_item :for={width <- ["70%", "55%", "80%", "60%", "75%"]}>
                  <.sidebar_menu_skeleton show_icon width={width} />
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
