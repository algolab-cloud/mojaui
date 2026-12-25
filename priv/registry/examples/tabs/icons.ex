defmodule MojaUI.Examples.Tabs.Icons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Tabs

  def title, do: dgettext("examples", "Icons")

  def description,
    do: dgettext("examples", "An icon before each tab name.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.tabs id={"#{@id}-tabs"} value="calls">
        <.tabs_list for={"#{@id}-tabs"} label={dgettext("examples", "Inbox")}>
          <.tabs_trigger for={"#{@id}-tabs"} value="calls">
            <.icon name="phone" />{dgettext("examples", "Calls")}
          </.tabs_trigger>
          <.tabs_trigger for={"#{@id}-tabs"} value="messages">
            <.icon name="mail" />{dgettext("examples", "Messages")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content for={"#{@id}-tabs"} value="calls" selected>
          <p class="py-4 text-sm">{dgettext("examples", "Two missed calls.")}</p>
        </.tabs_content>
        <.tabs_content for={"#{@id}-tabs"} value="messages">
          <p class="py-4 text-sm">{dgettext("examples", "No new messages.")}</p>
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
