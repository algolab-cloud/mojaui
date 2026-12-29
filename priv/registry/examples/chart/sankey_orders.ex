defmodule MojaUI.Examples.Chart.SankeyOrders do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Where orders come from and how they end")
  def description, do: dgettext("examples", "640 orders in June")

  @impl true
  def render(assigns) do
    flows = [
      {dgettext("examples", "Website"), dgettext("examples", "Delivered"), 258},
      {dgettext("examples", "Website"), dgettext("examples", "Returned"), 28},
      {dgettext("examples", "Website"), dgettext("examples", "Cancelled"), 14},
      {dgettext("examples", "Phone orders"), dgettext("examples", "Delivered"), 176},
      {dgettext("examples", "Phone orders"), dgettext("examples", "Returned"), 11},
      {dgettext("examples", "Phone orders"), dgettext("examples", "Cancelled"), 23},
      {dgettext("examples", "Shop"), dgettext("examples", "Delivered"), 124},
      {dgettext("examples", "Shop"), dgettext("examples", "Returned"), 6}
    ]

    names = flows |> Enum.flat_map(fn {from, to, _} -> [from, to] end) |> Enum.uniq()

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Comes from"),
          dgettext("examples", "Goes to"),
          dgettext("examples", "Orders")
        ],
        rows: Enum.map(flows, &Tuple.to_list/1),
        options: %{
          tooltip: %{trigger: "item"},
          series: [
            %{
              type: "sankey",
              data: Enum.map(names, &%{name: &1}),
              links:
                Enum.map(flows, fn {from, to, value} ->
                  %{source: from, target: to, value: value}
                end)
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.card>
        <.card_header>
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
        </.card_header>
        <.card_content>
          <.chart
            id={"#{@id}-chart"}
            class="h-72"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Most cancelled orders were made by phone.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
