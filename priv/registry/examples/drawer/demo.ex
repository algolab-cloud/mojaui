defmodule MojaUI.Examples.Drawer.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Daily target")

  def description,
    do: dgettext("examples", "A number changed with two large buttons, kept on the server.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, target_count: 60)}

  def handle_event("step", %{"by" => by}, socket),
    do: {:noreply, update(socket, :target_count, &(&1 + String.to_integer(by)))}

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.drawer id="drawer-demo">
        <.drawer_trigger for="drawer-demo" variant="outline">
          {dgettext("examples", "Set a target")}
        </.drawer_trigger>
        <.drawer_content for="drawer-demo">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-demo">{dgettext("examples", "Calls a day")}</.drawer_title>
              <.drawer_description for="drawer-demo">
                {dgettext("examples", "How many calls should the team answer?")}
              </.drawer_description>
            </.drawer_header>
            <div class="flex items-center justify-center gap-6 p-4">
              <.button
                variant="outline"
                size="icon"
                label={dgettext("examples", "Fewer")}
                disabled={@target_count <= 10}
                phx-click="step"
                phx-value-by="-10"
                phx-target={@myself}
              ><.icon name="minus" /></.button>
              <p class="w-24 text-center text-5xl font-semibold tabular-nums" role="status">
                {@target_count}
              </p>
              <.button
                variant="outline"
                size="icon"
                label={dgettext("examples", "More")}
                disabled={@target_count >= 200}
                phx-click="step"
                phx-value-by="10"
                phx-target={@myself}
              ><.icon name="plus" /></.button>
            </div>
            <.drawer_footer>
              <.drawer_close for="drawer-demo">
                <.button>{dgettext("examples", "Save target")}</.button>
              </.drawer_close>
              <.drawer_close for="drawer-demo" id="drawer-demo-close-2">
                <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
              </.drawer_close>
            </.drawer_footer>
          </div>
        </.drawer_content>
      </.drawer>
    </div>
    """
  end
end
