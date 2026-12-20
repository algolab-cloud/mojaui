defmodule MojaUI.Examples.FilterChip.ActiveFilters do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterChip

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Filters in force")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.active_filters
        id="active-filters"
        count={42}
        noun={dgettext("examples", "calls")}
        filters={[
          {dgettext("examples", "Status"), dgettext("examples", "Missed"), "?status=missed"},
          {dgettext("examples", "Phone line"), dgettext("examples", "Sales"), "?line=sales"}
        ]}
        clear_path="?"
      />
    </div>
    """
  end
end
