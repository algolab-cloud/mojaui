defmodule MojaUI.Examples.Pagination.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  @impl true
  def title, do: dgettext("examples", "First and last page")

  @impl true
  def description,
    do: dgettext("examples", "On the first and last page one of the arrows is off.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-6 p-6">
      <.pagination id="first-page" label={dgettext("examples", "First page")}>
        <.pagination_content>
          <.pagination_item><.pagination_previous disabled /></.pagination_item>
          <.pagination_item>
            <.pagination_link href="#" current>1</.pagination_link>
          </.pagination_item>
          <.pagination_item><.pagination_link href="#">2</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_link href="#">3</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_next href="#" /></.pagination_item>
        </.pagination_content>
      </.pagination>
      <.pagination id="last-page" label={dgettext("examples", "Last page")}>
        <.pagination_content>
          <.pagination_item><.pagination_previous href="#" /></.pagination_item>
          <.pagination_item><.pagination_link href="#">8</.pagination_link></.pagination_item>
          <.pagination_item><.pagination_link href="#">9</.pagination_link></.pagination_item>
          <.pagination_item>
            <.pagination_link href="#" current>10</.pagination_link>
          </.pagination_item>
          <.pagination_item><.pagination_next disabled /></.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end
end
