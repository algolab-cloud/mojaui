defmodule MojaUI.Examples.ContextMenu.Icons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Icons")

  def description,
    do: dgettext("examples", "An icon at the start of each item.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.context_menu id="context-icons">
        <.context_menu_trigger
          id="context-icons-area"
          class="flex h-36 w-full items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_item><.icon name="copy" />{dgettext("examples", "Copy")}</.context_menu_item>
          <.context_menu_item>
            <.icon name="download" />{dgettext("examples", "Download")}
          </.context_menu_item>
          <.context_menu_item>
            <.icon name="upload" />{dgettext("examples", "Upload")}
          </.context_menu_item>
          <.context_menu_item>
            <.icon name="external-link" />{dgettext("examples", "Open in a new tab")}
          </.context_menu_item>
        </.context_menu_content>
      </.context_menu>
    </div>
    """
  end
end
