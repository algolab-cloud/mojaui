defmodule MojaUI.Examples.Command.Shortcuts do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Command

  def title, do: dgettext("examples", "Shortcuts")

  def description,
    do: dgettext("examples", "A shortcut at the end of an item runs it from the keyboard.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.command id="command-shortcuts" class="rounded-lg border shadow-md">
        <.command_input for="command-shortcuts" />
        <.command_empty for="command-shortcuts" />
        <.command_list for="command-shortcuts">
          <.command_group
            for="command-shortcuts"
            key="actions"
            heading={dgettext("examples", "Actions")}
          >
            <.command_item for="command-shortcuts" value="new" icon="plus" hint="mod+n">
              {dgettext("examples", "New contact")}
            </.command_item>
            <.command_item for="command-shortcuts" value="search" icon="search" hint="mod+f">
              {dgettext("examples", "Search calls")}
            </.command_item>
            <.command_item for="command-shortcuts" value="settings" icon="settings" hint="mod+s">
              {dgettext("examples", "Open settings")}
            </.command_item>
          </.command_group>
        </.command_list>
      </.command>
    </div>
    """
  end
end
