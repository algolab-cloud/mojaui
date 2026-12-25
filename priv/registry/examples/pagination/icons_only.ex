defmodule MojaUI.Examples.Pagination.IconsOnly do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.NativeSelect
  import MojaUI.Components.Pagination

  def title, do: dgettext("examples", "Arrows and rows per page")

  def description,
    do: dgettext("examples", "For a table: how many rows to show, and arrows only.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md items-center justify-between gap-4">
      <label class="flex items-center gap-2 text-sm">
        {dgettext("examples", "Rows per page")}
        <.native_select
          id={"#{@id}-rows"}
          name="rows"
          size="sm"
          options={[10, 25, 50]}
          wrapper_class="w-20"
        />
      </label>
      <.pagination class="mx-0 w-auto">
        <.pagination_content>
          <.pagination_item>
            <.pagination_link
              href="#previous"
              size="icon"
              aria-label={dgettext("examples", "Previous page")}
            ><.icon name="chevron-left" class="rtl:rotate-180" /></.pagination_link>
          </.pagination_item>
          <.pagination_item>
            <.pagination_link href="#next" size="icon" aria-label={dgettext("examples", "Next page")}><.icon
              name="chevron-right"
              class="rtl:rotate-180"
            /></.pagination_link>
          </.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end
end
