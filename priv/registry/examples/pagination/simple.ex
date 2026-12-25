defmodule MojaUI.Examples.Pagination.Simple do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  def title, do: dgettext("examples", "Simple")

  def description,
    do: dgettext("examples", "Numbers only.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.pagination>
        <.pagination_content>
          <.pagination_item :for={n <- 1..5}>
            <.pagination_link href={"#page-#{n}"} current={n == 2}>{n}</.pagination_link>
          </.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end
end
