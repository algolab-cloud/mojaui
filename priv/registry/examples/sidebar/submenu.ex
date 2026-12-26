defmodule MojaUI.Examples.Sidebar.Submenu do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Sidebar

  def title, do: dgettext("examples", "Submenu")

  def description,
    do:
      dgettext(
        "examples",
        "A section that opens and closes, built with the native details element."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-[28rem] w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_provider class="h-full min-h-0">
        <.sidebar
          id={"#{@id}-bar"}
          cookie={false}
          shortcut={false}
          collapsible="offcanvas"
          label={dgettext("examples", "Menu")}
          class="absolute h-full"
        >
          <.sidebar_content>
            <.sidebar_group>
              <.sidebar_group_label>{dgettext("examples", "Catalogue")}</.sidebar_group_label>
              <.sidebar_menu>
                <.sidebar_menu_item>
                  <details open class="group/menu">
                    <summary class="flex h-8 cursor-pointer items-center gap-2 rounded-md px-2 text-sm hover:bg-sidebar-accent [&::-webkit-details-marker]:hidden">
                      <.icon name="scroll-text" />
                      <span>{dgettext("examples", "Products")}</span>
                      <.icon
                        name="chevron-right"
                        class="ms-auto group-open/menu:rotate-90 rtl:-scale-x-100"
                      />
                    </summary>
                    <.sidebar_menu_sub>
                      <.sidebar_menu_sub_item :for={
                        {label, current} <- [
                          {dgettext("examples", "Kitchen"), true},
                          {dgettext("examples", "Cleaning"), false},
                          {dgettext("examples", "Stationery"), false}
                        ]
                      }>
                        <.sidebar_menu_sub_button href="#menu" current={current}>{label}</.sidebar_menu_sub_button>
                      </.sidebar_menu_sub_item>
                    </.sidebar_menu_sub>
                  </details>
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
