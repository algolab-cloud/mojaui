defmodule MojaUI.Examples.Drawer.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  @step 10

  def title, do: dgettext("examples", "Move goal")

  def description,
    do: dgettext("examples", "A sheet from the bottom that can be dragged down to close.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, goal: 350)}

  def handle_event("less", _params, socket),
    do: {:noreply, assign(socket, :goal, max(200, socket.assigns.goal - @step))}

  def handle_event("more", _params, socket),
    do: {:noreply, assign(socket, :goal, min(400, socket.assigns.goal + @step))}

  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.drawer id="drawer-basic">
        <.drawer_trigger for="drawer-basic" variant="outline">
          {dgettext("examples", "Open drawer")}
        </.drawer_trigger>
        <.drawer_content for="drawer-basic">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-basic">{dgettext("examples", "Move goal")}</.drawer_title>
              <.drawer_description for="drawer-basic">
                {dgettext("examples", "Set your daily activity goal.")}
              </.drawer_description>
            </.drawer_header>
            <div class="p-4 pb-0">
              <div class="flex items-center justify-center gap-2">
                <.button
                  id="drawer-basic-less"
                  variant="outline"
                  size="icon"
                  class="size-8 shrink-0 rounded-full"
                  label={dgettext("examples", "Decrease")}
                  disabled={@goal <= 200}
                  phx-click="less"
                  phx-target={@myself}
                >
                  <.icon name="minus" />
                </.button>
                <div class="flex-1 text-center">
                  <div id="drawer-basic-goal" class="text-7xl font-bold tracking-tighter">
                    {@goal}
                  </div>
                  <div class="text-[0.70rem] text-muted-foreground uppercase">
                    {dgettext("examples", "Calories a day")}
                  </div>
                </div>
                <.button
                  id="drawer-basic-more"
                  variant="outline"
                  size="icon"
                  class="size-8 shrink-0 rounded-full"
                  label={dgettext("examples", "Increase")}
                  disabled={@goal >= 400}
                  phx-click="more"
                  phx-target={@myself}
                >
                  <.icon name="plus" />
                </.button>
              </div>
            </div>
            <.drawer_footer>
              <.drawer_close for="drawer-basic" id="drawer-basic-submit">
                <.button class="w-full">{dgettext("examples", "Submit")}</.button>
              </.drawer_close>
              <.drawer_close for="drawer-basic">
                <.button variant="outline" class="w-full">{dgettext("examples", "Cancel")}</.button>
              </.drawer_close>
            </.drawer_footer>
          </div>
        </.drawer_content>
      </.drawer>
    </div>
    """
  end
end
