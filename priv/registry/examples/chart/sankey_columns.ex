defmodule MojaUI.Examples.Chart.SankeyColumns do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "From channel to answer")
  def description, do: dgettext("examples", "900 calls in June, by channel and by who answered")

  @impl true
  def render(assigns) do
    flows = [
      {dgettext("examples", "Phone"), dgettext("examples", "Assistant"), 140},
      {dgettext("examples", "Phone"), dgettext("examples", "Staff"), 172},
      {dgettext("examples", "Chat"), dgettext("examples", "Assistant"), 190},
      {dgettext("examples", "Chat"), dgettext("examples", "Staff"), 78},
      {dgettext("examples", "Web chat"), dgettext("examples", "Assistant"), 130},
      {dgettext("examples", "Web chat"), dgettext("examples", "Staff"), 44},
      {dgettext("examples", "SMS"), dgettext("examples", "Staff"), 146},
      {dgettext("examples", "Assistant"), dgettext("examples", "Solved"), 392},
      {dgettext("examples", "Assistant"), dgettext("examples", "Called back"), 68},
      {dgettext("examples", "Staff"), dgettext("examples", "Solved"), 381},
      {dgettext("examples", "Staff"), dgettext("examples", "Called back"), 59}
    ]

    names = flows |> Enum.flat_map(fn {from, to, _} -> [from, to] end) |> Enum.uniq()

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Comes from"),
          dgettext("examples", "Goes to"),
          dgettext("examples", "Calls")
        ],
        rows: Enum.map(flows, &Tuple.to_list/1),
        options: %{
          tooltip: %{trigger: "item"},
          series: [
            %{
              type: "sankey",
              right: 104,
              label: %{width: 84, overflow: "break"},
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
          {dgettext("examples", "Point at a name to follow its calls to the end.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
