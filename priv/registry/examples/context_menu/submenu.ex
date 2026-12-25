defmodule MojaUI.Examples.ContextMenu.Submenu do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu

  def title, do: dgettext("examples", "Submenu")

  def description,
    do: dgettext("examples", "An item that opens a second menu.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.context_menu id="context-submenu">
        <.context_menu_trigger
          id="context-submenu-area"
          class="flex h-36 w-full items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_item>{dgettext("examples", "Open")}</.context_menu_item>
          <.context_menu_sub>
            <.context_menu_sub_trigger>{dgettext("examples", "Move to")}</.context_menu_sub_trigger>
            <.context_menu_sub_content class="w-44">
              <.context_menu_item>{dgettext("examples", "Inbox")}</.context_menu_item>
              <.context_menu_item>{dgettext("examples", "Archive")}</.context_menu_item>
            </.context_menu_sub_content>
          </.context_menu_sub>
          <.context_menu_item>{dgettext("examples", "Rename")}</.context_menu_item>
        </.context_menu_content>
      </.context_menu>
    </div>
    """
  end
end
