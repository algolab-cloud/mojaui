defmodule MojaUIDocsWeb.ChartsLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.Examples

  @types ~w(area bar line composed pie radar radial heatmap sankey looks tooltip)

  test "every example of the chart is on one of the pages, but for the two test cases", %{
    conn: conn
  } do
    shown =
      for type <- @types do
        {:ok, _view, html} = live(conn, "/charts/#{type}?locale=en")

        html
        |> LazyHTML.from_document()
        |> LazyHTML.query("#charts section")
        |> LazyHTML.attribute("id")
      end

    names = for %{name: name} <- Examples.for_component("chart"), do: "card-" <> name
    assert Enum.sort(names -- List.flatten(shown)) == ["card-bar", "card-live"]
    assert length(List.flatten(shown)) == length(names) - 2
  end

  test "the row of kinds patches, and the page says which it is", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/charts/area?locale=en")
    assert has_element?(view, ~s(#charts-nav a[aria-current=page]), "Area charts")
    view |> element("#charts-nav a", "Bar charts") |> render_click()
    assert_patch(view, "/charts/bar")
    assert page_title(view) =~ "Bar charts"
    refute has_element?(view, "#card-area_basic")
  end

  test "the code of a chart of this page, and of no other", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/charts/area?locale=en")
    render_click(view, "code", %{"name" => "../../secret"})
    refute has_element?(view, "#chart-code [data-slot=code-block]")
    view |> element("#code-area_step") |> render_click()
    assert has_element?(view, "#chart-code [data-slot=code-block]", "MyAppWeb.ChartAreaStep do")
  end

  test "the numbers of the bar chart can be chosen", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/charts/bar?locale=en")
    view |> element("#card-bar_interactive button", "Missed") |> render_click()
    assert has_element?(view, "#card-bar_interactive button[aria-pressed=true]", "Missed")
  end

  test "the playground comes first, and its line follows the choices", %{conn: conn} do
    {:ok, view, html} = live(conn, "/charts/looks?locale=en")
    cards = html |> LazyHTML.from_document() |> LazyHTML.query("#charts section")
    assert ["card-playground", "card-select" | _] = LazyHTML.attribute(cards, "id")

    form = element(view, "#card-playground form")
    render_change(form, %{"fill" => "checks", "glow" => "true", "tooltip" => "card"})
    assert has_element?(view, "#card-playground [data-slot=code-block]", ~s(fill="checks"))
    refute has_element?(view, "#card-playground [data-slot=code-block]", "tooltip=")

    # A value that is not on the list changes nothing.
    render_change(form, %{"fill" => "nonsense"})
    assert has_element?(view, "#card-playground [data-slot=code-block]", ~s(fill="checks"))
  end

  test "the month of the bars can be chosen without the chart", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/charts/looks?locale=en")
    view |> element("#card-select form") |> render_change(%{"month" => "0"})
    assert has_element?(view, "#card-select [aria-live=polite]", "150")
  end

  test "each new kind has its page in both languages", %{conn: conn} do
    for {type, en, sw} <- [
          {"composed", "Mixed charts", "Chati mseto"},
          {"heatmap", "Heatmaps", "Ramani za joto"},
          {"sankey", "Flow charts", "Chati za mtiririko"},
          {"looks", "Looks", "Mionekano"}
        ],
        {locale, title} <- [{"en", en}, {"sw", sw}] do
      {:ok, view, _html} = live(conn, "/charts/#{type}?locale=#{locale}")
      assert has_element?(view, "#charts-nav a[aria-current=page]", title)
    end
  end

  test "a kind that does not exist is a 404" do
    assert_raise MojaUIDocs.NotFoundError, fn -> live(build_conn(), "/charts/none") end
  end
end
