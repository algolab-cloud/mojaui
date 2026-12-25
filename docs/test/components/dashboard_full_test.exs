defmodule MojaUIDocs.Components.DashboardFullTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.DashboardFull

  alias MojaUI.TableQuery

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          chart: %{
            title: "By day",
            x_label: "Day",
            series: [%{name: "Online"}, %{name: "Counter"}],
            data: [%{label: "1", values: [3, 4]}, %{label: "2", values: [5, 6]}]
          },
          rows: [%{id: 1, name: "First row", place: "Here"}],
          filter: to_form(%{"q" => ""}, as: "f"),
          hidden: [],
          loading: false,
          detail: nil
        },
        extra
      )

    rendered_to_string(~H"""
    <DashboardFull.dashboard_full
      id="home"
      items={[%{id: "home", label: "Home", patch: "?p"}]}
      current="home"
      stats={[%{label: "Visits", value: 12}]}
      chart={@chart}
      ranges={[%{value: "7", label: "Week"}]}
      range="7"
      on_range="range"
      rows={@rows}
      query={TableQuery.new(page_size: 5, sort_keys: ["name"])}
      on_sort="sort"
      views={[%{value: "all", label: "All"}, %{value: "late", label: "Late", count: 3}]}
      view={assigns[:view] || "all"}
      on_view="view"
      filter={@filter}
      on_filter="filter"
      hidden={@hidden}
      on_column="column"
      on_row="open"
      detail={@detail}
      detail_open={@detail != nil}
      loading={@loading}
    >
      <:col :let={r} label="Name" sort_key="name">{r.name}</:col>
      <:col :let={r} key="place" label="Place">{r.place}</:col>
      <:row_menu :let={r}>menu of {r.id}</:row_menu>
      <:detail_body :let={r}>form of {r.name}</:detail_body>
    </DashboardFull.dashboard_full>
    """)
  end

  test "the figures, the chart with its numbers as a table, and the rows" do
    html = page()
    assert html =~ "Visits"
    assert attr_of(html, "#home-ranges button", "aria-pressed") == "true"

    chart =
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("#home-chart-table, [id^=home-chart] table")

    assert LazyHTML.text(chart) =~ "Counter"
    assert html =~ "First row"
    assert html =~ "menu of 1"
  end

  test "a hidden column is gone from the table and unticked in the menu" do
    cell = &(&1 |> LazyHTML.from_fragment() |> LazyHTML.query("#home-rows") |> LazyHTML.text())
    assert cell.(page()) =~ "Here"
    refute cell.(page(%{hidden: ["place"]})) =~ "Here"
  end

  test "a row opens with its id, and the sheet shows it" do
    assert page() =~ ~r/open.*&quot;id&quot;:1|&quot;id&quot;:1.*open/s
    refute page() =~ "form of"
    assert page(%{detail: %{id: 1, name: "First row", place: ""}}) =~ "form of First row"
  end

  test "nothing yet is not the same as nothing found" do
    with_locale("en", fn ->
      assert page(%{rows: []}) =~ "No records yet"
      assert page(%{rows: [], view: "late"}) =~ "Nothing fits these filters"

      assert page(%{rows: [], filter: to_form(%{"q" => "x"}, as: "f")}) =~
               "Nothing fits these filters"
    end)
  end

  test "loading draws placeholders, and an empty chart says so" do
    html = page(%{loading: true})
    assert attr_of(html, "#home-dashboard", "aria-busy") == "true"
    refute html =~ "Visits" or html =~ "First row"
    empty = %{title: "By day", x_label: "Day", series: [], data: []}
    assert with_locale("en", fn -> page(%{chart: empty}) end) =~ "No data"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Columns" end)
    with_locale("sw", fn -> assert page() =~ "Safu wima" end)
  end
end
