defmodule MojaUI.Examples.Breadcrumb.Separator do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Custom separator")

  def description,
    do: dgettext("examples", "Any content can separate the levels.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.breadcrumb>
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator>
            <.icon name="slash" class="rtl:-scale-x-100" />
          </.breadcrumb_separator>
          <.breadcrumb_item>
            <.breadcrumb_link href="#">{dgettext("examples", "Components")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator>
            <.icon name="slash" class="rtl:-scale-x-100" />
          </.breadcrumb_separator>
          <.breadcrumb_item>
            <.breadcrumb_page>{dgettext("examples", "Breadcrumb")}</.breadcrumb_page>
          </.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>
    </div>
    """
  end
end
