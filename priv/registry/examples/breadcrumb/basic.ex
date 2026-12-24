defmodule MojaUI.Examples.Breadcrumb.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "Where the person is, with a link back to each level above.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.breadcrumb>
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Components")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_page>{dgettext("examples", "Breadcrumb")}</.breadcrumb_page>
          </.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>
    </div>
    """
  end
end
