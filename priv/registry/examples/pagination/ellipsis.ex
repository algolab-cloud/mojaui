defmodule MojaUI.Examples.Pagination.Ellipsis do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  @impl true
  def title, do: dgettext("examples", "With an ellipsis")

  @impl true
  def description,
    do: dgettext("examples", "Gaps stand for the pages left out.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.pagination>
        <.pagination_content>
          <.pagination_item><.pagination_previous href="#" /></.pagination_item>
          <.pagination_item><.pagination_link href="#">1</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_ellipsis /></.pagination_item>
          <.pagination_item><.pagination_link href="#">4</.pagination_link></.pagination_item>
          <.pagination_item>
            <.pagination_link href="#" current>5</.pagination_link>
          </.pagination_item>
          <.pagination_item><.pagination_link href="#">6</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_ellipsis /></.pagination_item>
          <.pagination_item><.pagination_link href="#">10</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_next href="#" /></.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end
end
