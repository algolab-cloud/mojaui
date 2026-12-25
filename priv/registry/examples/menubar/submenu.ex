defmodule MojaUI.Examples.Menubar.Submenu do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Menubar

  def title, do: dgettext("examples", "Submenu")

  def description,
    do: dgettext("examples", "Related actions fold into a second level.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.menubar id={"#{@id}-bar"} label={dgettext("examples", "Document")} class="w-fit">
        <.menubar_menu>
          <.menubar_trigger id={"#{@id}-file"}>{dgettext("examples", "File")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_item>{dgettext("examples", "Save")}</.menubar_item>
            <.menubar_sub>
              <.menubar_sub_trigger>{dgettext("examples", "Export as")}</.menubar_sub_trigger>
              <.menubar_sub_content>
                <.menubar_item>{"PDF"}</.menubar_item>
                <.menubar_item>{"CSV"}</.menubar_item>
              </.menubar_sub_content>
            </.menubar_sub>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
    </div>
    """
  end
end
