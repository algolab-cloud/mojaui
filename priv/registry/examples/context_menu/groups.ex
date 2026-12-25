defmodule MojaUI.Examples.ContextMenu.Groups do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu

  def title, do: dgettext("examples", "Groups")

  def description,
    do: dgettext("examples", "Labels and lines split a long menu.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.context_menu id="context-groups">
        <.context_menu_trigger
          id="context-groups-area"
          class="flex h-36 w-full items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_group>
            <.context_menu_label>{dgettext("examples", "File")}</.context_menu_label>
            <.context_menu_item>{dgettext("examples", "New")}</.context_menu_item>
            <.context_menu_item>{dgettext("examples", "Open")}</.context_menu_item>
          </.context_menu_group>
          <.context_menu_separator />
          <.context_menu_group>
            <.context_menu_label>{dgettext("examples", "Edit")}</.context_menu_label>
            <.context_menu_item>{dgettext("examples", "Copy")}</.context_menu_item>
            <.context_menu_item>{dgettext("examples", "Paste")}</.context_menu_item>
          </.context_menu_group>
        </.context_menu_content>
      </.context_menu>
    </div>
    """
  end
end
