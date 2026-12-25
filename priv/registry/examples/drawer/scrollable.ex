defmodule MojaUI.Examples.Drawer.Scrollable do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Scrollable content")

  def description,
    do: dgettext("examples", "A long list scrolls between a fixed header and footer.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.drawer id="drawer-scrollable">
        <.drawer_trigger for="drawer-scrollable" variant="outline">
          {dgettext("examples", "Pick a branch")}
        </.drawer_trigger>
        <.drawer_content for="drawer-scrollable">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-scrollable">
                {dgettext("examples", "Branches")}
              </.drawer_title>
              <.drawer_description for="drawer-scrollable">
                {dgettext("examples", "Choose where the call goes.")}
              </.drawer_description>
            </.drawer_header>
            <ul
              class="max-h-48 overflow-y-auto px-4 text-sm"
              tabindex="0"
              aria-label={dgettext("examples", "Branches")}
            >
              <li :for={n <- 1..20} class="border-b py-2 last:border-b-0">
                {dgettext("examples", "Branch %{n}", n: n)}
              </li>
            </ul>
            <.drawer_footer>
              <.drawer_close for="drawer-scrollable">
                <.button>{dgettext("examples", "Choose")}</.button>
              </.drawer_close>
              <.drawer_close for="drawer-scrollable" id="drawer-scrollable-close-2">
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
