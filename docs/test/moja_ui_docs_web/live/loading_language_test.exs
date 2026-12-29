defmodule MojaUIDocsWeb.LoadingLanguageTest do
  @moduledoc "What a background task brings is in the language of the page, not of the task."
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "events that arrive later are in the reader's language", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/event_calendar/loading?locale=sw")
    html = render_async(view, 5_000)
    assert html =~ "Mkutano wa asubuhi"
    refute html =~ "Morning meeting"
  end
end
