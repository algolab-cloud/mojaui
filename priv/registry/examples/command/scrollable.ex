defmodule MojaUI.Examples.Command.Scrollable do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Command

  def title, do: dgettext("examples", "Scrollable")

  def description,
    do: dgettext("examples", "A long list scrolls inside the box.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.command id="command-scrollable" class="rounded-lg border shadow-md">
        <.command_input for="command-scrollable" />
        <.command_empty for="command-scrollable" />
        <.command_list for="command-scrollable">
          <.command_group
            for="command-scrollable"
            key="branches"
            heading={dgettext("examples", "Branches")}
          >
            <.command_item :for={n <- 1..20} for="command-scrollable" value={"branch-#{n}"}>
              {dgettext("examples", "Branch %{n}", n: n)}
            </.command_item>
          </.command_group>
        </.command_list>
      </.command>
    </div>
    """
  end
end
