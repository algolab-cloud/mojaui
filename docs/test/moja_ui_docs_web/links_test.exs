defmodule MojaUIDocsWeb.LinksTest do
  # Walks the site from its home page and its list of pages: every link inside
  # it answers, every `#place` exists, and no page is left without a way to it.
  use MojaUIDocsWeb.ConnCase, async: true

  alias MojaUIDocs.Nav

  @tag timeout: 400_000
  test "every link leads somewhere, and every page is reached" do
    start = Enum.map(Nav.all(), & &1.path)

    for locale <- ~w(en sw) do
      {pages, links} = walk(start, locale, %{}, [])

      broken =
        for {from, path, place} <- links,
            ids = pages[path],
            ids == :broken or (place not in [nil, ""] and place not in ids),
            do: {from, path, place}

      assert Enum.uniq(broken) == []

      linked = MapSet.new(links, fn {_from, path, _} -> path end)
      assert Enum.reject(start, &(&1 in linked)) == [], "pages nothing links to"
      assert map_size(pages) > 150
    end
  end

  defp walk([], _locale, seen, links), do: {seen, links}

  defp walk(paths, locale, seen, links) do
    fresh = paths |> Enum.uniq() |> Enum.reject(&is_map_key(seen, &1))

    found =
      fresh
      |> Task.async_stream(&{&1, read(&1, locale)}, timeout: 60_000)
      |> Enum.map(fn {:ok, page} -> page end)

    seen = Map.merge(seen, Map.new(found, fn {path, {ids, _}} -> {path, ids} end))
    more = for {path, {_, hrefs}} <- found, {to, place} <- hrefs, do: {path, to, place}
    walk(for({_, to, _} <- more, do: to), locale, seen, more ++ links)
  end

  # The ids of a page and its links inside the site, `{path, place}`.
  defp read(path, locale) do
    conn = get(build_conn(), path <> "?locale=" <> locale)
    type = conn |> get_resp_header("content-type") |> List.first()

    if conn.status == 200 and type =~ "html" do
      html = LazyHTML.from_document(conn.resp_body)
      ids = html |> LazyHTML.query("[id]") |> LazyHTML.attribute("id") |> MapSet.new()

      # An example alone on its page tells its own story, as the ones in frames do.
      alone? = path =~ ~r"^/examples/[^/]+/[^/]+$"

      hrefs =
        for href <- html |> own_links() |> LazyHTML.attribute("href"),
            not alone?,
            uri = URI.parse(href),
            uri.host == nil and uri.scheme == nil,
            do: {uri.path || path, uri.fragment}

      {ids, Enum.uniq(hrefs)}
    else
      {if(conn.status in 200..399, do: MapSet.new(), else: :broken), []}
    end
  rescue
    # A page that is not there raises.
    _ -> {:broken, []}
  end

  # An example's links belong to its own story, such as `/invoices/12`; so do
  # those of the pieces on the home page.
  defp own_links(html) do
    LazyHTML.query(html, "a[href]:not([data-example-frame] a, [data-tile] > div a)")
  end
end
