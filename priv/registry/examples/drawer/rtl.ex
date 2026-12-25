defmodule MojaUI.Examples.Drawer.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The text starts on the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="p-6">
      <.drawer id="drawer-rtl">
        <.drawer_trigger for="drawer-rtl" variant="outline">
          {dgettext("examples", "Order summary")}
        </.drawer_trigger>
        <.drawer_content for="drawer-rtl" dir="rtl">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-rtl">{dgettext("examples", "Order summary")}</.drawer_title>
              <.drawer_description for="drawer-rtl">
                {dgettext("examples", "Two items, delivered on Friday.")}
              </.drawer_description>
            </.drawer_header>
            <.drawer_footer>
              <.drawer_close for="drawer-rtl">
                <.button>{dgettext("examples", "Confirm")}</.button>
              </.drawer_close>
              <.drawer_close for="drawer-rtl" id="drawer-rtl-close-2">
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
