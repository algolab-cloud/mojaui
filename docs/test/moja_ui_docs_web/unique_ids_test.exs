defmodule MojaUIDocsWeb.UniqueIdsTest do
  use MojaUIDocsWeb.ConnCase, async: true

  # A page shows all examples of its component at once, so two that name their
  # form alike give their fields the same ids.
  # It goes through all of them, so it grows with the library.
  @tag timeout: 180_000
  test "no component page has an id twice", %{conn: conn} do
    double =
      MojaUIDocs.Registry.components()
      |> Task.async_stream(&{&1["name"], twice(conn, &1["name"])}, timeout: 60_000)
      |> Enum.flat_map(fn {:ok, {name, ids}} -> if ids == [], do: [], else: [{name, ids}] end)

    assert double == []
  end

  defp twice(conn, name) do
    html = conn |> get("/components/#{name}?locale=en") |> html_response(200)
    ids = html |> LazyHTML.from_document() |> LazyHTML.query("[id]") |> LazyHTML.attribute("id")
    ids -- Enum.uniq(ids)
  end
end
