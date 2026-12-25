defmodule MojaUI.Examples.Drawer.Tall do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Taller")

  def description,
    do: dgettext("examples", "The height limit is a class on the content.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.drawer id="drawer-tall">
        <.drawer_trigger for="drawer-tall" variant="outline">
          {dgettext("examples", "Open tall drawer")}
        </.drawer_trigger>
        <.drawer_content for="drawer-tall" class="max-h-[95vh]">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-tall">{dgettext("examples", "Notes")}</.drawer_title>
              <.drawer_description for="drawer-tall">
                {dgettext("examples", "Room for a long note.")}
              </.drawer_description>
            </.drawer_header>
            <div class="px-4"><.textarea aria-label={dgettext("examples", "Note")} rows="10" /></div>
            <.drawer_footer>
              <.drawer_close for="drawer-tall">
                <.button>{dgettext("examples", "Save")}</.button>
              </.drawer_close>
              <.drawer_close for="drawer-tall" id="drawer-tall-close-2">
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
