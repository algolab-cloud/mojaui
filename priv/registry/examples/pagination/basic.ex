defmodule MojaUI.Examples.Pagination.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  @impl true
  def title, do: dgettext("examples", "Basic")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.pagination>
        <.pagination_content>
          <.pagination_item><.pagination_previous href="#" /></.pagination_item>
          <.pagination_item><.pagination_link href="#">1</.pagination_link></.pagination_item>
          <.pagination_item>
            <.pagination_link href="#" is_active>2</.pagination_link>
          </.pagination_item>
          <.pagination_item><.pagination_link href="#">3</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_next href="#" /></.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end
end
