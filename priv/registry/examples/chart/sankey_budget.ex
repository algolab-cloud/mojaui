defmodule MojaUI.Examples.Chart.SankeyBudget do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Where the money goes")
  def description, do: dgettext("examples", "Income and spending in June, in thousands")

  @impl true
  def render(assigns) do
    flows = [
      {dgettext("examples", "Sales"), dgettext("examples", "Income"), 82},
      {dgettext("examples", "Repairs"), dgettext("examples", "Income"), 24},
      {dgettext("examples", "Training"), dgettext("examples", "Income"), 14},
      {dgettext("examples", "Income"), dgettext("examples", "Wages"), 52},
      {dgettext("examples", "Income"), dgettext("examples", "Rent"), 18},
      {dgettext("examples", "Income"), dgettext("examples", "Goods"), 31},
      {dgettext("examples", "Income"), dgettext("examples", "Savings"), 19}
    ]

    names = flows |> Enum.flat_map(fn {from, to, _} -> [from, to] end) |> Enum.uniq()

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Comes from"),
          dgettext("examples", "Goes to"),
          dgettext("examples", "Amount")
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
          {dgettext("examples", "19 of every 120 are put aside.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
