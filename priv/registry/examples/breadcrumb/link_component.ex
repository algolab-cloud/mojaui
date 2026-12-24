defmodule MojaUI.Examples.Breadcrumb.LinkComponent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb

  def title, do: dgettext("examples", "LiveView navigation")

  def description,
    do:
      dgettext(
        "examples",
        "`navigate` and `patch` move between LiveViews without a full page load."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.breadcrumb label={dgettext("examples", "Documentation path")}>
        <.breadcrumb_list>
          <.breadcrumb_item>
            <.breadcrumb_link navigate="/">{dgettext("examples", "Home")}</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_link navigate="/components/button">{dgettext("examples", "Button")}</.breadcrumb_link>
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
