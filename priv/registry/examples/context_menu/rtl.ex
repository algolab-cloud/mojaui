defmodule MojaUI.Examples.ContextMenu.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The menu reads from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xs p-6">
      <.context_menu id="context-rtl">
        <.context_menu_trigger
          id="context-rtl-area"
          class="flex h-36 w-full items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_item>{dgettext("examples", "Back")}</.context_menu_item>
          <.context_menu_item>{dgettext("examples", "Reload")}</.context_menu_item>
          <.context_menu_item>{dgettext("examples", "Print")}</.context_menu_item>
        </.context_menu_content>
      </.context_menu>
    </div>
    """
  end
end
