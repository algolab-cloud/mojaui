defmodule MojaUI.Examples.Typography.Table do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table
  import MojaUI.Components.Typography

  def title, do: dgettext("examples", "Responsive table")

  def description,
    do: dgettext("examples", "A wide table scrolls sideways inside its box, not the page.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.typography_h3>{dgettext("examples", "Delivery prices")}</.typography_h3>
      <.typography_p>{dgettext("examples", "Prices are for one parcel.")}</.typography_p>
      <div class="mt-4 overflow-x-auto">
        <.table label={dgettext("examples", "Delivery prices")}>
          <.table_header>
            <.table_row>
              <.table_head>{dgettext("examples", "Area")}</.table_head><.table_head>
                {dgettext("examples", "Time")}
              </.table_head><.table_head class="text-end">
                {dgettext("examples", "Price")}
              </.table_head>
            </.table_row>
          </.table_header>
          <.table_body>
            <.table_row>
              <.table_cell>{dgettext("examples", "City centre")}</.table_cell><.table_cell>
                {dgettext("examples", "Same day")}
              </.table_cell><.table_cell class="text-end">{"TZS 3,000"}</.table_cell>
            </.table_row>
            <.table_row>
              <.table_cell>{dgettext("examples", "Outer areas")}</.table_cell><.table_cell>
                {dgettext("examples", "Next day")}
              </.table_cell><.table_cell class="text-end">{"TZS 6,000"}</.table_cell>
            </.table_row>
          </.table_body>
        </.table>
      </div>
    </div>
    """
  end
end
