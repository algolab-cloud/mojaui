defmodule MojaUI.Examples.Chart.RadialGlow do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radial bar with a glow")
  def description, do: dgettext("examples", "Calls in June, by channel")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "Chat"),
      dgettext("examples", "Web chat")
    ]

    values = [312, 268, 174]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Channel"), dgettext("examples", "Calls")],
        rows: Enum.zip_with([names, values], & &1),
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{bottom: 0, itemGap: 8},
          angleAxis: %{
            type: "value",
            max: 360,
            axisLabel: %{show: false},
            splitLine: %{show: false},
            axisLine: %{show: false}
          },
          radiusAxis: %{
            type: "category",
            data: names,
            inverse: true,
            axisLabel: %{show: false},
            axisLine: %{show: false},
            splitLine: %{show: false}
          },
          polar: %{radius: ["22%", "78%"], center: ["50%", "43%"]},
          # One series for each ring, so the legend names the colours.
          series:
            names
            |> Enum.zip(values)
            |> Enum.with_index(fn {name, value}, i ->
              %{
                name: name,
                type: "bar",
                stack: "ring",
                coordinateSystem: "polar",
                roundCap: true,
                barWidth: 16,
                data: List.replace_at(List.duplicate(nil, length(names)), i, value),
                showBackground: i == 0,
                backgroundStyle: %{color: "var(--muted)"}
              }
            end)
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
            class="h-64"
            glow
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The phone leads, and chat is close behind.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
