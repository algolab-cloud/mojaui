defmodule MojaUI.Examples.ContextMenu.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Destructive")

  def description,
    do: dgettext("examples", "`variant=\"destructive\"` marks what cannot be undone.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.context_menu id="context-destructive">
        <.context_menu_trigger
          id="context-destructive-area"
          class="flex h-36 w-full items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_item>{dgettext("examples", "Archive")}</.context_menu_item>
          <.context_menu_separator />
          <.context_menu_item variant="destructive">
            <.icon name="circle-x" />{dgettext("examples", "Delete")}
          </.context_menu_item>
        </.context_menu_content>
      </.context_menu>
    </div>
    """
  end
end
