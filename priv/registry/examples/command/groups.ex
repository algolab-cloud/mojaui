defmodule MojaUI.Examples.Command.Groups do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Command

  def title, do: dgettext("examples", "Groups")

  def description,
    do: dgettext("examples", "Headings group the commands and a line separates the groups.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.command id="command-groups" class="rounded-lg border shadow-md">
        <.command_input for="command-groups" />
        <.command_empty for="command-groups" />
        <.command_list for="command-groups">
          <.command_group for="command-groups" key="pages" heading={dgettext("examples", "Pages")}>
            <.command_item for="command-groups" value="home" icon="layout-dashboard">
              {dgettext("examples", "Home")}
            </.command_item>
            <.command_item for="command-groups" value="calls" icon="phone">
              {dgettext("examples", "Calls")}
            </.command_item>
          </.command_group>
          <.command_separator for="command-groups" />
          <.command_group for="command-groups" key="people" heading={dgettext("examples", "People")}>
            <.command_item for="command-groups" value="contacts" icon="contact">
              {dgettext("examples", "Contacts")}
            </.command_item>
            <.command_item for="command-groups" value="team" icon="users">
              {dgettext("examples", "Team")}
            </.command_item>
          </.command_group>
        </.command_list>
      </.command>
    </div>
    """
  end
end
