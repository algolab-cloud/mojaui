defmodule MojaUI.Examples.Tabs.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The first tab is on the right and arrow keys follow.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-sm">
      <.tabs id={"#{@id}-tabs"} value="one">
        <.tabs_list for={"#{@id}-tabs"} label="الطلبات">
          <.tabs_trigger for={"#{@id}-tabs"} value="one">{"الكل"}</.tabs_trigger>
          <.tabs_trigger for={"#{@id}-tabs"} value="two">{"مفتوحة"}</.tabs_trigger>
        </.tabs_list>
        <.tabs_content for={"#{@id}-tabs"} value="one" selected>
          <p class="py-4 text-sm">{"كل الطلبات."}</p>
        </.tabs_content>
        <.tabs_content for={"#{@id}-tabs"} value="two">
          <p class="py-4 text-sm">{"الطلبات المفتوحة."}</p>
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
