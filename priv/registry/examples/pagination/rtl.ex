defmodule MojaUI.Examples.Pagination.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Previous sits at the right and the arrows turn round.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar">
      <.pagination label="الصفحات">
        <.pagination_content>
          <.pagination_item>
            <.pagination_previous href="#previous" label="السابق" />
          </.pagination_item>
          <.pagination_item :for={n <- 1..3}>
            <.pagination_link href={"#page-#{n}"} current={n == 1}>{n}</.pagination_link>
          </.pagination_item>
          <.pagination_item><.pagination_next href="#next" label="التالي" /></.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end
end
