defmodule MojaUIDocs.Components.DashboardSimpleTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.DashboardSimple

  defp page(extra) do
    assigns =
      Map.merge(
        %{
          items: [%{id: "home", label: "Home", patch: "?p=home"}],
          stats: [%{label: "Visits", value: 12}],
          chart: %{
            title: "By hour",
            x_label: "Hour",
            series: [%{name: "A", color: "chart-1"}],
            data: [%{label: "08", values: [3]}]
          },
          rows: [%{id: 1, name: "First row"}],
          recent: [%{title: "Latest", value: "9"}],
          filter: to_form(%{"q" => "fi"}, as: "f"),
          loading: false
        },
        extra
      )

    rendered_to_string(~H"""
    <DashboardSimple.dashboard_simple
      id="home"
      items={@items}
      current="home"
      stats={@stats}
      chart={@chart}
      rows={@rows}
      recent={@recent}
      filter={@filter}
      on_filter="filter"
      loading={@loading}
    >
      <:col :let={r} label="Name">{r.name}</:col>
    </DashboardSimple.dashboard_simple>
    """)
  end

  test "shows the figures, the chart, the table with its toolbar and the list" do
    html = page(%{})

    assert attr_of(html, "#home-sidebar", "data-slot") == "sidebar"
    assert html =~ "Visits"
    assert attr_of(html, "#home-chart", "data-slot") == "time-chart"
    assert attr_of(html, "#home-toolbar", "phx-change") == "filter"
    assert attr_of(html, "#home-toolbar input", "value") == "fi"
    assert html =~ "First row"
    assert html =~ "Latest"
  end

  test "loading draws placeholders, not the data" do
    html = page(%{loading: true})

    assert attr_of(html, "#home-dashboard", "aria-busy") == "true"
    assert attr_of(html, "[data-part=chart-skeleton]", "data-slot") == "skeleton"
    refute html =~ "home-stats"
    refute html =~ "First row"
    refute html =~ "Latest"
  end

  test "empty parts say so" do
    html = page(%{rows: [], recent: [], chart: %{title: "By hour", data: []}})

    assert html =~ "No data"
    assert html =~ "No records yet"
    assert html =~ "Nothing yet"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page(%{}) =~ "Recent" end)
    with_locale("sw", fn -> assert page(%{}) =~ "Za karibuni" end)
  end
end
