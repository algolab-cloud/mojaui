defmodule MojaUIDocs.Components.ToolbarTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Toolbar

  defp row(assigns) do
    assigns = assign(assigns, :form, to_form(%{}, as: :filters))

    ~H"""
    <.toolbar for={@form} id="tb" class="mt-2" active={@active} on_clear="clear" more_count={@count}>
      <.toolbar_search name="filters[q]" value={@q} label="Search" on_clear="clear_q" />
      <:actions><button id="export" type="button">Export</button></:actions>
      <:more :if={@more}><input id="owner" name="filters[owner]" /></:more>
    </.toolbar>
    """
  end

  defp render_row(overrides \\ []) do
    %{active: false, count: 0, q: "", more: false}
    |> Map.merge(Map.new(overrides))
    |> then(fn assigns -> render_component(&row/1, assigns) end)
  end

  test "the row is a form with the ids, classes and slots named" do
    html = render_row()
    assert attr_of(html, "form", "id") == "tb"
    assert attr_of(html, "form", "data-slot") == "toolbar"
    assert "flex-wrap" in classes(html, "form")
    assert "mt-2" in classes(html, "form")
    assert "ms-auto" in classes(html, "[data-slot=toolbar-actions]")
    assert attr_of(html, "input[type=search]", "aria-label") == "Search"
    refute html =~ "toolbar-search-clear"
    refute html =~ "data-toolbar-clear"
  end

  test "the clear buttons show only when there is something to clear" do
    html = render_row(active: true, q: "asha")
    assert attr_of(html, "#tb-clear", "phx-click") == "clear"
    assert attr_of(html, "[data-slot=toolbar-search-clear]", "phx-click") == "clear_q"
  end

  test "Enter sends the change event, unless the caller names another" do
    assigns = %{form: to_form(%{}, as: :filters)}

    html =
      rendered_to_string(~H"""
      <.toolbar for={@form} id="a" phx-change="filter">x</.toolbar>
      <.toolbar for={@form} id="b" phx-change="filter" phx-submit="search">x</.toolbar>
      <.toolbar for={@form} id="c" action="/search" method="get">x</.toolbar>
      """)

    assert attr_of(html, "#a", "phx-submit") == "filter"
    assert attr_of(html, "#b", "phx-submit") == "search"
    refute attr_of(html, "#c", "phx-submit")
  end

  test "labels in English and Kiswahili" do
    with_locale("en", fn ->
      html = render_row(active: true, q: "x")
      assert html =~ "Clear filters"
      assert attr_of(html, "[data-slot=toolbar-search-clear]", "aria-label") == "Clear search"
    end)

    with_locale("sw", fn ->
      html = render_row(active: true, q: "x")
      assert html =~ "Futa vichujio"
      assert attr_of(html, "[data-slot=toolbar-search-clear]", "aria-label") == "Futa utafutaji"
    end)
  end

  test "more filters open in a dialog inside the form, with the count" do
    with_locale("en", fn ->
      html = render_row(more: true, count: 2)
      assert attr_of(html, "form", "id") == "tb"
      assert "flex-nowrap" in classes(html, "form")
      assert attr_of(html, "#tb-more-trigger", "id") == "tb-more-trigger"
      assert html =~ "More filters"
      assert html =~ ~s(id="owner")
      assert html =~ ~r/data-more-count[^>]*>\s*2/
    end)

    with_locale("sw", fn -> assert render_row(more: true) =~ "Vichujio zaidi" end)
  end
end
