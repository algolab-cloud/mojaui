defmodule MojaUIDocsWeb.ShowcaseLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  # The numbers of a cell, `TZS 5,869,000` as 5869000.
  defp number(text), do: text |> String.replace(~r/\D/, "") |> String.to_integer()

  defp texts(view, selector) do
    view
    |> render()
    |> LazyHTML.from_document()
    |> LazyHTML.query(selector)
    |> Enum.map(&LazyHTML.text/1)
  end

  test "the figures of the dashboard agree with each other for every period", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/dashboard?view=customers&locale=en")

    for days <- ~w(7 30 90) do
      view |> element(~s(button[value="#{days}"])) |> render_click()
      spent = view |> texts("#page-dashboard ol li > span.tabular-nums") |> Enum.map(&number/1)
      assert spent == Enum.sort(spent, :desc)

      view |> element("#page-dashboard-app-sidebar a", "Overview") |> render_click()
      sales = view |> texts("#page-dashboard-stats [data-slot=stat]") |> hd()
      assert sales =~ spent |> Enum.sum() |> thousands()
      assert length(texts(view, "#page-dashboard-chart tbody tr")) == String.to_integer(days)
      view |> element("#page-dashboard-app-sidebar a", "Customers") |> render_click()
    end
  end

  test "orders are searched, and a filter goes back to the first page", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/dashboard?view=orders&locale=en")
    render_click(element(view, "#page-dashboard-orders button", "Next"))
    view |> element("#page-dashboard-toolbar") |> render_change(%{"orders" => %{"q" => "asha"}})
    html = view |> element("#page-dashboard-orders") |> render()
    assert html =~ "Asha K."
    refute html =~ "Neema J."
    assert html =~ "Page 1 of"

    view |> element("#page-dashboard-toolbar") |> render_change(%{"orders" => %{"q" => "zzz"}})
    assert has_element?(view, "#page-dashboard-orders", "No orders found")
  end

  test "a task is added, once it says what", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/tasks?locale=en")
    form = element(view, "#page-tasks-form")
    assert render_submit(form, %{"task" => %{"title" => " a ", "level" => "high"}}) =~ "3 letters"

    render_submit(form, %{"task" => %{"title" => "Water the plants", "level" => "high"}})
    assert has_element?(view, "#page-tasks-list tbody tr:first-child", "Water the plants")
    assert has_element?(view, "#page-tasks", "17 of 24 tasks are still open.")
    assert has_element?(view, "#page-tasks-said", "Task added: Water the plants")
  end

  test "tasks are filtered, chosen and changed together", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/tasks?locale=en")
    filter = %{"filters" => %{"q" => "", "state" => "doing", "level" => "high"}}
    view |> element("#page-tasks-filters") |> render_change(filter)
    assert length(texts(view, "#page-tasks-list tbody tr")) == 2

    list = element(view, "#page-tasks-list [phx-value-id='197'], #page-tasks-list-select-197")
    render_click(list)
    view |> element("button", "Done") |> render_click()
    assert length(texts(view, "#page-tasks-list tbody tr")) == 1
    assert has_element?(view, "#page-tasks", "15 of 23 tasks are still open.")
  end

  test "sign-in has two steps, and keeps nothing", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/sign-in?locale=en")
    form = element(view, "#page-sign-in form")
    entry = %{"email" => "alex@example.com", "password" => "short"}
    assert render_submit(form, %{"entry" => entry}) =~ "8 characters or more. Any will do"
    render_submit(form, %{"entry" => %{entry | "password" => "long enough"}})
    assert render_submit(form, %{"entry" => %{"code" => "12"}}) =~ "The code has 6 numbers."
    html = render_submit(form, %{"entry" => %{"code" => "123456"}})
    assert html =~ "You are in"
    assert html =~ "alex@example.com"
    refute html =~ "long enough"
  end

  test "a page that does not exist is a 404" do
    assert_raise MojaUIDocs.NotFoundError, fn -> live(build_conn(), "/examples/none") end
  end

  defp thousands(number),
    do: number |> to_string() |> String.replace(~r/\B(?=(\d{3})+\z)/, ",")
end
