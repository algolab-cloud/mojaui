defmodule MojaUI.Examples.Tabs.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A tab that cannot be opened yet.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.tabs id={"#{@id}-tabs"} value="details">
        <.tabs_list for={"#{@id}-tabs"} label={dgettext("examples", "Order steps")}>
          <.tabs_trigger for={"#{@id}-tabs"} value="details">
            {dgettext("examples", "Details")}
          </.tabs_trigger>
          <.tabs_trigger for={"#{@id}-tabs"} value="receipt" disabled>
            {dgettext("examples", "Receipt")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content for={"#{@id}-tabs"} value="details" selected>
          <p class="py-4 text-sm">{dgettext("examples", "The receipt opens after payment.")}</p>
        </.tabs_content>
        <.tabs_content for={"#{@id}-tabs"} value="receipt">
          <p class="py-4 text-sm">{dgettext("examples", "Receipt")}</p>
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
