defmodule MojaUI.Examples.Command.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Command

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Icons lead from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-md p-6">
      <.command id="command-rtl" class="rounded-lg border shadow-md">
        <.command_input for="command-rtl" />
        <.command_empty for="command-rtl" />
        <.command_list for="command-rtl">
          <.command_group
            for="command-rtl"
            key="suggestions"
            heading={dgettext("examples", "Suggestions")}
          >
            <.command_item for="command-rtl" value="calendar" icon="calendar">
              {dgettext("examples", "Calendar")}
            </.command_item>
            <.command_item for="command-rtl" value="billing" icon="credit-card">
              {dgettext("examples", "Billing")}
            </.command_item>
          </.command_group>
        </.command_list>
      </.command>
    </div>
    """
  end
end
