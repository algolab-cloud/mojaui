defmodule MojaUI.Examples.Breadcrumb.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The path reads from the right and the chevrons flip.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="p-6">
      <.breadcrumb>
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Customers")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_page>{dgettext("examples", "Details")}</.breadcrumb_page>
          </.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>
    </div>
    """
  end
end
