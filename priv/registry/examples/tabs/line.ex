defmodule MojaUI.Examples.Tabs.Line do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs

  def title, do: dgettext("examples", "Line")

  def description,
    do: dgettext("examples", "A line under the open tab instead of a filled box.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.tabs id={"#{@id}-tabs"} value="all">
        <.tabs_list for={"#{@id}-tabs"} variant="line" label={dgettext("examples", "Orders")}>
          <.tabs_trigger for={"#{@id}-tabs"} value="all">{dgettext("examples", "All")}</.tabs_trigger>
          <.tabs_trigger for={"#{@id}-tabs"} value="open">
            {dgettext("examples", "Open")}
          </.tabs_trigger>
          <.tabs_trigger for={"#{@id}-tabs"} value="done">
            {dgettext("examples", "Done")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content for={"#{@id}-tabs"} value="all" selected>
          <p class="py-4 text-sm">{dgettext("examples", "12 orders.")}</p>
        </.tabs_content>
        <.tabs_content for={"#{@id}-tabs"} value="open">
          <p class="py-4 text-sm">{dgettext("examples", "3 orders to pack.")}</p>
        </.tabs_content>
        <.tabs_content for={"#{@id}-tabs"} value="done">
          <p class="py-4 text-sm">{dgettext("examples", "9 orders delivered.")}</p>
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
